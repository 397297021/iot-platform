package com.popjoy.iot.device.domain.aggregate;

import com.popjoy.iot.device.domain.entity.DeviceInfo;
import com.popjoy.iot.device.domain.entity.DeviceProperty;
import com.popjoy.iot.device.domain.valueobject.DeviceId;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * 设备聚合根
 * 管理设备的完整生命周期和状态
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DeviceAggregate {

    /**
     * 设备ID（值对象）
     */
    private DeviceId deviceId;

    /**
     * 设备信息（实体）
     */
    private DeviceInfo deviceInfo;

    /**
     * 设备状态聚合
     */
    private DeviceState state;

    /**
     * 设备属性列表
     */
    private List<DeviceProperty> properties;

    /**
     * 创建时间
     */
    private LocalDateTime createdTime;

    /**
     * 更新时间
     */
    private LocalDateTime updatedTime;

    /**
     * 注册设备
     */
    public void register() {
        if (this.state != null && !DeviceState.UNREGISTERED.equals(this.state.getStatus())) {
            throw new IllegalStateException("设备已注册");
        }

        this.state = DeviceState.builder()
                .status(DeviceState.REGISTERED)
                .lastOnlineTime(LocalDateTime.now())
                .build();

        this.createdTime = LocalDateTime.now();
        this.updatedTime = LocalDateTime.now();
    }

    /**
     * 设备上线
     */
    public void online() {
        if (this.state == null || !DeviceState.REGISTERED.equals(this.state.getStatus())) {
            throw new IllegalStateException("设备未注册，无法上线");
        }

        this.state.setStatus(DeviceState.ONLINE);
        this.state.setLastOnlineTime(LocalDateTime.now());
        this.updatedTime = LocalDateTime.now();
    }

    /**
     * 设备下线
     */
    public void offline() {
        if (this.state == null || !DeviceState.ONLINE.equals(this.state.getStatus())) {
            return; // 已经是离线状态
        }

        this.state.setStatus(DeviceState.OFFLINE);
        this.state.setLastOfflineTime(LocalDateTime.now());
        this.updatedTime = LocalDateTime.now();
    }

    /**
     * 上报设备属性
     */
    public void reportProperty(String propertyName, Object value) {
        if (this.properties == null) {
            this.properties = new java.util.ArrayList<>();
        }

        DeviceProperty property = this.properties.stream()
                .filter(p -> propertyName.equals(p.getPropertyName()))
                .findFirst()
                .orElse(null);

        if (property == null) {
            property = DeviceProperty.builder()
                    .deviceId(this.deviceId.getId())
                    .propertyName(propertyName)
                    .propertyValue(value)
                    .reportedTime(LocalDateTime.now())
                    .build();
            this.properties.add(property);
        } else {
            property.setPropertyValue(value);
            property.setReportedTime(LocalDateTime.now());
        }

        this.updatedTime = LocalDateTime.now();
    }

    /**
     * 更新设备信息
     */
    public void updateInfo(DeviceInfo newInfo) {
        this.deviceInfo = newInfo;
        this.updatedTime = LocalDateTime.now();
    }

    /**
     * 检查设备是否在线
     */
    public boolean isOnline() {
        return this.state != null && DeviceState.ONLINE.equals(this.state.getStatus());
    }

    /**
     * 检查设备是否已注册
     */
    public boolean isRegistered() {
        return this.state != null && !DeviceState.UNREGISTERED.equals(this.state.getStatus());
    }
}