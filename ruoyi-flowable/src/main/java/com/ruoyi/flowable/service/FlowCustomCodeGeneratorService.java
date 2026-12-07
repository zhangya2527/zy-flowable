package com.ruoyi.flowable.service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import jakarta.annotation.Resource;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.flowable.domain.FlowCustomConfig;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import com.ruoyi.flowable.domain.FlowCustomRelease;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigPackageDto;
import com.ruoyi.flowable.domain.dto.FlowCustomGenerateResultDto;
import com.ruoyi.flowable.domain.dto.GeneratedFileDto;
import com.ruoyi.flowable.mapper.FlowCustomConfigMapper;
import com.ruoyi.flowable.mapper.FlowCustomReleaseMapper;

/**
 * 流程自定义代码生成器
 *
 * 只读取已发布配置包，生成独立前端页面与后台代码骨架。
 *
 * @author ruoyi
 */
@Service
public class FlowCustomCodeGeneratorService
{
    private static final String YES = "1";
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
    private FlowCustomReleaseMapper releaseMapper;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Value("${ruoyi.flowable.custom.generate.root:}")
    private String generateRoot;

    /**
     * 根据配置ID生成代码
     */
    public FlowCustomGenerateResultDto generate(Long configId)
    {
        FlowCustomConfig config = configMapper.selectByConfigId(configId);
        if (config == null)
        {
            throw new ServiceException("流程自定义配置不存在或已删除");
        }
        if (config.getPublishedVersion() == null)
        {
            throw new ServiceException("请先发布配置，再生成代码");
        }
        FlowCustomRelease release = releaseMapper.selectByConfigIdAndVersion(configId, config.getPublishedVersion());
        if (release == null || StringUtils.isBlank(release.getPackageJson()))
        {
            throw new ServiceException("已发布配置包不存在，请重新发布");
        }
        FlowCustomConfigPackageDto pkg;
        try
        {
            pkg = objectMapper.readValue(release.getPackageJson(), FlowCustomConfigPackageDto.class);
        }
        catch (Exception e)
        {
            throw new ServiceException("已发布配置包解析失败：" + e.getMessage());
        }
        return generateFromPackage(pkg, release);
    }

    /**
     * 根据配置包生成代码（供内部或后续扩展调用）
     */
    public FlowCustomGenerateResultDto generateFromPackage(FlowCustomConfigPackageDto pkg, FlowCustomRelease release)
    {
        if (pkg == null || pkg.getConfig() == null)
        {
            throw new ServiceException("配置包内容为空");
        }
        FlowCustomConfig config = pkg.getConfig();
        List<FlowCustomNodeConfig> nodes = pkg.getNodes() == null ? new ArrayList<>() : pkg.getNodes();
        List<FlowCustomNodeConfig> targets = new ArrayList<>();
        for (FlowCustomNodeConfig node : nodes)
        {
            if (node != null && (YES.equals(node.getCustomPage()) || YES.equals(node.getCustomCode())))
            {
                targets.add(node);
            }
        }
        if (targets.isEmpty())
        {
            throw new ServiceException("没有需要生成代码的节点，请先启用自定义页面或自定义代码");
        }

        Path root = resolveRoot();
        String modelDir = sanitizeDir(config.getModelCategory(), "A1");
        String flowDir = sanitizeDir(config.getProcDefKey(), "flow");
        String packageName = normalizePackage(config.getPackagePath(), config.getModelCategory(), config.getProcDefKey());
        String apiFile = "src/api/flowable/generated/" + flowDir + ".js";
        Map<String, List<String>> apiFunctions = new LinkedHashMap<>();
        List<GeneratedFileDto> files = new ArrayList<>();

        for (FlowCustomNodeConfig node : targets)
        {
            String className = toPascal(node.getAlias(), node.getNodeKey());
            List<GenField> fields = parseFields(node.getFieldSchemaJson());
            if (YES.equals(node.getCustomPage()))
            {
                String vuePath = "ruoyi-ui/src/views/flowable/custom/generated/" + modelDir + "/" + flowDir + "/" + className + ".vue";
                writeFile(root, vuePath, buildVuePage(config, node, className, fields), "frontend", files);
                apiFunctions.computeIfAbsent(flowDir, key -> new ArrayList<>())
                        .add(buildApiFunction(config, node, className));
            }
            if (YES.equals(node.getCustomCode()))
            {
                writeBackendFiles(root, packageName, flowDir, config, node, className, fields, files);
            }
        }
        if (!apiFunctions.isEmpty())
        {
            writeFile(root, "ruoyi-ui/" + apiFile, buildApiFile(apiFunctions.get(flowDir)), "frontend", files);
        }

        String manifest;
        try
        {
            manifest = objectMapper.writeValueAsString(files);
        }
        catch (Exception e)
        {
            throw new ServiceException("生成文件清单序列化失败：" + e.getMessage());
        }
        if (release != null && release.getReleaseId() != null)
        {
            releaseMapper.updateGeneratedFiles(release.getReleaseId(), manifest, "");
        }

        FlowCustomGenerateResultDto result = new FlowCustomGenerateResultDto();
        result.setReleaseId(release == null ? null : release.getReleaseId());
        result.setVersion(release == null ? null : release.getVersion());
        result.setFiles(files);
        result.setMessage("生成完成，共 " + files.size() + " 个文件");
        return result;
    }

