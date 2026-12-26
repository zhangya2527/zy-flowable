package com.ruoyi.flowable.service;

import com.ruoyi.flowable.domain.dto.FlowDiagramNodeDto;
import com.ruoyi.flowable.domain.dto.FlowNodeDto;
import com.ruoyi.flowable.domain.dto.FlowRoleOptionDto;
import com.ruoyi.flowable.domain.dto.FlowUserOptionDto;
import com.ruoyi.flowable.domain.vo.FlowNodeAssigneeVo;

import java.util.List;
import java.util.Map;

/**
 * 流程节点与节点审批人
 *
 * @author ruoyi
 */
public interface IFlowNodeService {

    /**
     * 同步获取流程节点信息（读取当前部署的 BPMN 模型，合并已保存的审批人配置与运行状态）
     *
     * @param procDefId 流程定义ID
     * @param deployId  流程部署ID（procDefId 为空时使用）
     * @param procInsId 流程实例ID（传入后返回节点运行状态）
     */
    List<FlowNodeDto> listNodes(String procDefId, String deployId, String procInsId);

    /**
     * 获取流程图全部节点（开始 / 审批 / 条件 / 自动 / 结束），按流程图走向排序
     *
     * @param procDefId 流程定义ID
     * @param deployId  流程部署ID（procDefId 为空时使用）
     */
    List<FlowDiagramNodeDto> listDiagramNodes(String procDefId, String deployId);

    /**
     * 保存（新增或更新）节点审批人
     */
    FlowNodeDto saveAssignee(FlowNodeAssigneeVo vo);

    /**
     * 清除节点审批人配置，恢复流程图默认办理人
     */
    void resetAssignee(String procDefId, String deployId, String nodeKey);

    /**
     * 流程流转后，把节点审批人配置应用到新产生的任务上
     */
    void applyToActiveTasks(String processInstanceId);

    /**
     * 判断节点是否设置了自定义审批人
     *
     * @param procDefKey 流程定义KEY
     * @param nodeKey    节点标识
     */
    boolean hasAssigneeConfig(String procDefKey, String nodeKey);

    /**
     * 判断节点是否配置为「发起人办理」（initiator 类型）。
     * 此类节点（如「填写申请」）在流程发起时应自动跳过（表单已在发起时填写），
     * 仅在被驳回退回时才需要停在发起人处重新办理。
     *
     * @param procDefKey 流程定义KEY
     * @param nodeKey    节点KEY
     * @return true 表示发起人办理节点
     */
    boolean isInitiatorNode(String procDefKey, String nodeKey);

    /**
     * 判断节点是否在流程节点配置中被设置为「知会节点」。
     * 判定来源为流程界面配置（flow_custom_node_config.node_category），优先已发布版本。
     *
     * @param procDefKey 流程定义KEY
     * @param nodeKey    节点KEY
     * @return true 表示知会节点
     */
    boolean isNotifyNode(String procDefKey, String nodeKey);

    /**
     * 审批人候选用户
     */
    List<FlowUserOptionDto> listUserOptions(String keyword);

    /**
     * 审批人候选角色
     */
    List<FlowRoleOptionDto> listRoleOptions();

    /**
     * 获取流程各节点的预设审批人姓名（仅配置表 + BPMN 定义，不含运行期加签/转办变更）
     *
     * @param procDefId 流程定义ID
     * @param procInsId 流程实例ID（用于解析发起人姓名，可为空）
     * @return nodeKey -> 预设审批人姓名，多个人以顿号分隔
     */
    Map<String, String> getPresetAssigneeTexts(String procDefId, String procInsId);
}
