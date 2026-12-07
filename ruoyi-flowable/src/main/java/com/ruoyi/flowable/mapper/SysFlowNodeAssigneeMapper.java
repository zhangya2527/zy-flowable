package com.ruoyi.flowable.mapper;

import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.flowable.domain.SysFlowNodeAssignee;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 流程节点审批人配置 Mapper
 *
 * @author ruoyi
 */
public interface SysFlowNodeAssigneeMapper {

    /**
     * 查询某个流程定义下的全部节点审批人配置
     */
    List<SysFlowNodeAssignee> selectByProcDefKey(@Param("procDefKey") String procDefKey);

    /**
     * 查询单个节点的审批人配置
     */
    SysFlowNodeAssignee selectByNode(@Param("procDefKey") String procDefKey, @Param("nodeKey") String nodeKey);

    /**
     * 新增或更新节点审批人配置
     */
    int upsert(SysFlowNodeAssignee record);

    /**
     * 删除节点审批人配置（恢复流程默认）
     */
    int deleteByNode(@Param("procDefKey") String procDefKey, @Param("nodeKey") String nodeKey);

    /**
     * 查询若干角色下的启用成员（用于判断候选角色是否只有一名成员）
     */
    List<SysUser> selectUsersByRoleKeys(@Param("roleKeys") List<String> roleKeys);
}
