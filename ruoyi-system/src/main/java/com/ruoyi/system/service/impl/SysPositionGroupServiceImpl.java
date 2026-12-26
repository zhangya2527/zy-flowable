package com.ruoyi.system.service.impl;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.constant.UserConstants;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.system.domain.SysPositionGroup;
import com.ruoyi.system.domain.SysPositionGroupTree;
import com.ruoyi.system.mapper.SysPositionGroupMapper;
import com.ruoyi.system.service.ISysPositionGroupService;

/**
 * 岗位组管理 服务层实现
 *
 * @author ruoyi
 */
@Service
public class SysPositionGroupServiceImpl implements ISysPositionGroupService
{
    @Autowired
    private SysPositionGroupMapper groupMapper;

    @Override
    public List<SysPositionGroup> selectGroupList(SysPositionGroup group)
    {
        return groupMapper.selectGroupList(group);
    }

    @Override
    public List<SysPositionGroup> selectGroupAll()
    {
        return groupMapper.selectGroupAll();
    }

    @Override
    public SysPositionGroup selectGroupById(Long groupId)
    {
        return groupMapper.selectGroupById(groupId);
    }

    @Override
    public boolean checkGroupNameUnique(SysPositionGroup group)
    {
        Long groupId = StringUtils.isNull(group.getGroupId()) ? -1L : group.getGroupId();
        SysPositionGroup info = groupMapper.checkGroupNameUnique(group.getGroupName());
        if (StringUtils.isNotNull(info) && info.getGroupId().longValue() != groupId.longValue())
        {
            return UserConstants.NOT_UNIQUE;
        }
        return UserConstants.UNIQUE;
    }

    @Override
    public int insertGroup(SysPositionGroup group)
    {
        if (StringUtils.isNull(group.getOrderNum()))
        {
            group.setOrderNum(0);
        }
        if (StringUtils.isNull(group.getLevel()))
        {
            group.setLevel(1);
        }
        return groupMapper.insertGroup(group);
    }

    @Override
    public int updateGroup(SysPositionGroup group)
    {
        return groupMapper.updateGroup(group);
    }

    @Override
    @Transactional
    public int deleteGroupByIds(Long[] groupIds)
    {
        if (StringUtils.isNull(groupIds) || groupIds.length == 0)
        {
            return 0;
        }
        for (Long groupId : groupIds)
        {
            groupMapper.deleteGroupItemsByGroupId(groupId);
        }
        return groupMapper.deleteGroupByIds(groupIds);
    }

    @Override
    public List<Long> selectGroupPositionIds(Long groupId)
    {
        return groupMapper.selectGroupPositionIds(groupId);
    }

    @Override
    @Transactional
    public int saveGroupPositions(Long groupId, Long[] positionIds)
    {
        if (StringUtils.isNull(groupId))
        {
            throw new RuntimeException("岗位组ID不能为空");
        }
        SysPositionGroup group = groupMapper.selectGroupById(groupId);
        if (StringUtils.isNull(group))
        {
            throw new RuntimeException("岗位组不存在或已被删除");
        }
        // 校验职位ID有效性，避免配置到已删除的职位
        Set<Long> validPositionIds = new HashSet<>();
        for (SysPosition position : groupMapper.selectOrgPositions())
        {
            validPositionIds.add(position.getPositionId());
        }
        Set<Long> cleanIds = new HashSet<>();
        if (StringUtils.isNotNull(positionIds))
        {
            for (Long positionId : positionIds)
            {
                if (StringUtils.isNotNull(positionId))
                {
                    if (!validPositionIds.contains(positionId))
                    {
                        throw new RuntimeException("职位ID不存在：" + positionId);
                    }
                    cleanIds.add(positionId);
                }
            }
        }
        groupMapper.deleteGroupItemsByGroupId(groupId);
        Long[] ids = cleanIds.toArray(new Long[0]);
        if (ids.length > 0)
        {
            groupMapper.insertGroupItems(groupId, ids);
        }
        return ids.length;
    }

