package com.ruoyi.common.utils.sign;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * 大模型 API Key 的加密、解密与脱敏工具。
 *
 * <p>数据库中不保存明文密钥：落库前用 AES/GCM 加密并加上 {@code ENC:} 前缀，读取时再解密。
 * 使用随机 IV，同一明文每次加密结果不同，避免密文可比对。</p>
 *
 * <p>加密口令优先取环境变量 {@code RUOYI_AI_SECRET}（或 JVM 参数 {@code -Druoyi.ai.secret=xxx}），
 * 未设置时回落到内置默认值。生产环境建议通过环境变量注入独立口令；
 * 更换口令会导致历史密文无法解密（届时在页面上重新填写密钥即可）。</p>
 *
 * @author ruoyi
 */
public class AiKeyCipher
{
    /** 密文前缀，用于区分明文与密文，兼容历史明文数据 */
    private static final String PREFIX = "ENC:";

    private static final String TRANSFORMATION = "AES/GCM/NoPadding";

    private static final int IV_LENGTH = 12;

    private static final int TAG_BITS = 128;

    private static final String DEFAULT_SECRET = "ruoyi-flowable-ai-model-key-v1";

    private static final SecureRandom RANDOM = new SecureRandom();

    private AiKeyCipher()
    {
    }

    /**
     * 判断文本是否为本工具生成的密文
     */
    public static boolean isEncrypted(String text)
    {
        return text != null && text.startsWith(PREFIX);
    }

    /**
     * 加密，空值原样返回
     */
    public static String encrypt(String plainText)
    {
        if (plainText == null || plainText.isEmpty())
        {
            return plainText;
        }
        try
        {
            byte[] iv = new byte[IV_LENGTH];
            RANDOM.nextBytes(iv);
            Cipher cipher = Cipher.getInstance(TRANSFORMATION);
            cipher.init(Cipher.ENCRYPT_MODE, secretKey(), new GCMParameterSpec(TAG_BITS, iv));
            byte[] encrypted = cipher.doFinal(plainText.getBytes(StandardCharsets.UTF_8));
            // 密文结构：IV(12) + 密文
            byte[] result = new byte[iv.length + encrypted.length];
            System.arraycopy(iv, 0, result, 0, iv.length);
            System.arraycopy(encrypted, 0, result, iv.length, encrypted.length);
            return PREFIX + Base64.getEncoder().encodeToString(result);
        }
        catch (Exception e)
        {
            throw new IllegalStateException("密钥加密失败：" + e.getMessage(), e);
        }
    }

    /**
     * 解密。非密文（历史明文）原样返回；解密失败返回 null，由调用方提示重新填写
     */
    public static String decrypt(String text)
    {
        if (text == null || text.isEmpty())
        {
            return text;
        }
        if (!isEncrypted(text))
        {
            return text;
        }
        try
        {
            byte[] raw = Base64.getDecoder().decode(text.substring(PREFIX.length()));
            byte[] iv = new byte[IV_LENGTH];
            byte[] payload = new byte[raw.length - IV_LENGTH];
            System.arraycopy(raw, 0, iv, 0, IV_LENGTH);
            System.arraycopy(raw, IV_LENGTH, payload, 0, payload.length);
            Cipher cipher = Cipher.getInstance(TRANSFORMATION);
            cipher.init(Cipher.DECRYPT_MODE, secretKey(), new GCMParameterSpec(TAG_BITS, iv));
            return new String(cipher.doFinal(payload), StandardCharsets.UTF_8);
        }
        catch (Exception e)
        {
            return null;
        }
    }

    /**
     * 脱敏展示：sk-abcd****wxyz；传入密文时先解密再脱敏
     */
    public static String mask(String key)
    {
        if (key == null || key.trim().isEmpty())
        {
            return "";
        }
        String value = isEncrypted(key) ? decrypt(key) : key;
        if (value == null || value.trim().isEmpty())
        {
            return "****";
        }
        value = value.trim();
        if (value.length() <= 8)
        {
            return "****";
        }
        String head = value.length() >= 12 ? value.substring(0, 6) : value.substring(0, 3);
        String tail = value.substring(value.length() - 4);
        return head + "****" + tail;
    }

    private static SecretKeySpec secretKey() throws Exception
    {
        String secret = System.getenv("RUOYI_AI_SECRET");
        if (secret == null || secret.trim().isEmpty())
        {
            secret = System.getProperty("ruoyi.ai.secret");
        }
        if (secret == null || secret.trim().isEmpty())
        {
            secret = DEFAULT_SECRET;
        }
        byte[] digest = MessageDigest.getInstance("SHA-256").digest(secret.getBytes(StandardCharsets.UTF_8));
        return new SecretKeySpec(digest, "AES");
    }
}
