package com.ruoyi.flowable.service.impl;

import com.ruoyi.common.core.domain.entity.SysDept;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.flowable.domain.vo.FlowStartIdentity;
import com.ruoyi.system.service.ISysDeptService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.springframework.stereotype.Component;

import jakarta.annotation.Resource;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 流程发起时的「后端自定义判断条件参数」统一注入点。
 *
 * <p>这里集中维护由后端根据登录人自动计算、并强制写入流程实例的条件变量，
 * 与审批页头部「申请公司」口径保持一致（部门树顶级节点）：
 * 网关条件可直接引用 {@code ${company == '100'}}、{@code ${companyId == 100}}、
 * {@code ${companyName == '桃源居实业(深圳)集团有限公司'}}；
 * 需要按二级子公司判断时使用 {@code ${subCompany == '101'}}。</p>
 *
 * <p>后端注入的变量会覆盖前端同名字段，避免客户端伪造判断条件。
 * 如需新增其他判断条件（如成本中心、是否总部、业务条线），只需在
 * {@link #buildCustomVariables(SysUser)} 中继续 put 即可，前端无需改动。</p>
 */
@Component
@Slf4j
public class FlowStartVariableProvider {

    @Resource
    private ISysDeptService sysDeptService;

    /** 流程发起身份变量键：完整身份文案（公司-部门-职位） */
    public static final String VAR_START_IDENTITY = "startIdentity";
    public static final String VAR_START_POSITION_ID = "startIdentityPositionId";
    public static final String VAR_START_POSITION_NAME = "startIdentityPositionName";
    public static final String VAR_START_COMPANY_NAME = "startIdentityCompanyName";
    public static final String VAR_START_DEPT_NAME = "startIdentityDeptName";

    /**
     * 构建当前登录人的后端自定义流程变量
     *
     * @param sysUser 当前登录用户
     * @return 自定义流程变量（key 为流程变量名）
     */
    public Map<String, Object> buildCustomVariables(SysUser sysUser) {
        return buildCustomVariables(sysUser, null);
    }

    /**
     * 构建流程发起变量：按用户选定的发起身份计算公司/部门，供网关条件与审批路由使用。
     * 未选定身份（如历史数据或单身份用户未传身份）时，保持原有按登录人部门解析的口径。
     *
     * @param sysUser  当前登录用户
     * @param identity 用户确认的发起身份，可为空
     * @return 自定义流程变量（key 为流程变量名）
     */
    public Map<String, Object> buildCustomVariables(SysUser sysUser, FlowStartIdentity identity) {
        Map<String, Object> variables = new LinkedHashMap<>();
        if (sysUser == null) {
            return variables;
        }
        if (identity == null) {
            return buildCustomVariablesByUserDept(sysUser, variables);
        }
        // 按职位身份对应的公司/部门解析 sys_dept 节点，保持与既有网关条件 ${company == '100'} 同口径
        Map<String, SysDept> deptByName = new LinkedHashMap<>();
        for (SysDept item : sysDeptService.selectDeptList(new SysDept())) {
            if (StringUtils.isNotBlank(item.getDeptName())) {
                deptByName.putIfAbsent(item.getDeptName(), item);
            }
        }
        SysDept companyDept = deptByName.get(identity.getCompanyName());
        SysDept matchDept = deptByName.get(identity.getDeptName());
        if (companyDept != null) {
            variables.put("company", String.valueOf(companyDept.getDeptId()));
            variables.put("companyId", companyDept.getDeptId());
            variables.put("companyName", companyDept.getDeptName());
            SysDept subCompany = companyDept;
            if (matchDept != null && StringUtils.isNotBlank(matchDept.getAncestors())) {
                for (String part : matchDept.getAncestors().split(",")) {
                    String trimmed = part.trim();
                    if (StringUtils.isBlank(trimmed)) {
                        continue;
                    }
                    try {
                        long id = Long.parseLong(trimmed);
                        SysDept anc = sysDeptService.selectDeptById(id);
                        if (anc != null && !companyDept.getDeptId().equals(anc.getDeptId())) {
                            subCompany = anc;
                            break;
                        }
                    } catch (NumberFormatException ignored) {
                        // 忽略非法祖先节点
                    }
                }
            }
            variables.put("subCompany", String.valueOf(subCompany.getDeptId()));
            variables.put("subCompanyName", subCompany.getDeptName());
        } else {
            variables.put("company", String.valueOf(identity.getCompanyId()));
            variables.put("companyId", identity.getCompanyId());
            variables.put("companyName", identity.getCompanyName());
            variables.put("subCompany", String.valueOf(identity.getCompanyId()));
            variables.put("subCompanyName", identity.getCompanyName());
        }
        variables.put("deptId", matchDept != null ? matchDept.getDeptId() : identity.getDeptId());
        variables.put("deptName", identity.getDeptName());
        // 发起身份信息随流程实例落库，供发起记录与详情头部回显
        variables.put(VAR_START_IDENTITY, identity.getIdentityLabel());
        variables.put(VAR_START_POSITION_ID, identity.getPositionId());
        variables.put(VAR_START_POSITION_NAME, identity.getPositionName());
        variables.put(VAR_START_COMPANY_NAME, identity.getCompanyName());
        variables.put(VAR_START_DEPT_NAME, identity.getDeptName());
        return variables;
    }

    private Map<String, Object> buildCustomVariablesByUserDept(SysUser sysUser, Map<String, Object> variables) {

        // ====== 自定义判断条件：发起人所属公司（按部门层级自动解析） ======
        List<SysDept> deptChain = resolveDeptChain(sysUser);
        if (!deptChain.isEmpty()) {
            // 顶级节点作为「发起公司」，与审批页头部「申请公司」展示口径一致
            SysDept company = deptChain.get(0);
            variables.put("company", String.valueOf(company.getDeptId()));   // ${company == '100'}
            variables.put("companyId", company.getDeptId());                 // ${companyId == 100}
            variables.put("companyName", company.getDeptName());
            // 集团下的二级子公司（若存在），便于按子公司判断
            SysDept subCompany = deptChain.size() > 1 ? deptChain.get(1) : company;
            variables.put("subCompany", String.valueOf(subCompany.getDeptId())); // ${subCompany == '101'}
            variables.put("subCompanyName", subCompany.getDeptName());
        }

        // 发起人部门，便于后续按部门判断（如 ${deptId == 103}）
        if (sysUser.getDeptId() != null) {
            variables.put("deptId", sysUser.getDeptId());
            SysDept dept = sysDeptService.selectDeptById(sysUser.getDeptId());
            if (dept != null) {
                variables.put("deptName", dept.getDeptName());
            }
        }

        // ====== 后续新增自定义判断条件在此处继续 put ======
        // variables.put("xxx", ...);

        return variables;
    }

    /**
     * 从登录人所属部门向上解析完整部门链（顶级公司 → 二级子公司 → … → 当前部门）。
     *
     * <p>例如 ancestors=0,100,101、dept_id=103 时，链为 [100 集团, 101 重庆公司, 103 研发部门]。</p>
     */
    private List<SysDept> resolveDeptChain(SysUser sysUser) {
        List<SysDept> result = new ArrayList<>();
        if (sysUser == null || sysUser.getDeptId() == null) {
            return result;
        }
        SysDept dept = sysDeptService.selectDeptById(sysUser.getDeptId());
        if (dept == null) {
            return result;
        }
        List<Long> ids = new ArrayList<>();
        String ancestors = StringUtils.defaultString(dept.getAncestors());
        for (String part : ancestors.split(",")) {
            if (StringUtils.isBlank(part)) {
                continue;
            }
            try {
                long id = Long.parseLong(part.trim());
                if (id > 0) {
                    ids.add(id);
                }
            } catch (NumberFormatException ignored) {
                // 忽略非法祖先节点
            }
        }
        if (!ids.contains(dept.getDeptId())) {
            ids.add(dept.getDeptId());
        }
        for (Long id : ids) {
            try {
                SysDept item = sysDeptService.selectDeptById(id);
                if (item != null) {
                    result.add(item);
                }
            } catch (Exception e) {
                log.warn("解析发起人部门链节点失败，deptId={}：{}", id, e.getMessage());
            }
        }
        return result;
    }
}
