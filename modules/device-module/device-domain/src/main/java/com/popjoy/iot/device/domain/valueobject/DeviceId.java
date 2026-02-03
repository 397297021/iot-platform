package com.popjoy.iot.device.domain.valueobject;

import lombok.Value;

import java.util.UUID;

/**
 * 设备ID值对象
 * 确保设备ID的唯一性和不变性
 */
@Value
public class DeviceId {

    /**
     * 设备ID字符串
     */
    String id;

    /**
     * 创建新的设备ID
     */
    public static DeviceId newId() {
        return new DeviceId(UUID.randomUUID().toString().replace("-", ""));
    }

    /**
     * 从字符串创建设备ID
     */
    public static DeviceId of(String id) {
        if (id == null || id.trim().isEmpty()) {
            throw new IllegalArgumentException("设备ID不能为空");
        }
        return new DeviceId(id.trim());
    }

    /**
     * 验证设备ID格式
     */
    public boolean isValid() {
        return id != null && !id.trim().isEmpty() && id.length() >= 8;
    }

    @Override
    public String toString() {
        return id;
    }
}