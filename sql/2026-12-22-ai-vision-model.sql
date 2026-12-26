-- ============================================================
-- AI 图片识别：大模型配置新增「用途」字段
-- 日期：2026-12-22
-- 说明：
--   1. model_type = chat   → 对话模型，供「AI 生成流程图」使用（现有行为不变）
--   2. model_type = vision → 视觉模型，供「图片识别填入」使用
--   3. 存量数据全部回填为 chat，并对 chat 类型维持原有「全局一条默认」规则；
--      vision 类型的配置不参与默认竞争，前端不显示「设为默认」开关。
--   4. 新增索引便于按用途 + 状态筛选。
-- ============================================================

ALTER TABLE sys_ai_model_config
    ADD COLUMN model_type varchar(20) NOT NULL DEFAULT 'chat' COMMENT '用途：chat-对话 vision-图片识别' AFTER platform;

-- 存量配置统一归为对话模型（默认值已覆盖，显式写出便于复核）
UPDATE sys_ai_model_config SET model_type = 'chat' WHERE model_type IS NULL OR model_type = '';

-- 按用途 + 状态建立索引，替代/补充原有 platform 索引的查询场景
ALTER TABLE sys_ai_model_config
    ADD KEY idx_ai_model_type_status (model_type, status);

-- ------------------------------------------------------------
-- 使用说明（不要直接执行下面这段，仅作配置参考）：
-- 在「系统管理 → 大模型配置」新增一条配置：
--   配置名称：流程图图片识别（视觉）
--   用途：图片识别（vision）
--   平台类型：qwen / zhipu / openai / custom 均可，只要支持 OpenAI 兼容的 image_url
--   接口地址示例（通义千问兼容模式）：https://dashscope.aliyuncs.com/compatible-mode/v1
--   模型名称示例：qwen-vl-max / qwen-vl-plus
--   API 密钥：对应平台密钥
--   设为默认：关闭（vision 配置不参与默认）
-- ------------------------------------------------------------
