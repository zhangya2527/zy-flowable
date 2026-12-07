package com.ruoyi.flowable.service;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import jakarta.annotation.Resource;
import org.apache.commons.io.IOUtils;
import org.flowable.engine.RepositoryService;
import org.flowable.engine.repository.ProcessDefinition;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.flowable.domain.FlowCustomConfig;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import com.ruoyi.flowable.domain.dto.FlowCustomDirectoryResultDto;
import com.ruoyi.flowable.domain.dto.GeneratedFileDto;
import com.ruoyi.flowable.mapper.FlowCustomConfigMapper;
import com.ruoyi.flowable.mapper.FlowCustomNodeConfigMapper;

/**
 * 流程自定义文件目录生成器
 *
 * 根据流程名称与各节点参数，生成前端/后端开发目录骨架并写入磁盘。
 * 读取草稿配置，不依赖发布状态；每个节点参数生成一个独立模块目录。
 *
 * @author ruoyi
 */
@Service
public class FlowCustomDirectoryService
{
    private static final Set<String> JAVA_KEYWORDS = new HashSet<>(Arrays.asList(
            "abstract", "assert", "boolean", "break", "byte", "case", "catch", "char", "class",
            "const", "continue", "default", "do", "double", "else", "enum", "extends", "final",
            "finally", "float", "for", "goto", "if", "implements", "import", "instanceof", "int",
            "interface", "long", "native", "new", "package", "private", "protected", "public",
            "return", "short", "static", "strictfp", "super", "switch", "synchronized", "this",
            "throw", "throws", "transient", "try", "void", "volatile", "while"));

    @Resource
    private FlowCustomConfigMapper configMapper;

    @Resource
    private FlowCustomNodeConfigMapper nodeMapper;

    @Resource
    private RepositoryService repositoryService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Value("${ruoyi.flowable.custom.generate.root:}")
    private String generateRoot;

