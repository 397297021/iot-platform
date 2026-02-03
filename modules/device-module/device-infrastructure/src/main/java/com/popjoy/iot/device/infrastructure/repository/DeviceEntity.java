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
 * 设备实体（MyBatis-Plus映射）
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("device")
public class DeviceEntity {

    @TableId(type = IdType.INPUT)
    private String id;

    private String deviceName;

    private String deviceType;

    private String deviceModel;

    private String manufacturer;

    private String protocolId;

    private String productId;

    private String description;

    private String location;

    private String tags;

    private String extensionInfo;

    private String status;

    private LocalDateTime lastOnlineTime;

    private LocalDateTime lastOfflineTime;

    private String connectionAddress;

    private Integer connectionPort;

    private String protocolType;

    private String stateExtensionInfo;

    private LocalDateTime createdTime;

    private LocalDateTime updatedTime;
}