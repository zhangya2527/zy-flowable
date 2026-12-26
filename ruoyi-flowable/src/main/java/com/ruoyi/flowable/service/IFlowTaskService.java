package com.ruoyi.flowable.service;

import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.domain.dto.FlowTaskDto;
import com.ruoyi.flowable.domain.vo.FlowQueryVo;
import com.ruoyi.flowable.domain.vo.FlowTaskVo;
import org.flowable.engine.history.HistoricProcessInstance;
import org.flowable.task.api.Task;

import java.io.InputStream;
import java.util.List;

/**
 * @author Tony
 * @date 2021-04-03 14:42
 */
public interface IFlowTaskService {

    /**
     * 审批任务
     *
     * @param task 请求实体参数
     */
    AjaxResult complete(FlowTaskVo task);

    /**
     * 驳回任务
     *
     * @param flowTaskVo
     */
    void taskReject(FlowTaskVo flowTaskVo);


    /**
     * 退回任务
     *
     * @param flowTaskVo 请求实体参数
     */
    void taskReturn(FlowTaskVo flowTaskVo);

    /**
     * 获取所有可回退的节点
     *
     * @param flowTaskVo
     * @return
     */
    AjaxResult findReturnTaskList(FlowTaskVo flowTaskVo);

    /**
     * 删除任务
     *
     * @param flowTaskVo 请求实体参数
     */
    void deleteTask(FlowTaskVo flowTaskVo);

    /**
     * 认领/签收任务
     *
     * @param flowTaskVo 请求实体参数
     */
    void claim(FlowTaskVo flowTaskVo);

    /**
     * 取消认领/签收任务
     *
     * @param flowTaskVo 请求实体参数
     */
    void unClaim(FlowTaskVo flowTaskVo);

    /**
     * 委派任务
     *
     * @param flowTaskVo 请求实体参数
     */
    void delegateTask(FlowTaskVo flowTaskVo);

    /**
     * 任务归还
     *
     * @param flowTaskVo 请求实体参数
     */
    void resolveTask(FlowTaskVo flowTaskVo);


    /**
     * 转办任务
     *
     * @param flowTaskVo 请求实体参数
     */
    void assignTask(FlowTaskVo flowTaskVo);


    /**
     * 多实例加签
     * @param flowTaskVo
     */
    void addMultiInstanceExecution(FlowTaskVo flowTaskVo);

    /**
     * 多实例减签
     * @param flowTaskVo
     */
    void deleteMultiInstanceExecution(FlowTaskVo flowTaskVo);

    /**
     * 我发起的流程
     * @param queryVo  请求参数
     * @return
     */
    AjaxResult myProcess(FlowQueryVo queryVo);

    /**
     * 流程跟踪（合并列表）：我发起的流程 + 我参与审批的流程（含转办、加签）
     * @param queryVo 请求参数
     * @return
     */
    AjaxResult traceList(FlowQueryVo queryVo);

    /**
     * 取消申请
     * 目前实现方式: 直接将当前流程变更为已完成
     * @param flowTaskVo
     * @return
     */
    AjaxResult stopProcess(FlowTaskVo flowTaskVo);

    /**
     * 中止流程：仅在流程被驳回到起始节点时允许，立即终止运行实例并停止后续步骤；重复调用幂等
     */
    AjaxResult abortProcess(FlowTaskVo flowTaskVo);

    /**
     * 撤回流程
     * @param flowTaskVo
     * @return
     */
    AjaxResult revokeProcess(FlowTaskVo flowTaskVo);


    /**
     * 代办任务列表
     *
     * @param queryVo  请求参数
     * @return
     */
    AjaxResult todoList(FlowQueryVo queryVo);


    /**
     * 已办任务列表
     *
     * @param queryVo  请求参数
     * @return
     */
    AjaxResult finishedList(FlowQueryVo queryVo);

    /**
     * 流程历史流转记录
     *
     * @param procInsId 流程实例Id
     * @return
     */
    AjaxResult flowRecord(String procInsId,String deployId);

    /**
     * 流程实例头部信息（发起公司/发起人/发起日期等），供发起页与详情页顶部通用头部展示
     *
     * @param procInsId 流程实例Id，详情页必传
     * @param deployId  部署Id，发起页（尚未产生流程实例）传
     * @return 流程实例头部信息
     */
    AjaxResult procInsInfo(String procInsId, String deployId);

    /**
     * 根据任务ID查询挂载的表单信息
     *
     * @param taskId 任务Id
     * @return
     */
    AjaxResult getTaskForm(String taskId);

    /**
     * 获取流程过程图
     * @param processId
     * @return
     */
    InputStream diagram(String processId);

    /**
     * 获取流程执行节点
     * @param procInsId
     * @return
     */
    AjaxResult getFlowViewer(String procInsId,String executionId);

    /**
     * 获取流程变量
     * @param taskId
     * @return
     */
    AjaxResult processVariables(String taskId);

    /**
     * 获取下一节点
     * @param flowTaskVo 任务
     * @return
     */
    AjaxResult getNextFlowNode(FlowTaskVo flowTaskVo);

    AjaxResult getNextFlowNodeByStart(FlowTaskVo flowTaskVo);

    /**
     * 流程初始化表单
     * @param deployId
     * @return
     */
    AjaxResult flowFormData(String deployId);

    /**
     * 流程节点信息
     * @param procInsId
     * @return
     */
    AjaxResult flowXmlAndNode(String procInsId,String deployId);

    /**
     * 流程节点表单
     * @param taskId 流程任务编号
     * @return
     */
    AjaxResult flowTaskForm(String taskId) throws Exception;


    /**
     * 流程节点信息
     * @param procInsId
     * @param elementId
     * @return
     */
    AjaxResult flowTaskInfo(String procInsId, String elementId);

    /**
     * 保存沟通记录
     *
     * @param flowTaskVo 任务与沟通内容
     * @return
     */
    AjaxResult saveCommunication(FlowTaskVo flowTaskVo);

    /**
     * 查询流程的沟通记录
     *
     * @param procInsId 流程实例ID
     * @return
     */
    AjaxResult communicationList(String procInsId);

    /**
     * 加签：邀请若干用户作为当前任务候选人，可打开任务填写意见
     *
     * @param flowTaskVo taskId、instanceId、candidateUsers（被邀请人）、comment（邀请说明/意见）
     * @return
     */
    AjaxResult addSign(FlowTaskVo flowTaskVo);

    /**
     * 查询流程的加签记录
     *
     * @param procInsId 流程实例ID
     * @return
     */
    AjaxResult addSignList(String procInsId);

    /**
     * 查询任务当前状态（是否存在、是否挂起、办理人）
     *
     * @param taskId 任务ID
     * @return
     */
    AjaxResult taskStatus(String taskId);

    /**
     * 装配流程实例列表项（供运维管理等全量实例列表复用 myProcess 的展示逻辑）
     *
     * @param hisIns 历史流程实例
     * @return 流程任务展示对象
     */
    FlowTaskDto buildProcessItem(HistoricProcessInstance hisIns);
}
