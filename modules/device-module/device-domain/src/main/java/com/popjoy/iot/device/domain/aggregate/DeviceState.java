package com.popjoy.iot.device.domain.aggregate;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 设备状态聚合
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DeviceState {

    public static final String UNREGISTERED = "UNREGISTERED";
    public static final String REGISTERED = "REGISTERED";
    public static final String ONLINE = "ONLINE";
    public static final String OFFLINE = "OFFLINE";
    public static final String DISABLED = "DISABLED";

    /**
     * 状态
     */
    private String status;

    /**
     * 最后上线时间
     */
    private LocalDateTime lastOnlineTime;

    /**
     * 最后下线时间
     */
    private LocalDateTime lastOfflineTime;

    /**
     * 连接地址
     */
    private String connectionAddress;

    /**
     * 连接端口
     */
    private Integer connectionPort;

    /**
     * 协议类型
     */
    private String protocolType;

    /**
     * 扩展信息（JSON格式）
     */
    private String extensionInfo;

    /**
     * 检查是否在线
     */
    public boolean isOnline() {
        return ONLINE.equals(this.status);
    }

    /**
     * 检查是否离线
     */
    public boolean isOffline() {
        return OFFLINE.equals(this.status);
    }

    /**
     * 检查是否已注册
     */
    public boolean isRegistered() {
        return !UNREGISTERED.equals(this.status);
    }

    /**
     * 检查是否已禁用
     */
    public boolean isDisabled() {
        return DISABLED.equals(this.status);
    }

    /**
     * 标记上线
     */
    public void markOnline() {
        this.status = ONLINE;
        this.lastOnlineTime = LocalDateTime.now();
    }

    /**
     * 标记下线
     */
    public void markOffline() {
        this.status = OFFLINE;
        this.lastOfflineTime = LocalDateTime.now();
    }

    /**
     * 禁用设备
     */
    public void disable() {
        this.status = DISABLED;
    }

    /**
     * 启用设备
     */
    public void enable() {
        if (DISABLED.equals(this.status)) {
            this.status = REGISTERED;
        }
    }
}