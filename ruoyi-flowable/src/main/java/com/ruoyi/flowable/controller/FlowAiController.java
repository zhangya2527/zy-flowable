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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import java.util.Map;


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

    /**
     * 图片文字识别：上传图片，返回识别出的纯文本
     * 使用「图片识别」用途的视觉模型，与生成流程图所用的默认对话配置相互独立
     */
    @ApiOperation(value = "图片识别提取文字")
    @PostMapping("/ocr")
    public AjaxResult ocr(@RequestParam("file") MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return AjaxResult.warn("图片为空");
        }
        if (file.getSize() > 8 * 1024 * 1024) {
            return AjaxResult.warn("图片不能超过 8MB");
        }
        String contentType = file.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            return AjaxResult.warn("仅支持图片格式");
        }
        try {
            String text = flowAiService.recognizeText(file.getBytes(), contentType);
            return AjaxResult.success(text == null ? "" : text);
        } catch (Exception e) {
            log.error("图片识别失败, fileName={}", file.getOriginalFilename(), e);
            String msg = e.getMessage();
            // 把面向用户的 ServiceException 提示透出，其它异常统一兜底
            return AjaxResult.error(msg == null || msg.isEmpty() ? "图片识别失败，请稍后重试" : msg);
        }
    }

    /** 查询图片识别能力状态，前端用于提示是否配置了视觉模型 */
    @ApiOperation(value = "图片识别能力状态")
    @GetMapping("/ocr/status")
    public AjaxResult ocrStatus() {
        Map<String, Object> data = flowAiService.ocrStatus();
        return AjaxResult.success(data);
    }
}