    /**
     * 根据配置ID生成目录骨架
     */
    public FlowCustomDirectoryResultDto generate(Long configId)
    {
        FlowCustomConfig config = configMapper.selectByConfigId(configId);
        if (config == null)
        {
            throw new ServiceException("流程自定义配置不存在或已删除");
        }
        List<FlowCustomNodeConfig> nodes = nodeMapper.selectByConfigId(configId);
        if (nodes == null || nodes.isEmpty())
        {
            throw new ServiceException("当前流程没有可生成目录的节点，请先绑定流程定义并保存节点配置");
        }

        Path root = resolveRoot();
        String modelDir = sanitizeDir(config.getModelCategory(), "A1");
        String flowKey = sanitizeDir(config.getProcDefKey(), "flow");
        String englishName = resolveEnglishName(config);
        String flowName = sanitizeDir(englishName, sanitizeName(config.getChineseName(), "流程"));
        String flowDir = flowName + "_" + flowKey;
        String baseDir = "generated-dirs/" + modelDir + "/" + flowDir;
        String flowPascal = toPascal(flowKey, "Flow");
        String packageName = normalizePackage(config.getPackagePath(), flowKey);

        List<GeneratedFileDto> files = new ArrayList<>();
        int moduleCount = 0;

        // 流程说明文件
        writeFile(root, baseDir + "/README.md",
                buildFlowReadme(config, flowDir, nodes), "doc", files);

        // 前端：流程 API + 入口页
        writeFile(root, baseDir + "/frontend/api/" + flowKey + ".js",
                buildFrontApi(flowKey, nodes), "frontend", files);
        writeFile(root, baseDir + "/frontend/views/" + flowKey + "/index.vue",
                buildFlowVue(flowDir, flowKey), "frontend", files);

        // 后端：Controller / Service / DTO / Mapper / XML
        String javaBase = baseDir + "/backend/" + packageName.replace('.', '/') + "/";
        writeFile(root, javaBase + "controller/" + flowPascal + "Controller.java",
                buildController(packageName, flowPascal, flowKey), "backend", files);
        writeFile(root, javaBase + "service/I" + flowPascal + "Service.java",
                buildService(packageName, flowPascal), "backend", files);
        writeFile(root, javaBase + "service/impl/" + flowPascal + "ServiceImpl.java",
                buildServiceImpl(packageName, flowPascal), "backend", files);
        writeFile(root, javaBase + "domain/dto/" + flowPascal + "Dto.java",
                buildDto(packageName, flowPascal, nodes), "backend", files);
        writeFile(root, javaBase + "mapper/" + flowPascal + "Mapper.java",
                buildMapper(packageName, flowPascal), "backend", files);
        writeFile(root, baseDir + "/backend/" + packageName.replace('.', '/')
                + "/resources/mapper/" + flowPascal + "Mapper.xml",
                buildMapperXml(packageName, flowPascal), "backend", files);

        // 逐节点生成：节点页面/说明 + 每个参数一个前后端模块目录
        int nodeIndex = 0;
        for (FlowCustomNodeConfig node : nodes)
        {
            nodeIndex++;
            String nodeAlias = sanitizeDir(firstNonBlank(node.getAlias(), node.getNodeKey(), "node" + nodeIndex), "node" + nodeIndex);
            String nodeName = sanitizeName(node.getNodeName(), nodeAlias);
            String nodeDirName = pad(nodeIndex) + "_" + nodeAlias + "_" + nodeName;
            String nodeBase = baseDir + "/frontend/views/" + flowKey + "/nodes/" + nodeDirName;

            writeFile(root, nodeBase + "/index.vue",
                    buildNodeVue(nodeDirName, nodeAlias, nodeName), "frontend", files);
            writeFile(root, nodeBase + "/README.md",
                    buildNodeReadme(node, nodeDirName, nodeAlias), "doc", files);

            List<String> params = parseParams(node.getParamsJson(), nodeAlias);
            for (String rawParam : params)
            {
                String param = sanitizeDir(rawParam, "param");
                String paramPascal = toPascal(param, "Param");
                // 前端参数模块
                writeFile(root, nodeBase + "/params/" + param + "/index.vue",
                        buildParamVue(nodeDirName, param, nodeName), "frontend", files);
                writeFile(root, nodeBase + "/params/" + param + "/README.md",
                        buildParamReadme(node, param, nodeName), "doc", files);
                // 后端参数模块
                writeFile(root, javaBase + "nodes/" + nodeAlias + "/" + param + "/"
                        + paramPascal + "Handler.java",
                        buildParamHandler(packageName, nodeAlias, param, paramPascal, nodeName), "backend", files);
                writeFile(root, javaBase + "nodes/" + nodeAlias + "/" + param + "/README.md",
                        buildParamReadme(node, param, nodeName), "doc", files);
                moduleCount++;
            }
        }

        FlowCustomDirectoryResultDto result = new FlowCustomDirectoryResultDto();
        result.setRootDir(baseDir);
        result.setFlowDir(flowDir);
        result.setNodeCount(nodes.size());
        result.setModuleCount(moduleCount);
        result.setFiles(files);
        result.setTreeText(buildTreeText(baseDir, files));
        result.setMessage("目录生成完成：" + nodes.size() + " 个节点，" + moduleCount + " 个参数模块，共 " + files.size() + " 个文件");
        return result;
    }

    /* ------------------------------ 内容构建 ------------------------------ */

