package com.popjoy.iot.device.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 设备属性实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DeviceProperty {

    /**
     * 属性ID
     */
    private String id;

    /**
     * 设备ID
     */
    private String deviceId;

    /**
     * 属性名称
     */
    private String propertyName;

    /**
     * 属性值
     */
    private Object propertyValue;

    /**
     * 属性类型
     */
    private String propertyType;

    /**
     * 属性单位
     */
    private String unit;

    /**
     * 上报时间
     */
    private LocalDateTime reportedTime;

    /**
     * 描述信息
     */
    private String description;

    /**
     * 扩展信息（JSON格式）
     */
    private String extensionInfo;

    /**
     * 获取属性值（类型安全）
     */
    public String getStringValue() {
        return propertyValue != null ? propertyValue.toString() : null;
    }

    public Integer getIntValue() {
        if (propertyValue instanceof Integer) {
            return (Integer) propertyValue;
        }
        if (propertyValue instanceof String) {
            try {
                return Integer.parseInt((String) propertyValue);
            } catch (NumberFormatException e) {
                return null;
            }
        }
        return null;
    }

    public Double getDoubleValue() {
        if (propertyValue instanceof Double) {
            return (Double) propertyValue;
        }
        if (propertyValue instanceof Number) {
            return ((Number) propertyValue).doubleValue();
        }
        if (propertyValue instanceof String) {
            try {
                return Double.parseDouble((String) propertyValue);
            } catch (NumberFormatException e) {
                return null;
            }
        }
        return null;
    }

    public Boolean getBooleanValue() {
        if (propertyValue instanceof Boolean) {
            return (Boolean) propertyValue;
        }
        if (propertyValue instanceof String) {
            return Boolean.parseBoolean((String) propertyValue);
        }
        return null;
    }

    /**
     * 更新属性值
     */
    public void updateValue(Object newValue) {
        this.propertyValue = newValue;
        this.reportedTime = LocalDateTime.now();
    }

    /**
     * 检查属性是否过期
     */
    public boolean isExpired(int maxAgeSeconds) {
        if (reportedTime == null) {
            return true;
        }
        return reportedTime.plusSeconds(maxAgeSeconds).isBefore(LocalDateTime.now());
    }
}