    /**
     * 构建组织架构树：公司层级(C) -> 部门(D) -> 职位(P) -> 已绑定人员(U)
     *
     * 层级映射：
     *   1. 公司：org_company，按 parent_id 真实嵌套形成集团 -> 子公司 -> 下属单位层级，
     *      同级按 morder、id 排序；禁用公司不展示，其下属节点如无可用父公司则挂到根
     *   2. 部门：org_department，按 company_id 挂到对应公司节点
     *   3. 职位：sys_position，优先 dept_id 挂部门；无部门则按 company_id 挂公司
     *   4. 人员：sys_position_user JOIN sys_user，按 position_id 挂到职位
     *
     * level 为节点在树中的真实深度（从 1 开始），type 仍标识节点业务类型。
     *
     * 空状态兜底：
     *   - 无归属公司的部门/职位统一挂到「未分配组织(C)」虚拟节点
     *   - 无部门、无职位、职位未绑定人员时保留上级节点由前端提示，不生成空占位人员节点
     */
    @Override
    public List<SysPositionGroupTree> selectOrgTree()
    {
        List<Map<String, Object>> companies = groupMapper.selectOrgCompanies();
        List<Map<String, Object>> departments = groupMapper.selectOrgDepartments();
        List<SysPosition> positions = groupMapper.selectOrgPositions();
        List<SysPositionGroupTree> bindings = groupMapper.selectOrgPositionUsers();

        // 1) 公司节点：按 SQL 顺序创建，再按 parent_id 嵌套；同级顺序由 morder 决定
        Map<Long, SysPositionGroupTree> companyNodes = new LinkedHashMap<>();
        Map<Long, Long> companyParentMap = new LinkedHashMap<>();
        for (Map<String, Object> row : companies)
        {
            Long companyId = toLong(row.get("id"));
            if (companyId == null)
            {
                continue;
            }
            String compName = toStr(row.get("compName"));
            companyNodes.put(companyId, buildNode("c_" + companyId, compName + "(C)", "company", 1,
                    null, null, companyId, null, null, null, false));
            companyParentMap.put(companyId, toLong(row.get("parentId")));
        }
        List<SysPositionGroupTree> companyRoots = new ArrayList<>();
        for (Map.Entry<Long, SysPositionGroupTree> entry : companyNodes.entrySet())
        {
            Long companyId = entry.getKey();
            Long parentId = companyParentMap.get(companyId);
            SysPositionGroupTree parent = parentId == null ? null : companyNodes.get(parentId);
            if (parent != null && !parent.getId().equals(entry.getValue().getId()) && !isCompanyAncestor(parentId, companyId, companyParentMap))
            {
                parent.getChildren().add(entry.getValue());
            }
            else
            {
                companyRoots.add(entry.getValue());
            }
        }
        // 按公司实际嵌套深度刷新 level（1 为顶级公司，2 为子公司，以此类推）
        assignCompanyLevels(companyRoots, 1, new HashSet<String>());

        SysPositionGroupTree fallback = buildNode("unassigned", "未分配组织(C)", "company", 1,
                null, null, null, null, null, null, false);

        // 2) 部门节点：按 company_id 挂到对应公司节点
        Map<Long, SysPositionGroupTree> deptNodes = new LinkedHashMap<>();
        Map<Long, Long> deptCompanyMap = new LinkedHashMap<>();
        for (Map<String, Object> row : departments)
        {
            Long deptId = toLong(row.get("id"));
            if (deptId == null)
            {
                continue;
            }
            Long companyId = toLong(row.get("companyId"));
            deptCompanyMap.put(deptId, companyId);
            SysPositionGroupTree parent = companyNodes.get(companyId);
            if (parent == null)
            {
                parent = fallback;
            }
            SysPositionGroupTree node = buildNode("d_" + deptId, toStr(row.get("deptName")) + "(D)", "dept",
                    parent.getLevel() + 1, null, deptId, companyId, null, null, null, false);
            deptNodes.put(deptId, node);
            parent.getChildren().add(node);
        }

        // 3) 职位节点：优先挂部门，无部门挂公司，均无则兜底
        Map<Long, SysPositionGroupTree> positionNodes = new LinkedHashMap<>();
        for (SysPosition position : positions)
        {
            if (position == null)
            {
                continue;
            }
            Long positionId = position.getPositionId();
            if (positionId == null)
            {
                continue;
            }
            Long deptId = position.getDeptId();
            Long companyId = position.getCompanyId();
            if (companyId == null && deptId != null)
            {
                companyId = deptCompanyMap.get(deptId);
            }
            SysPositionGroupTree parent = deptNodes.get(deptId);
            if (parent == null)
            {
                parent = companyNodes.get(companyId);
            }
            if (parent == null)
            {
                parent = fallback;
            }
            SysPositionGroupTree node = buildNode("p_" + positionId, toStr(position.getPositionName()) + "(P)",
                    "position", parent.getLevel() + 1, positionId, deptId, companyId, null, null,
                    position.getEmployeeNamesSnapshot(), true);
            positionNodes.put(positionId, node);
            parent.getChildren().add(node);
        }

        // 4) 已绑定人员节点：仅来自 sys_position_user 真实绑定关系
        for (SysPositionGroupTree bind : bindings)
        {
            SysPositionGroupTree positionNode = positionNodes.get(bind.getPositionId());
            if (positionNode == null)
            {
                continue;
            }
            SysPositionGroupTree userNode = buildNode(
                    "u_" + bind.getPositionId() + "_" + bind.getUserId(),
                    toStr(bind.getLabel()) + "(U)", "user", positionNode.getLevel() + 1,
                    bind.getPositionId(), positionNode.getDeptId(), positionNode.getCompanyId(),
                    bind.getUserId(), bind.getUserName(), null, false);
            positionNode.getChildren().add(userNode);
        }

        // 5) 顶级公司作为根节点，兜底节点追加在末尾
        List<SysPositionGroupTree> roots = companyRoots;
        if (!fallback.getChildren().isEmpty())
        {
            roots.add(fallback);
        }
        return roots;
    }

