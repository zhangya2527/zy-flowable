package com.ruoyi.system.domain;

/**
 * 职位「配置员工（人员列表分配）」列表展示对象
 * 数据来源：sys_user 员工列表，附带当前职位的分配状态
 *
 * @author ruoyi
 */
public class SysPositionEmployee
{
    /** 用户ID */
    private Long userId;

    /** 当前配置职位ID（查询条件） */
    private Long positionId;

    /** 登录账号 */
    private String userName;

    /** 中文名称（员工姓名） */
    private String nickName;

    /** 英文名称 */
    private String enName;

    /** 员工工号 */
    private String empNo;

    /** 分配状态：Y 已分配 / N 未分配 */
    private String assignStatus;

    /** 账号状态：0 正常 / 1 停用 */
    private String accountStatus;

    public Long getUserId()
    {
        return userId;
    }

    public void setUserId(Long userId)
    {
        this.userId = userId;
    }

    public Long getPositionId()
    {
        return positionId;
    }

    public void setPositionId(Long positionId)
    {
        this.positionId = positionId;
    }

    public String getUserName()
    {
        return userName;
    }

    public void setUserName(String userName)
    {
        this.userName = userName;
    }

    public String getNickName()
    {
        return nickName;
    }

    public void setNickName(String nickName)
    {
        this.nickName = nickName;
    }

    public String getEnName()
    {
        return enName;
    }

    public void setEnName(String enName)
    {
        this.enName = enName;
    }

    public String getEmpNo()
    {
        return empNo;
    }

    public void setEmpNo(String empNo)
    {
        this.empNo = empNo;
    }

    public String getAssignStatus()
    {
        return assignStatus;
    }

    public void setAssignStatus(String assignStatus)
    {
        this.assignStatus = assignStatus;
    }

    public String getAccountStatus()
    {
        return accountStatus;
    }

    public void setAccountStatus(String accountStatus)
    {
        this.accountStatus = accountStatus;
    }
}
