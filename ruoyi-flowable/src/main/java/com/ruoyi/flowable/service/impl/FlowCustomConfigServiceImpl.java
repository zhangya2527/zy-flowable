package com.ruoyi.flowable.service.impl;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Pattern;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.DateUtils;
import com.ruoyi.common.utils.SecurityUtils;
import org.apache.commons.lang3.StringUtils;
import com.ruoyi.flowable.domain.FlowCategory;
import com.ruoyi.flowable.domain.FlowCustomConfig;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import com.ruoyi.flowable.domain.FlowCustomRelease;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigPackageDto;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigSaveDto;
import com.ruoyi.flowable.domain.dto.FlowCustomRuntimeDto;
import com.ruoyi.flowable.mapper.FlowCategoryMapper;
import com.ruoyi.flowable.mapper.FlowCustomConfigMapper;
import com.ruoyi.flowable.mapper.FlowCustomNodeConfigMapper;
import com.ruoyi.flowable.mapper.FlowCustomReleaseMapper;
import com.ruoyi.flowable.service.IFlowCustomConfigService;

/**
 * 流程自定义配置Service业务层处理
 *
 * @author ruoyi
 */
@Service
public class FlowCustomConfigServiceImpl implements IFlowCustomConfigService
{
    private static final String DEFAULT_SCHEMA_VERSION = "1.0";
    private static final String STATUS_DRAFT = "draft";
    private static final String STATUS_PUBLISHED = "published";
    private static final String STATUS_ROLLBACK = "rollback";
    private static final String YES = "1";

    private static final Pattern MODEL_PATTERN = Pattern.compile("^[A-Za-z0-9_]+$");
    private static final Pattern ALIAS_PATTERN = Pattern.compile("^[A-Za-z][A-Za-z0-9_]*$");
    private static final Pattern TABLE_PATTERN = Pattern.compile("^[a-z][a-z0-9_]*$");
    private static final Pattern DEADLINE_PATTERN = Pattern.compile("^(?:\\d+D)?(?:\\d+H)?(?:\\d+M)?$");

    @Resource
    private FlowCustomConfigMapper configMapper;

    @Resource
    private FlowCustomNodeConfigMapper nodeMapper;

    @Resource
    private FlowCustomReleaseMapper releaseMapper;