    /* ------------------------------ 前端生成 ------------------------------ */

    private String buildVuePage(FlowCustomConfig config, FlowCustomNodeConfig node, String className, List<GenField> fields)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("<template>\n");
        sb.append("  <div class=\"custom-page\">\n");
        sb.append("    <div class=\"custom-page__head\">\n");
        sb.append("      <span class=\"custom-page__title\">").append(escapeHtml(node.getPageTitle(), node.getNodeName())).append("</span>\n");
        sb.append("      <span class=\"custom-page__desc\">").append(escapeHtml(node.getDescription(), "")).append("</span>\n");
        sb.append("    </div>\n");
        sb.append("    <el-form ref=\"form\" :model=\"form\" :rules=\"rules\" label-width=\"140px\" size=\"small\">\n");
        for (GenField field : fields)
        {
            if (!field.visible)
            {
                continue;
            }
            sb.append("      <el-form-item label=\"").append(escapeHtml(field.label, field.field)).append("\" prop=\"")
                    .append(field.javaName).append("\">\n");
            sb.append(buildControl(field));
            sb.append("      </el-form-item>\n");
        }
        sb.append("      <el-form-item>\n");
        sb.append("        <el-button type=\"primary\" :loading=\"loading\" @click=\"submitForm\">提交</el-button>\n");
        sb.append("      </el-form-item>\n");
        sb.append("    </el-form>\n");
        sb.append("  </div>\n");
        sb.append("</template>\n\n");

