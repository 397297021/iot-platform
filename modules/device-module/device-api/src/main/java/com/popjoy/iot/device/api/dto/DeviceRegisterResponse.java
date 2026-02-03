package com.popjoy.iot.device.api.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 设备注册响应
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "设备注册响应")
public class DeviceRegisterResponse {

    @Schema(description = "设备ID", example = "550e8400e29b41d4a716446655440000")
    private String deviceId;

    @Schema(description = "响应消息", example = "Device registered successfully")
    private String message;
}