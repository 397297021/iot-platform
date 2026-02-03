package com.popjoy.iot.device.api.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import jakarta.validation.constraints.NotEmpty;
import java.util.Map;

/**
 * 设备属性上报请求
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "设备属性上报请求")
public class DevicePropertyReportRequest {

    @Schema(description = "设备属性数据", required = true,
            example = "{\"temperature\":25.5,\"humidity\":60.2,\"battery\":85}")
    @NotEmpty(message = "设备属性不能为空")
    private Map<String, Object> properties;
}