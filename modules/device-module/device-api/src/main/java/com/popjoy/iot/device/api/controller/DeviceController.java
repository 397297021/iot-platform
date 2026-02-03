package com.popjoy.iot.device.api.controller;

import com.popjoy.iot.device.service.DeviceDomainService;
import com.popjoy.iot.device.domain.aggregate.DeviceAggregate;
import com.popjoy.iot.device.domain.valueobject.DeviceId;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Mono;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;

/**
 * 设备管理控制器
 */
@Slf4j
@RestController
@RequestMapping("/api/v1/devices")
@Tag(name = "设备管理", description = "设备注册、状态管理等API")
@RequiredArgsConstructor
@Validated
public class DeviceController {

    private final DeviceDomainService deviceDomainService;

    @PostMapping("/register")
    @Operation(summary = "注册设备", description = "注册新的物联网设备")
    public Mono<ResponseEntity<DeviceRegisterResponse>> registerDevice(
            @Valid @RequestBody DeviceRegisterRequest request) {

        log.info("Registering device: {}", request.getDeviceName());

        DeviceAggregate device = DeviceAggregate.builder()
                .deviceId(DeviceId.newId())
                .deviceInfo(com.popjoy.iot.device.domain.entity.DeviceInfo.builder()
                        .deviceName(request.getDeviceName())
                        .deviceType(request.getDeviceType())
                        .deviceModel(request.getDeviceModel())
                        .manufacturer(request.getManufacturer())
                        .protocolId(request.getProtocolId())
                        .productId(request.getProductId())
                        .description(request.getDescription())
                        .build())
                .build();

        return deviceDomainService.registerDevice(device)
                .map(deviceId -> ResponseEntity.ok(DeviceRegisterResponse.builder()
                        .deviceId(deviceId.getId())
                        .message("Device registered successfully")
                        .build()))
                .onErrorResume(error -> {
                    log.error("Failed to register device: {}", request.getDeviceName(), error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                            .body(DeviceRegisterResponse.builder()
                                    .message("Failed to register device: " + error.getMessage())
                                    .build()));
                });
    }

    @PutMapping("/{deviceId}")
    @Operation(summary = "更新设备", description = "更新设备基本信息")
    public Mono<ResponseEntity<Void>> updateDevice(
            @PathVariable @NotBlank String deviceId,
            @Valid @RequestBody DeviceUpdateRequest request) {

        log.info("Updating device: {}", deviceId);

        DeviceAggregate device = DeviceAggregate.builder()
                .deviceInfo(com.popjoy.iot.device.domain.entity.DeviceInfo.builder()
                        .deviceName(request.getDeviceName())
                        .deviceType(request.getDeviceType())
                        .deviceModel(request.getDeviceModel())
                        .manufacturer(request.getManufacturer())
                        .protocolId(request.getProtocolId())
                        .productId(request.getProductId())
                        .description(request.getDescription())
                        .location(request.getLocation())
                        .tags(request.getTags())
                        .build())
                .build();

        return deviceDomainService.updateDevice(DeviceId.of(deviceId), device)
                .then(Mono.just(ResponseEntity.ok().build()))
                .onErrorResume(error -> {
                    log.error("Failed to update device: {}", deviceId, error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
                });
    }

    @DeleteMapping("/{deviceId}")
    @Operation(summary = "删除设备", description = "删除指定的设备")
    public Mono<ResponseEntity<Void>> deleteDevice(
            @PathVariable @NotBlank String deviceId) {

        log.info("Deleting device: {}", deviceId);

        return deviceDomainService.deleteDevice(DeviceId.of(deviceId))
                .then(Mono.just(ResponseEntity.ok().build()))
                .onErrorResume(error -> {
                    log.error("Failed to delete device: {}", deviceId, error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
                });
    }

    @PostMapping("/{deviceId}/online")
    @Operation(summary = "设备上线", description = "标记设备为在线状态")
    public Mono<ResponseEntity<Void>> deviceOnline(
            @PathVariable @NotBlank String deviceId) {

        log.info("Device online: {}", deviceId);

        return deviceDomainService.deviceOnline(DeviceId.of(deviceId))
                .then(Mono.just(ResponseEntity.ok().build()))
                .onErrorResume(error -> {
                    log.error("Failed to set device online: {}", deviceId, error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
                });
    }

    @PostMapping("/{deviceId}/offline")
    @Operation(summary = "设备下线", description = "标记设备为离线状态")
    public Mono<ResponseEntity<Void>> deviceOffline(
            @PathVariable @NotBlank String deviceId) {

        log.info("Device offline: {}", deviceId);

        return deviceDomainService.deviceOffline(DeviceId.of(deviceId))
                .then(Mono.just(ResponseEntity.ok().build()))
                .onErrorResume(error -> {
                    log.error("Failed to set device offline: {}", deviceId, error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
                });
    }

    @PostMapping("/{deviceId}/properties")
    @Operation(summary = "上报设备属性", description = "上报设备的属性数据")
    public Mono<ResponseEntity<Void>> reportProperties(
            @PathVariable @NotBlank String deviceId,
            @Valid @RequestBody DevicePropertyReportRequest request) {

        log.info("Reporting properties for device: {}, properties: {}", deviceId, request.getProperties().size());

        return deviceDomainService.reportProperties(DeviceId.of(deviceId), request.getProperties())
                .then(Mono.just(ResponseEntity.ok().build()))
                .onErrorResume(error -> {
                    log.error("Failed to report properties for device: {}", deviceId, error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
                });
    }

    @GetMapping("/{deviceId}")
    @Operation(summary = "获取设备信息", description = "获取指定设备的信息")
    public Mono<ResponseEntity<DeviceInfoResponse>> getDevice(
            @PathVariable @NotBlank String deviceId) {

        log.info("Getting device info: {}", deviceId);

        return deviceDomainService.getDevice(DeviceId.of(deviceId))
                .map(this::convertToResponse)
                .map(ResponseEntity::ok)
                .defaultIfEmpty(ResponseEntity.notFound().build())
                .onErrorResume(error -> {
                    log.error("Failed to get device info: {}", deviceId, error);
                    return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
                });
    }

    private DeviceInfoResponse convertToResponse(DeviceAggregate device) {
        return DeviceInfoResponse.builder()
                .deviceId(device.getDeviceId().getId())
                .deviceName(device.getDeviceInfo().getDeviceName())
                .deviceType(device.getDeviceInfo().getDeviceType())
                .deviceModel(device.getDeviceInfo().getDeviceModel())
                .manufacturer(device.getDeviceInfo().getManufacturer())
                .protocolId(device.getDeviceInfo().getProtocolId())
                .productId(device.getDeviceInfo().getProductId())
                .description(device.getDeviceInfo().getDescription())
                .location(device.getDeviceInfo().getLocation())
                .tags(device.getDeviceInfo().getTags())
                .status(device.getState().getStatus())
                .lastOnlineTime(device.getState().getLastOnlineTime())
                .lastOfflineTime(device.getState().getLastOfflineTime())
                .createdTime(device.getCreatedTime())
                .updatedTime(device.getUpdatedTime())
                .build();
    }
}