    @Resource
    private FlowCategoryMapper categoryMapper;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public FlowCustomConfigPackageDto getConfigByCategoryId(Long categoryId)
    {
        if (categoryId == null)
        {
            throw new ServiceException("流程分类ID不能为空");
        }
        FlowCustomConfig config = configMapper.selectByCategoryId(categoryId);
        if (config == null)
        {
            FlowCategory category = categoryMapper.selectFlowCategoryById(categoryId);
            config = new FlowCustomConfig();
            config.setCategoryId(categoryId);
            if (category != null)
            {
                config.setProcDefKey(category.getProcDefKey());
                config.setModelCategory(StringUtils.isNotBlank(category.getClassType()) ? category.getClassType() : "A1");
                config.setChineseName(category.getCategoryName());
            }
            config.setTemplateNode("Start");
            config.setSchemaVersion(DEFAULT_SCHEMA_VERSION);
            config.setStatus(STATUS_DRAFT);
            config.setVersion(1);
            config.setCustomPage("0");
            config.setCustomCode("0");
            config.setCustomPrint("0");
            config.setDraftStrategy("self");
            config.setRepeatSkip("1");
        }
        FlowCustomConfigPackageDto pkg = new FlowCustomConfigPackageDto();
        pkg.setSchemaVersion(StringUtils.defaultIfBlank(config.getSchemaVersion(), DEFAULT_SCHEMA_VERSION));
        pkg.setConfig(config);
        List<FlowCustomNodeConfig> nodes = config.getConfigId() == null
                ? Collections.emptyList()
                : nodeMapper.selectByConfigId(config.getConfigId());
        pkg.setNodes(nodes);
        return pkg;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Long saveConfig(FlowCustomConfigSaveDto dto)
    {
        if (dto == null || dto.getCategoryId() == null)
        {
            throw new ServiceException("流程分类ID不能为空");
        }
        FlowCategory category = categoryMapper.selectFlowCategoryById(dto.getCategoryId());
        if (category == null)
        {
            throw new ServiceException("流程分类不存在或已删除");
        }
        if (!categoryMapper.selectChildrenByParentId(category.getCategoryId()).isEmpty())
        {
            throw new ServiceException("只有末级流程分类可以配置自定义页面与后台代码");
        }
        String procDefKey = StringUtils.isNotBlank(dto.getProcDefKey()) ? dto.getProcDefKey() : category.getProcDefKey();
        if (StringUtils.isBlank(procDefKey))
        {
            throw new ServiceException("末级流程分类尚未绑定流程定义");
        }
        dto.setProcDefKey(procDefKey);
        normalizeConfig(dto, category);

        String username = SecurityUtils.getUsername();
        Date now = DateUtils.getNowDate();
        FlowCustomConfig exist = configMapper.selectByCategoryId(dto.getCategoryId());
        if (exist == null)
        {
            dto.setConfigId(null);
            dto.setCreateBy(username);
            dto.setCreateTime(now);
            dto.setStatus(STATUS_DRAFT);
            dto.setVersion(1);
            dto.setPublishedVersion(null);
            configMapper.insert(dto);
        }
        else
        {
            dto.setConfigId(exist.getConfigId());
            dto.setStatus(exist.getStatus());
            dto.setVersion(exist.getVersion());
            dto.setPublishedVersion(exist.getPublishedVersion());
            dto.setUpdateBy(username);
            dto.setUpdateTime(now);
            configMapper.update(dto);
        }
        Long configId = dto.getConfigId();

        List<FlowCustomNodeConfig> nodes = dto.getNodes() == null ? Collections.emptyList() : dto.getNodes();
        validateConfig(dto, nodes);

        nodeMapper.deleteByConfigId(configId, username);
        Set<String> aliases = new HashSet<>();
        for (FlowCustomNodeConfig node : nodes)
        {
            if (node == null)
            {
                continue;
            }
            normalizeNode(node, dto, username, now);
            validateNode(node, aliases);
            nodeMapper.insert(node);
        }
        return configId;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteConfig(Long configId)
    {
        FlowCustomConfig config = configMapper.selectByConfigId(configId);
        if (config == null)
        {
            throw new ServiceException("流程自定义配置不存在或已删除");
        }
        String username = SecurityUtils.getUsername();
        nodeMapper.deleteByConfigId(configId, username);
        return configMapper.deleteById(configId, username);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String publish(Long configId)
    {
        FlowCustomConfig config = configMapper.selectByConfigId(configId);
        if (config == null)
        {
            throw new ServiceException("流程自定义配置不存在或已删除");
        }
        List<FlowCustomNodeConfig> nodes = nodeMapper.selectByConfigId(configId);
        validateConfig(config, nodes);

        int nextVersion = (config.getPublishedVersion() == null ? 0 : config.getPublishedVersion()) + 1;
        String username = SecurityUtils.getUsername();
        Date now = DateUtils.getNowDate();

        config.setVersion(nextVersion);
        config.setStatus(STATUS_PUBLISHED);
        configMapper.updatePublishedVersion(configId, nextVersion, STATUS_PUBLISHED, username);

        for (FlowCustomNodeConfig node : nodes)
        {
            node.setVersion(nextVersion);
            node.setStatus(STATUS_PUBLISHED);
            node.setUpdateBy(username);
            node.setUpdateTime(now);
            nodeMapper.update(node);
        }

        FlowCustomConfigPackageDto pkg = new FlowCustomConfigPackageDto();
        pkg.setSchemaVersion(StringUtils.defaultIfBlank(config.getSchemaVersion(), DEFAULT_SCHEMA_VERSION));
        pkg.setConfig(config);
        pkg.setNodes(nodes);

        String packageJson;
        try
        {
            packageJson = objectMapper.writeValueAsString(pkg);
        }
        catch (Exception e)
        {
            throw new ServiceException("配置包序列化失败：" + e.getMessage());
        }

        FlowCustomRelease release = new FlowCustomRelease();
        release.setConfigId(configId);
        release.setProcDefKey(config.getProcDefKey());
        release.setVersion(nextVersion);
        release.setSchemaVersion(pkg.getSchemaVersion());
        release.setStatus(STATUS_PUBLISHED);
        release.setPackageJson(packageJson);
        release.setGeneratedFiles("[]");
        release.setChecksum(md5(packageJson));
        release.setPublishBy(username);
        release.setPublishTime(now);
        release.setCreateBy(username);
        release.setCreateTime(now);
        releaseMapper.insert(release);
        return "发布成功，版本 v" + nextVersion;
    }

    @Override
    public FlowCustomConfigPackageDto exportConfig(Long configId)
    {
        FlowCustomConfig config = configMapper.selectByConfigId(configId);
        if (config == null)
        {
            throw new ServiceException("流程自定义配置不存在或已删除");
        }
        FlowCustomConfigPackageDto pkg = new FlowCustomConfigPackageDto();
        pkg.setSchemaVersion(StringUtils.defaultIfBlank(config.getSchemaVersion(), DEFAULT_SCHEMA_VERSION));
        pkg.setConfig(config);
        pkg.setNodes(nodeMapper.selectByConfigId(configId));
        return pkg;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Long importConfig(FlowCustomConfigPackageDto pkg)
    {
        if (pkg == null || pkg.getConfig() == null)
        {
            throw new ServiceException("配置包内容为空");
        }
        String version = StringUtils.defaultIfBlank(pkg.getSchemaVersion(), DEFAULT_SCHEMA_VERSION);
        if (!DEFAULT_SCHEMA_VERSION.equals(version))
        {
            throw new ServiceException("不支持的配置包版本：" + version);
        }
        FlowCustomConfigSaveDto dto = new FlowCustomConfigSaveDto();
        copyConfig(pkg.getConfig(), dto);
        dto.setConfigId(null);
        List<FlowCustomNodeConfig> nodes = new ArrayList<>();
        if (pkg.getNodes() != null)
        {
            for (FlowCustomNodeConfig node : pkg.getNodes())
            {
                if (node == null)
                {
                    continue;
                }
                FlowCustomNodeConfig copy = new FlowCustomNodeConfig();
                copy.setNodeKey(node.getNodeKey());
                copy.setNodeName(node.getNodeName());
                copy.setAlias(node.getAlias());
                copy.setTableName(node.getTableName());
                copy.setNodeCategory(node.getNodeCategory());
                copy.setCustomCode(node.getCustomCode());
                copy.setCustomPage(node.getCustomPage());
                copy.setCustomPrint(node.getCustomPrint());
                copy.setPageTitle(node.getPageTitle());
                copy.setDescription(node.getDescription());
                copy.setParamsJson(node.getParamsJson());
                copy.setFieldSchemaJson(node.getFieldSchemaJson());
                copy.setChildrenJson(node.getChildrenJson());
                copy.setApprovalRulesJson(node.getApprovalRulesJson());
                copy.setBasicJson(node.getBasicJson());
                copy.setSortNum(node.getSortNum());
                nodes.add(copy);
            }
        }
        dto.setNodes(nodes);
        return saveConfig(dto);
    }

    @Override
    public FlowCustomRuntimeDto getRuntime(String procDefKey, String nodeKey)
    {
        if (StringUtils.isBlank(procDefKey))
        {
            throw new ServiceException("流程定义KEY不能为空");
        }
        FlowCustomConfig published = configMapper.selectPublishedByProcDefKey(procDefKey);
        if (published == null || published.getPublishedVersion() == null)
        {
            throw new ServiceException("流程尚未发布自定义配置");
        }
        FlowCustomRelease release = releaseMapper.selectByConfigIdAndVersion(published.getConfigId(), published.getPublishedVersion());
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
        List<FlowCustomNodeConfig> nodes = pkg.getNodes() == null ? Collections.emptyList() : pkg.getNodes();
        FlowCustomNodeConfig target = null;
        if (StringUtils.isBlank(nodeKey))
        {
            target = nodes.isEmpty() ? null : nodes.get(0);
        }
        else
        {
            for (FlowCustomNodeConfig node : nodes)
            {
                if (nodeKey.equals(node.getNodeKey()))
                {
                    target = node;
                    break;
                }
            }
        }
        if (target == null)
        {
            throw new ServiceException("节点自定义配置不存在：" + nodeKey);
        }
        FlowCustomRuntimeDto runtime = new FlowCustomRuntimeDto();
        runtime.setConfig(pkg.getConfig());
        runtime.setNode(target);
        runtime.setRelease(release);
        return runtime;
    }

    @Override
    public List<FlowCustomRelease> listReleases(Long configId)
    {
        return releaseMapper.selectByConfigId(configId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int rollback(Long releaseId)
    {
        FlowCustomRelease release = releaseMapper.selectById(releaseId);
        if (release == null)
        {
            throw new ServiceException("发布版本不存在或已删除");
        }
        String username = SecurityUtils.getUsername();
        for (FlowCustomRelease item : releaseMapper.selectByConfigId(release.getConfigId()))
        {
            if (!item.getReleaseId().equals(releaseId) && STATUS_PUBLISHED.equals(item.getStatus()))
            {
                releaseMapper.updateStatus(item.getReleaseId(), STATUS_ROLLBACK, username);
            }
        }
        releaseMapper.updateStatus(releaseId, STATUS_PUBLISHED, username);
        return configMapper.updatePublishedVersion(release.getConfigId(), release.getVersion(), STATUS_PUBLISHED, username);
    }

    private void normalizeConfig(FlowCustomConfig config, FlowCategory category)
    {
        config.setModelCategory(StringUtils.defaultIfBlank(config.getModelCategory(),
                StringUtils.defaultIfBlank(category.getClassType(), "A1")));
        config.setChineseName(StringUtils.defaultIfBlank(config.getChineseName(), category.getCategoryName()));
        config.setTemplateNode(StringUtils.defaultIfBlank(config.getTemplateNode(), "Start"));
        config.setCustomPage(StringUtils.defaultIfBlank(config.getCustomPage(), "0"));
        config.setCustomCode(StringUtils.defaultIfBlank(config.getCustomCode(), "0"));
        config.setCustomPrint(StringUtils.defaultIfBlank(config.getCustomPrint(), "0"));
        config.setDraftStrategy(StringUtils.defaultIfBlank(config.getDraftStrategy(), "self"));
        config.setRepeatSkip(StringUtils.defaultIfBlank(config.getRepeatSkip(), "1"));
        config.setSchemaVersion(StringUtils.defaultIfBlank(config.getSchemaVersion(), DEFAULT_SCHEMA_VERSION));
        config.setPackagePath(StringUtils.defaultIfBlank(config.getPackagePath(),
                "com.ruoyi.flowable.generated." + sanitize(config.getModelCategory()) + "." + sanitize(config.getProcDefKey())));
    }

    private void normalizeNode(FlowCustomNodeConfig node, FlowCustomConfig config, String username, Date now)
    {
        node.setConfigId(config.getConfigId());
        node.setProcDefKey(config.getProcDefKey());
        node.setAlias(StringUtils.defaultIfBlank(node.getAlias(), node.getNodeKey()));
        node.setTableName(StringUtils.defaultIfBlank(node.getTableName(), normalizeTableName(node.getAlias())));
        node.setPageTitle(StringUtils.defaultIfBlank(node.getPageTitle(), node.getNodeName()));
        node.setCustomCode(StringUtils.defaultIfBlank(node.getCustomCode(), config.getCustomCode()));
        node.setCustomPage(StringUtils.defaultIfBlank(node.getCustomPage(), config.getCustomPage()));
        node.setCustomPrint(StringUtils.defaultIfBlank(node.getCustomPrint(), config.getCustomPrint()));
        node.setSortNum(node.getSortNum() == null ? 1 : node.getSortNum());
        node.setStatus(StringUtils.defaultIfBlank(config.getStatus(), STATUS_DRAFT));
        node.setVersion(config.getVersion() == null ? 1 : config.getVersion());
        node.setDelFlag("0");
        node.setCreateBy(username);
        node.setCreateTime(now);
    }

    /**
     * 根据节点别名生成合法表名称：小写字母、数字、下划线，且以字母开头。
     * 表名不再由用户填写，这里作为内部默认值参与代码生成。
     */
    private String normalizeTableName(String alias)
    {
        String name = StringUtils.defaultString(alias).trim()
                .toLowerCase(java.util.Locale.ROOT)
                .replaceAll("[^a-z0-9_]", "_")
                .replaceAll("_+", "_")
                .replaceAll("^_+|_+$", "");
        if (StringUtils.isBlank(name))
        {
            return "t_node";
        }
        if (!name.substring(0, 1).matches("[a-z]"))
        {
            name = "t_" + name;
        }
        return name;
    }

    private void validateConfig(FlowCustomConfig config, List<FlowCustomNodeConfig> nodes)
    {
        if (config.getCategoryId() == null)
        {
            throw new ServiceException("流程分类ID不能为空");
        }
        if (StringUtils.isBlank(config.getProcDefKey()))
        {
            throw new ServiceException("流程定义KEY不能为空");
        }
        if (StringUtils.isBlank(config.getModelCategory()) || !MODEL_PATTERN.matcher(config.getModelCategory()).matches())
        {
            throw new ServiceException("模型分类只能包含字母、数字和下划线");
        }
        if (StringUtils.isBlank(config.getChineseName()))
        {
            throw new ServiceException("流程中文名称不能为空");
        }
        checkYesNo("自定义页面", config.getCustomPage());
        checkYesNo("自定义代码", config.getCustomCode());
        checkYesNo("自定义打印", config.getCustomPrint());
        requireValidJson("流程级扩展配置", config.getContentJson(), false, false);

        if (nodes == null || nodes.isEmpty())
        {
            if (YES.equals(config.getCustomPage()) || YES.equals(config.getCustomCode()))
            {
                throw new ServiceException("启用自定义页面或后台代码时，至少需要一个节点配置");
            }
            return;
        }
        Set<String> aliases = new HashSet<>();
        for (FlowCustomNodeConfig node : nodes)
        {
            if (node == null)
            {
                continue;
            }
            validateNode(node, aliases);
        }
    }

    private void validateNode(FlowCustomNodeConfig node, Set<String> aliases)
    {
        if (StringUtils.isBlank(node.getNodeKey()))
        {
            throw new ServiceException("节点KEY不能为空");
        }
        if (StringUtils.isBlank(node.getAlias()) || !ALIAS_PATTERN.matcher(node.getAlias()).matches())
        {
            throw new ServiceException("节点别名「" + node.getAlias() + "」不合法，需以字母开头且只包含字母数字下划线");
        }
        if (!aliases.add(node.getAlias()))
        {
            throw new ServiceException("节点别名重复：" + node.getAlias());
        }
        checkYesNo("节点自定义页面", node.getCustomPage());
        checkYesNo("节点自定义代码", node.getCustomCode());
        checkYesNo("节点自定义打印", node.getCustomPrint());
        // 表名称、页面标题已不在界面维护，由 normalizeNode 依据节点别名/节点名称自动生成，
        // 因此不再校验必填；仅当历史数据带了非法表名时做一次格式防御。
        if (StringUtils.isNotBlank(node.getTableName()) && !TABLE_PATTERN.matcher(node.getTableName()).matches())
        {
            throw new ServiceException("表名称「" + node.getTableName() + "」不合法，需使用小写字母数字下划线");
        }
        requireValidJson("节点参数", node.getParamsJson(), false, false);
        requireValidJson("字段schema", node.getFieldSchemaJson(), YES.equals(node.getCustomPage()), true);
        requireValidJson("子节点配置", node.getChildrenJson(), false, true);
        requireValidJson("审批规则配置", node.getApprovalRulesJson(), false, true);
        requireValidJson("基础配置", node.getBasicJson(), false, false);
        validateDeadline(node.getBasicJson());
    }

    private void requireValidJson(String label, String json, boolean required, boolean arrayOnly)
    {
        if (StringUtils.isBlank(json))
        {
            if (required)
            {
                throw new ServiceException(label + "不能为空");
            }
            return;
        }
        try
        {
            JsonNode tree = objectMapper.readTree(json);
            if (arrayOnly && !tree.isArray())
            {
                throw new ServiceException(label + "必须是 JSON 数组");
            }
        }
        catch (ServiceException e)
        {
            throw e;
        }
        catch (Exception e)
        {
            throw new ServiceException(label + "不是合法 JSON：" + e.getMessage());
        }
    }

    private void validateDeadline(String basicJson)
    {
        if (StringUtils.isBlank(basicJson))
        {
            return;
        }
        try
        {
            JsonNode tree = objectMapper.readTree(basicJson);
            JsonNode deadline = tree.get("deadline");
            if (deadline != null && !deadline.isNull() && StringUtils.isNotBlank(deadline.asText())
                    && !DEADLINE_PATTERN.matcher(deadline.asText()).matches())
            {
                throw new ServiceException("审批期限格式不合法：" + deadline.asText());
            }
        }
        catch (ServiceException e)
        {
            throw e;
        }
        catch (Exception e)
        {
            // JSON 合法性已在 requireValidJson 校验，这里不重复抛出
        }
    }

    private void checkYesNo(String label, String value)
    {
        if (StringUtils.isNotBlank(value) && !"0".equals(value) && !YES.equals(value))
        {
            throw new ServiceException(label + "只能是 0 或 1");
        }
    }

    private String sanitize(String value)
    {
        String result = StringUtils.defaultIfBlank(value, "flow").replaceAll("[^A-Za-z0-9_]", "_");
        if (Character.isDigit(result.charAt(0)))
        {
            result = "flow_" + result;
        }
        return result;
    }

    private String md5(String text)
    {
        try
        {
            byte[] bytes = MessageDigest.getInstance("MD5").digest(text.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(bytes.length * 2);
            for (byte b : bytes)
            {
                sb.append(String.format("%02x", b & 0xff));
            }
            return sb.toString();
        }
        catch (NoSuchAlgorithmException e)
        {
            throw new ServiceException("计算配置包校验值失败：" + e.getMessage());
        }
    }

    private void copyConfig(FlowCustomConfig source, FlowCustomConfig target)
    {
        target.setCategoryId(source.getCategoryId());
        target.setProcDefKey(source.getProcDefKey());
        target.setModelCategory(source.getModelCategory());
        target.setPackagePath(source.getPackagePath());
        target.setChineseName(source.getChineseName());
        target.setTemplateNode(source.getTemplateNode());
        target.setCustomPage(source.getCustomPage());
        target.setCustomCode(source.getCustomCode());
        target.setCustomPrint(source.getCustomPrint());
        target.setDraftStrategy(source.getDraftStrategy());
        target.setRepeatSkip(source.getRepeatSkip());
        target.setFlowChartFile(source.getFlowChartFile());
        target.setContentJson(source.getContentJson());
        target.setSchemaVersion(source.getSchemaVersion());
    }
}
