package com.ruoyi.flowable.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.domain.vo.FlowStartIdentity;
import com.ruoyi.system.domain.FlowProcDefDto;

import java.io.IOException;
import java.io.InputStream;
import java.util.List;
import java.util.Map;

/**
 * @author Tony
 * @date 2021-04-03 14:41
 */
public interface IFlowDefinitionService {

    boolean exist(String processDefinitionKey);


    /**
     * 流程定义列表
     *
     * @param pageNum  当前页码
     * @param pageSize 每页条数
     * @return 流程定义分页列表数据
     */
    Page<FlowProcDefDto> list(String name,Integer pageNum, Integer pageSize);

    /**
     * 导入流程文件
     * 当每个key的流程第一次部署时，指定版本为1。对其后所有使用相同key的流程定义，
     * 部署时版本会在该key当前已部署的最高版本号基础上加1。key参数用于区分流程定义
     * @param name
     * @param category
     * @param in
     */
    void importFile(String name, String category, InputStream in);

    /**
     * 读取xml
     * @param deployId
     * @return
     */
    AjaxResult readXml(String deployId) throws IOException;

    /**
     * 获取流程图
     *
     * @param definitionKey 流程定义标识：流程标识（KEY，取最新版本）或流程定义ID（key:version:deploymentId）
     * @param version       流程版本号，仅在传流程标识时生效，为空取最新版本
     * @return 流程图信息，含流程图 XML
     */
    AjaxResult getDiagram(String definitionKey, Integer version);

    /**
     * 根据流程定义ID启动流程实例
     *
     * @param procDefId
     * @param variables
     * @return
     */

    AjaxResult startProcessInstanceById(String procDefId, Map<String, Object> variables);

    /**
     * 获取当前登录用户由后端自动注入的自定义判断条件变量（如发起公司 company），
     * 供前端审批路径预览按真实条件高亮分支
     */
    Map<String, Object> getCustomVariables();

    /** 按指定发起职位身份获取当前登录人后端注入的自定义判断条件变量 */
    Map<String, Object> getCustomVariables(Long positionId);

    /**
     * 获取当前登录人在职位管理中已配置的流程发起身份列表（公司-部门-职位，含默认标记）
     */
    List<FlowStartIdentity> getStartIdentities();


    /**
     * 激活或挂起流程定义
     *
     * @param state    状态
     * @param deployId 流程部署ID
     */
    void updateState(Integer state, String deployId);


    /**
     * 删除流程定义
     *
     * @param deployId 流程部署ID act_ge_bytearray 表中 deployment_id值
     */
    void delete(String deployId);


    /**
     * 读取图片文件
     * @param deployId
     * @return
     */
    InputStream readImage(String deployId);
}
