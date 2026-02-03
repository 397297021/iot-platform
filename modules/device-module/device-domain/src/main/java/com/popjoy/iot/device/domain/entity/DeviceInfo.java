package com.popjoy.iot.device.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 设备信息实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DeviceInfo {

    /**
     * 设备名称
     */
    private String deviceName;

    /**
     * 设备类型
     */
    private String deviceType;

    /**
     * 设备型号
     */
    private String deviceModel;

    /**
     * 制造商
     */
    private String manufacturer;

    /**
     * 协议ID
     */
    private String protocolId;

    /**
     * 产品ID
     */
    private String productId;

    /**
     * 描述信息
     */
    private String description;

    /**
     * 位置信息
     */
    private String location;

    /**
     * 标签（JSON格式）
     */
    private String tags;

    /**
     * 扩展信息（JSON格式）
     */
    private String extensionInfo;

    /**
     * 验证设备信息
     */
    public boolean isValid() {
        return deviceName != null && !deviceName.trim().isEmpty() &&
               deviceType != null && !deviceType.trim().isEmpty();
    }

    /**
     * 更新设备信息
     */
    public void update(DeviceInfo newInfo) {
        if (newInfo.getDeviceName() != null) {
            this.deviceName = newInfo.getDeviceName();
        }
        if (newInfo.getDeviceType() != null) {
            this.deviceType = newInfo.getDeviceType();
        }
        if (newInfo.getDeviceModel() != null) {
            this.deviceModel = newInfo.getDeviceModel();
        }
        if (newInfo.getManufacturer() != null) {
            this.manufacturer = newInfo.getManufacturer();
        }
        if (newInfo.getProtocolId() != null) {
            this.protocolId = newInfo.getProtocolId();
        }
        if (newInfo.getProductId() != null) {
            this.productId = newInfo.getProductId();
        }
        if (newInfo.getDescription() != null) {
            this.description = newInfo.getDescription();
        }
        if (newInfo.getLocation() != null) {
            this.location = newInfo.getLocation();
        }
        if (newInfo.getTags() != null) {
            this.tags = newInfo.getTags();
        }
        if (newInfo.getExtensionInfo() != null) {
            this.extensionInfo = newInfo.getExtensionInfo();
        }
    }
}