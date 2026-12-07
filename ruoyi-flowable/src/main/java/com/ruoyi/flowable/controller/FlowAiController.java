package com.ruoyi.flowable.controller;

import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.domain.dto.AiFlowGenerateVo;
import com.ruoyi.flowable.service.IFlowAiService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;


/**
 * AI 流程图：根据自然语言描述生成流程定义
 *
 * @author ruoyi
 */
@Slf4j
@Api(tags = "AI流程图")
@RestController
@RequestMapping("/flowable/ai")
public class FlowAiController extends BaseController {

    @Autowired
    private IFlowAiService flowAiService;

    /**
     * 根据描述生成流程（信息不足时返回追问）
     */
    @ApiOperation(value = "AI生成流程图")
    @PostMapping("/generate")
    public AjaxResult generate(@RequestBody AiFlowGenerateVo vo) {
        return AjaxResult.success(flowAiService.generate(vo));
    }

    /**
     * 查询 AI 能力状态，前端用于提示是否已配置密钥
     */
    @ApiOperation(value = "AI能力状态")
    @GetMapping("/status")
    public AjaxResult status() {
        return AjaxResult.success(flowAiService.status());
    }
}
