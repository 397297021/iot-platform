package com.popjoy.iot.device.service.impl;

import com.popjoy.iot.device.domain.aggregate.DeviceAggregate;
import com.popjoy.iot.device.domain.repository.DeviceRepository;
import com.popjoy.iot.device.domain.valueobject.DeviceId;
import com.popjoy.iot.device.service.DeviceDomainService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Mono;

/**
 * 设备领域服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class DeviceDomainServiceImpl implements DeviceDomainService {

    private final DeviceRepository deviceRepository;

    @Override
    public Mono<DeviceId> registerDevice(DeviceAggregate device) {
        log.info("Registering device: {}", device.getDeviceId());

        // 注册设备逻辑
        device.register();

        return deviceRepository.save(device)
                .map(DeviceAggregate::getDeviceId)
                .doOnSuccess(deviceId ->
                    log.info("Device registered successfully: {}", deviceId))
                .doOnError(error ->
                    log.error("Failed to register device: {}", device.getDeviceId(), error));
    }

    @Override
    public Mono<Void> updateDevice(DeviceId deviceId, DeviceAggregate device) {
        log.info("Updating device: {}", deviceId);

        return deviceRepository.findById(deviceId)
                .switchIfEmpty(Mono.error(new RuntimeException("Device not found: " + deviceId)))
                .flatMap(existingDevice -> {
                    existingDevice.updateInfo(device.getDeviceInfo());
                    return deviceRepository.save(existingDevice);
                })
                .then()
                .doOnSuccess(v -> log.info("Device updated successfully: {}", deviceId))
                .doOnError(error -> log.error("Failed to update device: {}", deviceId, error));
    }

    @Override
    public Mono<Void> deleteDevice(DeviceId deviceId) {
        log.info("Deleting device: {}", deviceId);

        return deviceRepository.deleteById(deviceId)
                .doOnSuccess(v -> log.info("Device deleted successfully: {}", deviceId))
                .doOnError(error -> log.error("Failed to delete device: {}", deviceId, error));
    }

    @Override
    public Mono<Void> deviceOnline(DeviceId deviceId) {
        log.info("Device online: {}", deviceId);

        return deviceRepository.findById(deviceId)
                .switchIfEmpty(Mono.error(new RuntimeException("Device not found: " + deviceId)))
                .flatMap(device -> {
                    device.online();
                    return deviceRepository.save(device);
                })
                .then()
                .doOnSuccess(v -> log.info("Device online successfully: {}", deviceId))
                .doOnError(error -> log.error("Failed to set device online: {}", deviceId, error));
    }

    @Override
    public Mono<Void> deviceOffline(DeviceId deviceId) {
        log.info("Device offline: {}", deviceId);

        return deviceRepository.findById(deviceId)
                .flatMap(device -> {
                    device.offline();
                    return deviceRepository.save(device);
                })
                .then()
                .doOnSuccess(v -> log.info("Device offline successfully: {}", deviceId))
                .doOnError(error -> log.error("Failed to set device offline: {}", deviceId, error));
    }

    @Override
    public Mono<Void> reportProperty(DeviceId deviceId, String propertyName, Object value) {
        log.debug("Reporting property for device: {}, property: {}, value: {}", deviceId, propertyName, value);

        return deviceRepository.findById(deviceId)
                .switchIfEmpty(Mono.error(new RuntimeException("Device not found: " + deviceId)))
                .flatMap(device -> {
                    device.reportProperty(propertyName, value);
                    return deviceRepository.save(device);
                })
                .then()
                .doOnError(error -> log.error("Failed to report property for device: {}, property: {}",
                    deviceId, propertyName, error));
    }

    @Override
    public Mono<Void> reportProperties(DeviceId deviceId, java.util.Map<String, Object> properties) {
        log.debug("Reporting properties for device: {}, properties count: {}", deviceId, properties.size());

        return deviceRepository.findById(deviceId)
                .switchIfEmpty(Mono.error(new RuntimeException("Device not found: " + deviceId)))
                .flatMap(device -> {
                    properties.forEach(device::reportProperty);
                    return deviceRepository.save(device);
                })
                .then()
                .doOnError(error -> log.error("Failed to report properties for device: {}", deviceId, error));
    }

    @Override
    public Mono<DeviceAggregate> getDevice(DeviceId deviceId) {
        log.debug("Getting device: {}", deviceId);

        return deviceRepository.findById(deviceId)
                .doOnError(error -> log.error("Failed to get device: {}", deviceId, error));
    }

    @Override
    public Mono<Boolean> deviceExists(DeviceId deviceId) {
        log.debug("Checking if device exists: {}", deviceId);

        return deviceRepository.existsById(deviceId)
                .doOnError(error -> log.error("Failed to check device existence: {}", deviceId, error));
    }
}