    /**
     * 判断 candidateAncestor 是否为 companyId 的祖先，防止公司父子关系成环
     */
    private boolean isCompanyAncestor(Long candidateAncestor, Long companyId, Map<Long, Long> companyParentMap)
    {
        Long current = candidateAncestor;
        Set<Long> visited = new HashSet<>();
        while (current != null && visited.add(current))
        {
            if (current.equals(companyId))
            {
                return true;
            }
            current = companyParentMap.get(current);
        }
        return false;
    }

    /**
     * 按公司嵌套深度刷新 level，并防止异常闭环导致栈溢出
     */
    private void assignCompanyLevels(List<SysPositionGroupTree> nodes, int level, Set<String> visited)
    {
        for (SysPositionGroupTree node : nodes)
        {
            String id = node.getId();
            if (id == null || !visited.add(id))
            {
                continue;
            }
            node.setLevel(level);
            assignCompanyLevels(node.getChildren(), level + 1, visited);
        }
    }

    private SysPositionGroupTree buildNode(String id, String label, String type, Integer level,
            Long positionId, Long deptId, Long companyId, Long userId, String userName,
            String employeeNames, boolean selectable)
    {
        SysPositionGroupTree node = new SysPositionGroupTree();
        node.setId(id);
        node.setLabel(label);
        node.setType(type);
        node.setLevel(level);
        node.setPositionId(positionId);
        node.setDeptId(deptId);
        node.setCompanyId(companyId);
        node.setUserId(userId);
        node.setUserName(userName);
        node.setEmployeeNames(employeeNames);
        node.setSelectable(selectable);
        node.setDisabled(!selectable);
        return node;
    }

    private Long toLong(Object value)
    {
        if (value == null)
        {
            return null;
        }
        if (value instanceof Number)
        {
            return ((Number) value).longValue();
        }
        String text = value.toString().trim();
        if (text.isEmpty())
        {
            return null;
        }
        try
        {
            return Long.valueOf(text);
        }
        catch (NumberFormatException e)
        {
            return null;
        }
    }

    private String toStr(Object value)
    {
        return value == null ? "" : value.toString();
    }
}