    private String buildFlowReadme(FlowCustomConfig config, String flowDir, List<FlowCustomNodeConfig> nodes)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("# ").append(value(config.getChineseName(), "流程")).append(" · 自定义开发目录\n\n");
        sb.append("> 本目录由「生成自定义文件目录」功能自动生成，可直接作为流程前端/后端开发的起点。\n\n");
        sb.append("## 流程信息\n\n");
        sb.append("| 项目 | 值 |\n| --- | --- |\n");
        sb.append("| 流程中文名称 | ").append(value(config.getChineseName(), "-")).append(" |\n");
        sb.append("| 流程英文名称 | ").append(value(resolveEnglishName(config), "-")).append(" |\n");
        sb.append("| 流程KEY | ").append(value(config.getProcDefKey(), "-")).append(" |\n");
        sb.append("| 模型分类 | ").append(value(config.getModelCategory(), "-")).append(" |\n");
        sb.append("| 目录名称 | ").append(flowDir).append(" |\n");
        sb.append("| 生成时间 | ").append(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date())).append(" |\n\n");
        sb.append("## 目录结构\n\n");
        sb.append("- `frontend/` 前端：流程入口页、节点页面、参数级模块组件\n");
        sb.append("- `backend/` 后端：Controller / Service / DTO / Mapper 骨架\n\n");
        sb.append("## 节点与参数\n\n");
        sb.append("| 序号 | 节点名称 | 节点KEY | 节点参数 |\n| --- | --- | --- | --- |\n");
        for (int i = 0; i < nodes.size(); i++)
        {
            FlowCustomNodeConfig node = nodes.get(i);
            sb.append("| ").append(i + 1).append(" | ")
                    .append(value(node.getNodeName(), "-")).append(" | ")
                    .append(value(firstNonBlank(node.getAlias(), node.getNodeKey()), "-")).append(" | ")
                    .append(String.join(", ", parseParams(node.getParamsJson(), ""))).append(" |\n");
        }
        sb.append("\n## 使用说明\n\n");
        sb.append("1. 根据业务补齐各参数模块的表单与校验逻辑；\n");
        sb.append("2. 在 Controller/Service 中实现具体业务方法；\n");
        sb.append("3. 参数模块按节点区分，不同节点的同名参数互不影响。\n");
        return sb.toString();
    }

    private String buildFrontApi(String flowKey, List<FlowCustomNodeConfig> nodes)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("import request from '@/utils/request'\n\n");
        sb.append("// 流程 KEY：").append(flowKey).append("，由「生成自定义文件目录」生成\n");
        for (FlowCustomNodeConfig node : nodes)
        {
            String nodeKey = sanitizeDir(firstNonBlank(node.getAlias(), node.getNodeKey(), "node"), "node");
            String pascal = toPascal(nodeKey, "Node");
            sb.append("export function submit").append(pascal).append("(data) {\n")
                    .append("  return request({ url: '/generated/").append(flowKey).append("/")
                    .append(nodeKey).append("/submit', method: 'post', data })\n}\n\n");
        }
        return sb.toString();
    }

    private String buildFlowVue(String flowDir, String flowKey)
    {
        return "<template>\n"
                + "  <div class=\"flow-page\">\n"
                + "    <div class=\"flow-page__head\">流程：" + escapeHtml(flowDir, flowKey) + "</div>\n"
                + "    <!-- 在此按流程顺序引入各节点页面：./nodes/ 下的 index.vue -->\n"
                + "  </div>\n"
                + "</template>\n\n"
                + "<script>\n"
                + "export default {\n"
                + "  name: '" + toPascal(flowKey, "Flow") + "Page',\n"
                + "  props: { config: { type: Object, default: () => ({}) } }\n"
                + "}\n"
                + "</script>\n\n"
                + "<style scoped>\n.flow-page { padding: 16px; background: #fff; }\n"
                + ".flow-page__head { font-size: 16px; font-weight: 500; margin-bottom: 16px; }\n</style>\n";
    }

    private String buildNodeVue(String nodeDirName, String nodeAlias, String nodeName)
    {
        return "<template>\n"
                + "  <div class=\"node-page\">\n"
                + "    <div class=\"node-page__head\">" + escapeHtml(nodeName, nodeAlias) + "</div>\n"
                + "    <!-- 在此引入 ./params/ 下的参数模块组件 -->\n"
                + "  </div>\n"
                + "</template>\n\n"
                + "<script>\n"
                + "export default {\n"
                + "  name: '" + toPascal(nodeAlias, "Node") + "Page',\n"
                + "  props: { config: { type: Object, default: () => ({}) } }\n"
                + "}\n"
                + "</script>\n\n"
                + "<style scoped>\n.node-page { padding: 16px; }\n"
                + ".node-page__head { font-size: 14px; font-weight: 500; margin-bottom: 12px; }\n</style>\n";
    }

    private String buildNodeReadme(FlowCustomNodeConfig node, String nodeDirName, String nodeAlias)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("# ").append(value(node.getNodeName(), nodeAlias)).append("\n\n");
        sb.append("- 节点目录：`").append(nodeDirName).append("`\n");
        sb.append("- 节点KEY：").append(value(firstNonBlank(node.getAlias(), node.getNodeKey()), "-")).append("\n");
        sb.append("- 节点类别：").append(value(node.getNodeCategory(), "-")).append("\n\n");
        sb.append("## 参数模块\n\n");
        List<String> params = parseParams(node.getParamsJson(), nodeAlias);
        if (params.isEmpty())
        {
            sb.append("（该节点未配置参数）\n");
        }
        else
        {
            for (String param : params)
            {
                sb.append("- `params/").append(sanitizeDir(param, "param")).append("/` — 参数用途见模块内 README\n");
            }
        }
        return sb.toString();
    }

    private String buildParamVue(String nodeDirName, String param, String nodeName)
    {
        String pascal = toPascal(param, "Param");
        return "<template>\n"
                + "  <div class=\"param-module\">\n"
                + "    <el-form-item label=\"" + escapeHtml(param, "参数") + "\">\n"
                + "      <el-input v-model=\"value\" />\n"
                + "    </el-form-item>\n"
                + "  </div>\n"
                + "</template>\n\n"
                + "<script>\n"
                + "export default {\n"
                + "  name: '" + pascal + "Module',\n"
                + "  props: { value: { type: [String, Number], default: '' } }\n"
                + "}\n"
                + "</script>\n\n"
                + "<style scoped>\n.param-module { padding: 4px 0; }\n</style>\n";
    }

    private String buildParamReadme(FlowCustomNodeConfig node, String param, String nodeName)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("# 参数模块：").append(param).append("\n\n");
        sb.append("- 所属节点：").append(value(node.getNodeName(), "-")).append("\n");
        sb.append("- 参数标识：").append(param).append("\n");
        sb.append("- 参数用途：由节点配置维护，请在此补充该参数在流程中的业务含义与校验规则。\n\n");
        sb.append("> 该模块由节点参数「").append(param).append("」生成；不同节点的参数各自独立成模块。\n");
        return sb.toString();
    }

    private String buildController(String packageName, String flowPascal, String flowKey)
    {
        return "package " + packageName + ".controller;\n\n"
                + "import org.springframework.web.bind.annotation.*;\n"
                + "import com.ruoyi.common.core.controller.BaseController;\n"
                + "import com.ruoyi.common.core.domain.AjaxResult;\n"
                + "import " + packageName + ".domain.dto." + flowPascal + "Dto;\n\n"
                + "/** " + flowKey + " 流程接口骨架 */\n"
                + "@RestController\n@RequestMapping(\"/generated/" + flowKey + "\")\n"
                + "public class " + flowPascal + "Controller extends BaseController\n{\n"
                + "    @PostMapping(\"/{nodeKey}/submit\")\n"
                + "    public AjaxResult submit(@PathVariable String nodeKey, @RequestBody " + flowPascal + "Dto dto)\n"
                + "    {\n"
                + "        // TODO 按节点实现业务提交逻辑\n"
                + "        return success();\n"
                + "    }\n"
                + "}\n";
    }

    private String buildService(String packageName, String flowPascal)
    {
        return "package " + packageName + ".service;\n\n"
                + "import " + packageName + ".domain.dto." + flowPascal + "Dto;\n\n"
                + "public interface I" + flowPascal + "Service\n{\n"
                + "    int submit(" + flowPascal + "Dto dto);\n"
                + "}\n";
    }

    private String buildServiceImpl(String packageName, String flowPascal)
    {
        return "package " + packageName + ".service.impl;\n\n"
                + "import org.springframework.stereotype.Service;\n"
                + "import " + packageName + ".domain.dto." + flowPascal + "Dto;\n"
                + "import " + packageName + ".service.I" + flowPascal + "Service;\n\n"
                + "@Service\npublic class " + flowPascal + "ServiceImpl implements I" + flowPascal + "Service\n{\n"
                + "    @Override\n    public int submit(" + flowPascal + "Dto dto)\n    {\n"
                + "        // TODO 实现业务逻辑\n"
                + "        return 1;\n"
                + "    }\n"
                + "}\n";
    }

    private String buildDto(String packageName, String flowPascal, List<FlowCustomNodeConfig> nodes)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("package ").append(packageName).append(".domain.dto;\n\n");
        sb.append("import lombok.Data;\n\n");
        sb.append("@Data\npublic class ").append(flowPascal).append("Dto\n{\n");
        Set<String> seen = new HashSet<>();
        for (FlowCustomNodeConfig node : nodes)
        {
            for (String rawParam : parseParams(node.getParamsJson(), ""))
            {
                String javaName = toJavaName(rawParam);
                if (seen.add(javaName))
                {
                    sb.append("    private String ").append(javaName).append(";\n");
                }
            }
        }
        if (seen.isEmpty())
        {
            sb.append("    private String remark;\n");
        }
        sb.append("}\n");
        return sb.toString();
    }

    private String buildMapper(String packageName, String flowPascal)
    {
        return "package " + packageName + ".mapper;\n\n"
                + "import " + packageName + ".domain.dto." + flowPascal + "Dto;\n\n"
                + "public interface " + flowPascal + "Mapper\n{\n"
                + "    int insert(" + flowPascal + "Dto dto);\n"
                + "}\n";
    }

    private String buildMapperXml(String packageName, String flowPascal)
    {
        return "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n"
                + "<!DOCTYPE mapper PUBLIC \"-//mybatis.org//DTD Mapper 3.0//EN\" \"http://mybatis.org/dtd/mybatis-3-mapper.dtd\">\n"
                + "<mapper namespace=\"" + packageName + ".mapper." + flowPascal + "Mapper\">\n"
                + "    <!-- TODO 按业务表补齐 insert 语句 -->\n"
                + "</mapper>\n";
    }

    private String buildParamHandler(String packageName, String nodeAlias, String param,
                                     String paramPascal, String nodeName)
    {
        return "package " + packageName + ".nodes." + sanitizePackageSegment(nodeAlias) + "."
                + sanitizePackageSegment(param) + ";\n\n"
                + "/**\n * 参数模块：" + param + "\n"
                + " * 所属节点：" + nodeName + "\n"
                + " * TODO 在此实现该参数的业务处理逻辑\n"
                + " */\npublic class " + paramPascal + "Handler\n{\n"
                + "}\n";
    }

    /* ------------------------------ 通用处理 ------------------------------ */

    /**
     * 解析流程英文名称：优先配置表填写值，其次流程定义 XML 的 englishName 属性，最后为空。
     */
    private String resolveEnglishName(FlowCustomConfig config)
    {
        if (StringUtils.isNotBlank(config.getEnglishName()))
        {
            return config.getEnglishName().trim();
        }
        String procDefKey = config.getProcDefKey();
        if (StringUtils.isBlank(procDefKey))
        {
            return "";
        }
        try
        {
            ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionKey(procDefKey).latestVersion().singleResult();
            if (definition == null)
            {
                return "";
            }
            String xml;
            try (InputStream in = repositoryService.getResourceAsStream(
                    definition.getDeploymentId(), definition.getResourceName()))
            {
                if (in == null)
                {
                    return "";
                }
                xml = IOUtils.toString(in, StandardCharsets.UTF_8.name());
            }
            java.util.regex.Matcher matcher = java.util.regex.Pattern
                    .compile("<process\\b[^>]*?\\b(?:[A-Za-z0-9_]+:)?englishName\\s*=\\s*\"([^\"]*)\"",
                            java.util.regex.Pattern.DOTALL)
                    .matcher(xml);
            if (matcher.find() && StringUtils.isNotBlank(matcher.group(1)))
            {
                return matcher.group(1).trim();
            }
        }
        catch (Exception e)
        {
            // 读取流程定义 XML 失败不影响目录生成，回退中文名
        }
        return "";
    }

    private List<String> parseParams(String paramsJson, String fallback)
    {
        List<String> result = new ArrayList<>();
        if (StringUtils.isNotBlank(paramsJson))
        {
            try
            {
                JsonNode arr = objectMapper.readTree(paramsJson);
                if (arr.isArray())
                {
                    for (JsonNode item : arr)
                    {
                        String v = item.asText("");
                        if (StringUtils.isNotBlank(v))
                        {
                            result.add(v.trim());
                        }
                    }
                }
                else if (!arr.isNull() && StringUtils.isNotBlank(arr.asText()))
                {
                    result.add(arr.asText().trim());
                }
            }
            catch (Exception e)
            {
                // 兼容非 JSON 的逗号分隔文本
                for (String part : paramsJson.split(","))
                {
                    if (StringUtils.isNotBlank(part))
                    {
                        result.add(part.trim());
                    }
                }
            }
        }
        if (result.isEmpty() && StringUtils.isNotBlank(fallback))
        {
            result.add(fallback);
        }
        return result;
    }

    private String buildTreeText(String baseDir, List<GeneratedFileDto> files)
    {
        StringBuilder sb = new StringBuilder();
        sb.append(baseDir).append("/\n");
        List<String> paths = new ArrayList<>();
        for (GeneratedFileDto file : files)
        {
            paths.add(file.getPath());
        }
        java.util.Collections.sort(paths);
        String prefix = baseDir + "/";
        for (int i = 0; i < paths.size(); i++)
        {
            String rel = paths.get(i).startsWith(prefix) ? paths.get(i).substring(prefix.length()) : paths.get(i);
            boolean last = i == paths.size() - 1;
            sb.append(last ? "└── " : "├── ").append(rel).append("\n");
        }
        return sb.toString();
    }

    private Path resolveRoot()
    {
        String base = StringUtils.defaultIfBlank(generateRoot, System.getProperty("user.dir"));
        Path root = Paths.get(base).toAbsolutePath().normalize();
        if (!Files.isDirectory(root.resolve("ruoyi-ui")) || !Files.isDirectory(root.resolve("ruoyi-flowable")))
        {
            throw new ServiceException("生成失败：请在项目根目录启动后端，或配置 ruoyi.flowable.custom.generate.root");
        }
        return root;
    }

    private void writeFile(Path root, String relativePath, String content, String category, List<GeneratedFileDto> files)
    {
        try
        {
            Path target = root.resolve(relativePath).normalize();
            Files.createDirectories(target.getParent());
            String action = Files.exists(target) ? "update" : "create";
            Files.write(target, content.getBytes(StandardCharsets.UTF_8));
            GeneratedFileDto file = new GeneratedFileDto();
            file.setPath(relativePath.replace('\\', '/'));
            file.setCategory(category);
            file.setAction(action);
            files.add(file);
        }
        catch (IOException e)
        {
            throw new ServiceException("写入文件失败：" + relativePath + "，" + e.getMessage());
        }
    }

    private String normalizePackage(String packagePath, String flowKey)
    {
        String source = StringUtils.defaultIfBlank(packagePath,
                "com.ruoyi.flowable.generated." + flowKey);
        String[] segments = source.split("\\.");
        StringBuilder result = new StringBuilder();
        for (String segment : segments)
        {
            if (StringUtils.isBlank(segment))
            {
                continue;
            }
            if (result.length() > 0)
            {
                result.append('.');
            }
            result.append(sanitizePackageSegment(segment));
        }
        if (result.length() == 0)
        {
            result.append("com.ruoyi.flowable.generated.").append(sanitizePackageSegment(flowKey));
        }
        return result.toString();
    }

    private String sanitizePackageSegment(String value)
    {
        String s = StringUtils.defaultIfBlank(value, "flow").toLowerCase().replaceAll("[^a-z0-9_]", "_");
        if (!s.matches("[a-z_][a-z0-9_]*"))
        {
            s = "flow_" + s;
        }
        return s;
    }

    private String sanitizeDir(String value, String defaultValue)
    {
        String s = StringUtils.defaultIfBlank(value, defaultValue).replaceAll("[^A-Za-z0-9_-]", "_");
        return s.isEmpty() ? defaultValue : s;
    }

    /** 名称保留中文/字母/数字/下划线，其它字符转下划线，用于目录名展示 */
    private String sanitizeName(String value, String defaultValue)
    {
        String s = StringUtils.defaultIfBlank(value, defaultValue).replaceAll("[^\\u4e00-\\u9fa5A-Za-z0-9_-]", "_");
        return s.isEmpty() ? defaultValue : s;
    }

    private String toPascal(String value, String fallback)
    {
        String source = StringUtils.defaultIfBlank(value, fallback);
        String[] parts = source.replaceAll("[^A-Za-z0-9]+", "_").split("_");
        StringBuilder sb = new StringBuilder();
        for (String part : parts)
        {
            if (part.isEmpty())
            {
                continue;
            }
            sb.append(Character.toUpperCase(part.charAt(0))).append(part.substring(1));
        }
        if (sb.length() == 0)
        {
            sb.append(fallback);
        }
        if (Character.isDigit(sb.charAt(0)))
        {
            sb.insert(0, "Flow");
        }
        return sb.toString();
    }

    private String toJavaName(String field)
    {
        String s = field.replaceAll("[^A-Za-z0-9_]", "_");
        if (s.isEmpty() || Character.isDigit(s.charAt(0)))
        {
            s = "field_" + s;
        }
        s = java.util.regex.Pattern.compile("_([a-zA-Z0-9])")
                .matcher("_" + s)
                .replaceAll(m -> m.group(1).toUpperCase());
        if (!Character.isLowerCase(s.charAt(0)))
        {
            s = Character.toLowerCase(s.charAt(0)) + s.substring(1);
        }
        if (JAVA_KEYWORDS.contains(s))
        {
            s = s + "Value";
        }
        return s;
    }

    private String pad(int n)
    {
        return String.format("%02d", n);
    }

    private String firstNonBlank(String... values)
    {
        for (String v : values)
        {
            if (StringUtils.isNotBlank(v))
            {
                return v;
            }
        }
        return "";
    }

    private String value(String v, String defaultValue)
    {
        return StringUtils.defaultIfBlank(v, defaultValue);
    }

    private String escapeHtml(String value, String defaultValue)
    {
        return StringUtils.defaultIfBlank(value, defaultValue)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
}