        sb.append("<script>\n");
        sb.append("import { submit").append(className).append(" } from '@/api/flowable/generated/")
                .append(sanitizeDir(config.getProcDefKey(), "flow")).append("'\n\n");
        sb.append("export default {\n");
        sb.append("  name: '").append(className).append("Page',\n");
        sb.append("  props: { config: { type: Object, default: () => ({}) } },\n");
        sb.append("  data() {\n    return {\n      loading: false,\n      form: {\n");
        for (GenField field : fields)
        {
            sb.append("        ").append(field.javaName).append(": ").append(defaultValue(field)).append(",\n");
        }
        sb.append("      },\n      rules: {\n");
        for (GenField field : fields)
        {
            if (!field.visible || !field.required)
            {
                continue;
            }
            sb.append("        ").append(field.javaName).append(": [{ required: true, message: '请输入")
                    .append(escapeJs(field.label, field.field)).append("', trigger: '")
                    .append(triggerOf(field)).append("' }],\n");
        }
        sb.append("      },\n      options: {\n");
        for (GenField field : fields)
        {
            sb.append("        ").append(field.javaName).append("Options: ")
                    .append(toJsArray(field.options)).append(",\n");
        }
        sb.append("      }\n    }\n  },\n");
        sb.append("  methods: {\n");
        sb.append("    submitForm() {\n");
        sb.append("      this.$refs.form.validate(valid => {\n");
        sb.append("        if (!valid) return\n");
        sb.append("        this.loading = true\n");
        sb.append("        submit").append(className).append("(this.form).then(() => {\n");
        sb.append("          this.$modal.msgSuccess('提交成功')\n");
        sb.append("        }).finally(() => { this.loading = false })\n");
        sb.append("      })\n");
        sb.append("    }\n");
        sb.append("  }\n");
        sb.append("}\n");
        sb.append("</script>\n\n");
        sb.append("<style scoped>\n");
        sb.append(".custom-page { padding: 16px; background: #fff; }\n");
        sb.append(".custom-page__head { display: flex; align-items: baseline; margin-bottom: 16px; }\n");
        sb.append(".custom-page__title { font-size: 16px; font-weight: 500; color: #303133; }\n");
        sb.append(".custom-page__desc { margin-left: 12px; font-size: 12px; color: #909399; }\n");
        sb.append("</style>\n");
        return sb.toString();
    }

    private String buildControl(GenField field)
    {
        String widget = StringUtils.defaultIfBlank(field.widget, "text").toLowerCase();
        String model = "form." + field.javaName;
        String options = "options." + field.javaName + "Options";
        if (widget.contains("number"))
        {
            return "        <el-input-number v-model=\"" + model + "\" :min=\"0\" controls-position=\"right\" />\n";
        }
        if (widget.contains("date"))
        {
            String type = widget.contains("datetime") ? "datetime" : "date";
            return "        <el-date-picker v-model=\"" + model + "\" type=\"" + type
                    + "\" value-format=\"yyyy-MM-dd" + (widget.contains("datetime") ? " HH:mm:ss" : "") + "\" />\n";
        }
        if (widget.contains("select") || widget.contains("radio") || widget.contains("checkbox"))
        {
            String tag = widget.contains("radio") ? "el-radio-group" : (widget.contains("checkbox") ? "el-checkbox-group" : "el-select");
            String itemTag = widget.contains("radio") ? "el-radio" : (widget.contains("checkbox") ? "el-checkbox" : "el-option");
            String valueAttr = widget.contains("select") ? ":value" : "label";
            return "        <" + tag + " v-model=\"" + model + "\">\n"
                    + "          <" + itemTag + " v-for=\"item in " + options + "\" :key=\"item.value\" "
                    + valueAttr + "=\"item.value\">{{ item.label }}</" + itemTag + ">\n"
                    + "        </" + tag + ">\n";
        }
        if (widget.contains("textarea"))
        {
            return "        <el-input v-model=\"" + model + "\" type=\"textarea\" :rows=\"3\" />\n";
        }
        return "        <el-input v-model=\"" + model + "\" />\n";
    }

    private String buildApiFunction(FlowCustomConfig config, FlowCustomNodeConfig node, String className)
    {
        String path = "/generated/" + sanitizeDir(config.getProcDefKey(), "flow") + "/" + sanitizeDir(node.getNodeKey(), "node") + "/submit";
        return "export function submit" + className + "(data) {\n"
                + "  return request({\n"
                + "    url: '" + path + "',\n"
                + "    method: 'post',\n"
                + "    data: data\n"
                + "  })\n"
                + "}\n";
    }

    private String buildApiFile(List<String> functions)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("import request from '@/utils/request'\n\n");
        for (String function : functions)
        {
            sb.append(function).append("\n");
        }
        return sb.toString();
    }

    /* ------------------------------ 后台生成 ------------------------------ */

    private void writeBackendFiles(Path root, String packageName, String flowDir, FlowCustomConfig config,
                                   FlowCustomNodeConfig node, String className, List<GenField> fields,
                                   List<GeneratedFileDto> files)
    {
        String nodePackage = packageName + "." + sanitizePackageSegment(node.getAlias());
        String javaBase = "ruoyi-flowable/src/main/java/" + nodePackage.replace('.', '/') + "/";
        String dtoClass = className + "Dto";
        String mapperClass = className + "Mapper";
        String serviceClass = className + "Service";
        String serviceImplClass = className + "ServiceImpl";
        String tableName = sanitizeTableName(node.getTableName());

        writeFile(root, javaBase + "domain/dto/" + dtoClass + ".java", buildDto(nodePackage, dtoClass, className, fields), "backend", files);
        writeFile(root, javaBase + "mapper/" + mapperClass + ".java", buildMapper(nodePackage, mapperClass, dtoClass), "backend", files);
        writeFile(root, javaBase + "service/" + serviceClass + ".java", buildService(nodePackage, serviceClass, dtoClass), "backend", files);
        writeFile(root, javaBase + "service/impl/" + serviceImplClass + ".java",
                buildServiceImpl(nodePackage, serviceClass, serviceImplClass, mapperClass, dtoClass), "backend", files);
        writeFile(root, javaBase + "controller/" + className + "Controller.java",
                buildController(nodePackage, config, node, className, serviceClass, dtoClass), "backend", files);
        writeFile(root, "ruoyi-flowable/src/main/resources/mapper/generated/" + flowDir + "/" + mapperClass + ".xml",
                buildMapperXml(nodePackage, mapperClass, dtoClass, tableName, fields), "backend", files);
    }

    private String buildDto(String nodePackage, String dtoClass, String className, List<GenField> fields)
    {
        StringBuilder sb = new StringBuilder();
        sb.append("package ").append(nodePackage).append(".domain.dto;\n\n");
        sb.append("import java.math.BigDecimal;\n");
        sb.append("import java.time.LocalDateTime;\n");
        sb.append("import java.util.Date;\n");
        sb.append("import jakarta.validation.constraints.NotNull;\n");
        sb.append("import lombok.Data;\n\n");
        sb.append("@Data\npublic class ").append(dtoClass).append("\n{\n");
        for (GenField field : fields)
        {
            if (field.required)
            {
                sb.append("    @NotNull(message = \"").append(escapeJava(field.label, field.field)).append("不能为空\")\n");
            }
            sb.append("    private ").append(javaType(field)).append(" ").append(field.javaName).append(";\n");
        }
        sb.append("}\n");
        return sb.toString();
    }

    private String buildMapper(String nodePackage, String mapperClass, String dtoClass)
    {
        return "package " + nodePackage + ".mapper;\n\n"
                + "import " + nodePackage + ".domain.dto." + dtoClass + ";\n\n"
                + "public interface " + mapperClass + "\n{\n"
                + "    int insert(" + dtoClass + " dto);\n"
                + "}\n";
    }

    private String buildService(String nodePackage, String serviceClass, String dtoClass)
    {
        return "package " + nodePackage + ".service;\n\n"
                + "import " + nodePackage + ".domain.dto." + dtoClass + ";\n\n"
                + "public interface " + serviceClass + "\n{\n"
                + "    int submit(" + dtoClass + " dto);\n"
                + "}\n";
    }

    private String buildServiceImpl(String nodePackage, String serviceClass, String serviceImplClass,
                                    String mapperClass, String dtoClass)
    {
        return "package " + nodePackage + ".service.impl;\n\n"
                + "import jakarta.annotation.Resource;\n"
                + "import org.springframework.stereotype.Service;\n"
                + "import " + nodePackage + ".domain.dto." + dtoClass + ";\n"
                + "import " + nodePackage + ".mapper." + mapperClass + ";\n"
                + "import " + nodePackage + ".service." + serviceClass + ";\n\n"
                + "@Service\npublic class " + serviceImplClass + " implements " + serviceClass + "\n{\n"
                + "    @Resource\n    private " + mapperClass + " mapper;\n\n"
                + "    @Override\n    public int submit(" + dtoClass + " dto)\n    {\n"
                + "        return mapper.insert(dto);\n"
                + "    }\n"
                + "}\n";
    }

    private String buildController(String nodePackage, FlowCustomConfig config, FlowCustomNodeConfig node,
                                   String className, String serviceClass, String dtoClass)
    {
        String path = "/generated/" + sanitizeDir(config.getProcDefKey(), "flow") + "/" + sanitizeDir(node.getNodeKey(), "node");
        return "package " + nodePackage + ".controller;\n\n"
                + "import jakarta.annotation.Resource;\n"
                + "import org.springframework.web.bind.annotation.PostMapping;\n"
                + "import org.springframework.web.bind.annotation.RequestBody;\n"
                + "import org.springframework.web.bind.annotation.RequestMapping;\n"
                + "import org.springframework.web.bind.annotation.RestController;\n"
                + "import com.ruoyi.common.core.controller.BaseController;\n"
                + "import com.ruoyi.common.core.domain.AjaxResult;\n"
                + "import " + nodePackage + ".domain.dto." + dtoClass + ";\n"
                + "import " + nodePackage + ".service." + serviceClass + ";\n\n"
                + "@RestController\n@RequestMapping(\"" + path + "\")\n"
                + "public class " + className + "Controller extends BaseController\n{\n"
                + "    @Resource\n    private " + serviceClass + " service;\n\n"
                + "    @PostMapping(\"/submit\")\n"
                + "    public AjaxResult submit(@RequestBody " + dtoClass + " dto)\n    {\n"
                + "        return toAjax(service.submit(dto));\n"
                + "    }\n"
                + "}\n";
    }

    private String buildMapperXml(String nodePackage, String mapperClass, String dtoClass,
                                  String tableName, List<GenField> fields)
    {
        StringBuilder cols = new StringBuilder();
        StringBuilder values = new StringBuilder();
        for (int i = 0; i < fields.size(); i++)
        {
            GenField field = fields.get(i);
            if (i > 0)
            {
                cols.append(", ");
                values.append(", ");
            }
            cols.append("`").append(sanitizeColumn(field.field)).append("`");
            values.append("#{").append(field.javaName).append("}");
        }
        return "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n"
                + "<!DOCTYPE mapper PUBLIC \"-//mybatis.org//DTD Mapper 3.0//EN\" \"http://mybatis.org/dtd/mybatis-3-mapper.dtd\">\n"
                + "<mapper namespace=\"" + nodePackage + ".mapper." + mapperClass + "\">\n"
                + "    <insert id=\"insert\" parameterType=\"" + nodePackage + ".domain.dto." + dtoClass + "\">\n"
                + "        insert into `" + tableName + "` (" + cols + ")\n"
                + "        values (" + values + ")\n"
                + "    </insert>\n"
                + "</mapper>\n";
    }

    /* ------------------------------ 通用处理 ------------------------------ */

    private List<GenField> parseFields(String fieldSchemaJson)
    {
        List<GenField> result = new ArrayList<>();
        if (StringUtils.isNotBlank(fieldSchemaJson))
        {
            try
            {
                JsonNode array = objectMapper.readTree(fieldSchemaJson);
                if (array.isArray())
                {
                    for (JsonNode item : array)
                    {
                        GenField field = new GenField();
                        field.field = text(item, "field", text(item, "fieldCode", text(item, "code", "")));
                        field.label = text(item, "label", text(item, "name", field.field));
                        field.widget = text(item, "widget", text(item, "type", "text"));
                        field.required = item.path("required").asBoolean(false)
                                || "1".equals(item.path("required").asText(""));
                        field.visible = item.path("visible").asBoolean(true)
                                || !"0".equals(item.path("visible").asText("1"));
                        JsonNode options = item.get("options");
                        if (options != null && options.isArray())
                        {
                            for (JsonNode option : options)
                            {
                                if (option.isObject())
                                {
                                    field.options.add(text(option, "value", text(option, "label", "")));
                                }
                                else if (!option.asText().isEmpty())
                                {
                                    field.options.add(option.asText());
                                }
                            }
                        }
                        if (StringUtils.isNotBlank(field.field))
                        {
                            field.javaName = toJavaName(field.field);
                            result.add(field);
                        }
                    }
                }
            }
            catch (Exception e)
            {
                throw new ServiceException("字段 schema 解析失败：" + e.getMessage());
            }
        }
        if (result.isEmpty())
        {
            GenField fallback = new GenField();
            fallback.field = "remark";
            fallback.label = "备注";
            fallback.widget = "textarea";
            fallback.javaName = "remark";
            fallback.visible = true;
            result.add(fallback);
        }
        return result;
    }

    private String text(JsonNode node, String key, String defaultValue)
    {
        JsonNode value = node.get(key);
        return value == null || value.isNull() ? defaultValue : value.asText(defaultValue);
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
            throw new ServiceException("写入生成文件失败：" + relativePath + "，" + e.getMessage());
        }
    }

    private String normalizePackage(String packagePath, String modelCategory, String procDefKey)
    {
        String source = StringUtils.defaultIfBlank(packagePath,
                "com.ruoyi.flowable.generated." + modelCategory + "." + procDefKey);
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
            result.append("com.ruoyi.flowable.generated.flow");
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

    private String sanitizeTableName(String value)
    {
        String s = StringUtils.defaultIfBlank(value, "flow_custom_data");
        if (!s.matches("^[a-z][a-z0-9_]*$"))
        {
            throw new ServiceException("表名称不合法，无法生成代码：" + s);
        }
        return s;
    }

    private String toPascal(String alias, String fallback)
    {
        String source = StringUtils.defaultIfBlank(alias, fallback);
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
            sb.append("FlowNode");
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
        if (Character.isLowerCase(s.charAt(0)) == false)
        {
            s = Character.toLowerCase(s.charAt(0)) + s.substring(1);
        }
        if (JAVA_KEYWORDS.contains(s))
        {
            s = s + "Value";
        }
        return s;
    }

    private String sanitizeColumn(String field)
    {
        String s = field.replaceAll("[^A-Za-z0-9_]", "_");
        s = s.replaceAll("([a-z0-9])([A-Z])", "$1_$2").toLowerCase();
        if (s.isEmpty() || Character.isDigit(s.charAt(0)))
        {
            s = "field_" + s;
        }
        return s;
    }

    private String javaType(GenField field)
    {
        String widget = StringUtils.defaultIfBlank(field.widget, "text").toLowerCase();
        if (widget.contains("number"))
        {
            return "BigDecimal";
        }
        if (widget.contains("datetime"))
        {
            return "LocalDateTime";
        }
        if (widget.contains("date"))
        {
            return "Date";
        }
        return "String";
    }

    private String defaultValue(GenField field)
    {
        String type = javaType(field);
        if ("BigDecimal".equals(type))
        {
            return "0";
        }
        return "''";
    }

    private String triggerOf(GenField field)
    {
        String widget = StringUtils.defaultIfBlank(field.widget, "text").toLowerCase();
        return widget.contains("select") || widget.contains("radio") || widget.contains("checkbox") || widget.contains("date") || widget.contains("number")
                ? "change" : "blur";
    }

    private String toJsArray(List<String> options)
    {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < options.size(); i++)
        {
            if (i > 0)
            {
                sb.append(", ");
            }
            sb.append("{ label: '").append(escapeJs(options.get(i), options.get(i)))
                    .append("', value: '").append(escapeJs(options.get(i), options.get(i))).append("' }");
        }
        return sb.append("]").toString();
    }

    private String escapeHtml(String value, String defaultValue)
    {
        return StringUtils.defaultIfBlank(value, defaultValue)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    private String escapeJs(String value, String defaultValue)
    {
        return StringUtils.defaultIfBlank(value, defaultValue).replace("\\", "\\\\").replace("'", "\\'");
    }

    private String escapeJava(String value, String defaultValue)
    {
        return StringUtils.defaultIfBlank(value, defaultValue).replace("\\", "\\\\").replace("\"", "\\\"");
    }

    private static class GenField
    {
        private String field;
        private String label;
        private String widget;
        private String javaName;
        private boolean required;
        private boolean visible = true;
        private List<String> options = new ArrayList<>();
    }
}
