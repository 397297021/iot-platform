package com.popjoy.iot.device.api.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import jakarta.validation.constraints.NotBlank;

/**
 * 设备注册请求
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "设备注册请求")
public class DeviceRegisterRequest {

    @Schema(description = "设备名称", required = true, example = "温度传感器001")
    @NotBlank(message = "设备名称不能为空")
    private String deviceName;

    @Schema(description = "设备类型", required = true, example = "TEMPERATURE_SENSOR")
    @NotBlank(message = "设备类型不能为空")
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
}