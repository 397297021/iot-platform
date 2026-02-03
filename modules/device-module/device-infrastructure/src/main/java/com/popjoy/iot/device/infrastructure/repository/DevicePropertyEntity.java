package com.popjoy.iot.device.infrastructure.repository;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 设备属性实体（MyBatis-Plus映射）
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("device_property")
public class DevicePropertyEntity {

    @TableId(type = IdType.INPUT)
    private String id;

    private String deviceId;

    private String propertyName;

    private Object propertyValue;

    private String propertyType;

    private String unit;

    private LocalDateTime reportedTime;

    private String description;

    private String extensionInfo;
}