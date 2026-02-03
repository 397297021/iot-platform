package com.popjoy.iot.device.api.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 设备信息响应
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "设备信息响应")
public class DeviceInfoResponse {

    @Schema(description = "设备ID", example = "550e8400e29b41d4a716446655440000")
    private String deviceId;

    @Schema(description = "设备名称", example = "温度传感器001")
    private String deviceName;

    @Schema(description = "设备类型", example = "TEMPERATURE_SENSOR")
    private String deviceType;

    @Schema(description = "设备型号", example = "TS-001")
    private String deviceModel;

    @Schema(description = "制造商", example = "华为")
    private String manufacturer;

    @Schema(description = "协议ID", example = "mqtt-protocol")
    private String protocolId;

    @Schema(description = "产品ID", example = "temperature-sensor-v1")
    private String productId;

    @Schema(description = "设备描述", example = "室内温度监测传感器")
    private String description;

    @Schema(description = "设备位置", example = "1号楼101室")
    private String location;

    @Schema(description = "设备标签（JSON格式）", example = "{\"env\":\"indoor\",\"floor\":\"1\"}")
    private String tags;

    @Schema(description = "设备状态", example = "ONLINE")
    private String status;

    @Schema(description = "最后上线时间")
    private LocalDateTime lastOnlineTime;

    @Schema(description = "最后下线时间")
    private LocalDateTime lastOfflineTime;

    @Schema(description = "创建时间")
    private LocalDateTime createdTime;

    @Schema(description = "更新时间")
    private LocalDateTime updatedTime;
}