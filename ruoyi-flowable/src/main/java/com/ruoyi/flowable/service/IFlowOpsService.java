package com.ruoyi.flowable.service;

import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.domain.dto.FlowDiagramNodeDto;
import com.ruoyi.flowable.domain.dto.OpsChangeAssigneeDto;
import com.ruoyi.flowable.domain.vo.FlowQueryVo;

import java.util.List;

/**
 * 流程运维管理：全部实例列表、节点状态、运维换人
 *
 * @author ruoyi
 */
public interface IFlowOpsService {

    /**
     * 分页查询全部已发起流程实例（不受当前用户限制）
     *
     * @param queryVo 流程名/主题关键字、running/completed 状态、分页参数
     * @return 分页数据
     */
    AjaxResult instanceList(FlowQueryVo queryVo);

    /**
     * 流程实例全部节点及运行状态，供运维选择要换人的节点
     *
     * @param procInsId 流程实例ID
     * @return 按流程图顺序排列的节点
     */
    List<FlowDiagramNodeDto> nodeList(String procInsId);

    /**
     * 运维换人：当前节点立即生效，未来节点在到达时生效
     *
     * @param dto 换人参数
     * @return 处理结果提示
     */
    String changeAssignee(OpsChangeAssigneeDto dto);
}
