package com.popjoy.iot.device.infrastructure.repository;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.popjoy.iot.device.domain.aggregate.DeviceAggregate;
import com.popjoy.iot.device.domain.aggregate.DeviceState;
import com.popjoy.iot.device.domain.entity.DeviceInfo;
import com.popjoy.iot.device.domain.entity.DeviceProperty;
import com.popjoy.iot.device.domain.repository.DeviceRepository;
import com.popjoy.iot.device.domain.valueobject.DeviceId;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * MyBatis-Plus设备仓储实现
 */
@Slf4j
@Repository
@RequiredArgsConstructor
public class MyBatisPlusDeviceRepository implements DeviceRepository {

    private final DeviceMapper deviceMapper;
    private final DevicePropertyMapper devicePropertyMapper;

    @Override
    public Mono<DeviceAggregate> findById(DeviceId deviceId) {
        log.debug("Finding device by id: {}", deviceId);

        return Mono.fromCallable(() -> {
            DeviceEntity entity = deviceMapper.selectById(deviceId.getId());
            return entity != null ? convertToAggregate(entity).block() : null;
        });
    }

    @Override
    public Mono<DeviceAggregate> save(DeviceAggregate device) {
        log.debug("Saving device: {}", device.getDeviceId());

        return Mono.fromCallable(() -> {
            DeviceEntity entity = convertToEntity(device);
            int result = deviceMapper.insert(entity);
            if (result > 0) {
                device.setCreatedTime(entity.getCreatedTime());
                device.setUpdatedTime(entity.getUpdatedTime());
            }
            return device;
        }).doOnError(error -> log.error("Failed to save device: {}", device.getDeviceId(), error));
    }

    @Override
    public Mono<Void> deleteById(DeviceId deviceId) {
        log.debug("Deleting device by id: {}", deviceId);

        return Mono.fromRunnable(() -> {
            deviceMapper.deleteById(deviceId.getId());
        }).then().doOnError(error -> log.error("Failed to delete device: {}", deviceId, error));
    }

    @Override
    public Mono<Boolean> existsById(DeviceId deviceId) {
        log.debug("Checking if device exists: {}", deviceId);

        return Mono.fromCallable(() -> deviceMapper.selectById(deviceId.getId()) != null)
                .doOnError(error -> log.error("Failed to check device existence: {}", deviceId, error));
    }

    @Override
    public Flux<DeviceAggregate> findAll() {
        log.debug("Finding all devices");

        return Flux.fromIterable(deviceMapper.selectList(null))
                .flatMap(entity -> convertToAggregate(entity))
                .doOnError(error -> log.error("Failed to find all devices", error));
    }

    @Override
    public Flux<DeviceAggregate> findByDeviceType(String deviceType) {
        log.debug("Finding devices by type: {}", deviceType);

        LambdaQueryWrapper<DeviceEntity> queryWrapper = Wrappers.lambdaQuery();
        queryWrapper.eq(DeviceEntity::getDeviceType, deviceType);

        return Flux.fromIterable(deviceMapper.selectList(queryWrapper))
                .flatMap(entity -> convertToAggregate(entity))
                .doOnError(error -> log.error("Failed to find devices by type: {}", deviceType, error));
    }

    @Override
    public Flux<DeviceAggregate> findByProtocolId(String protocolId) {
        log.debug("Finding devices by protocol id: {}", protocolId);

        LambdaQueryWrapper<DeviceEntity> queryWrapper = Wrappers.lambdaQuery();
        queryWrapper.eq(DeviceEntity::getProtocolId, protocolId);

        return Flux.fromIterable(deviceMapper.selectList(queryWrapper))
                .flatMap(entity -> convertToAggregate(entity))
                .doOnError(error -> log.error("Failed to find devices by protocol id: {}", protocolId, error));
    }

    @Override
    public Flux<DeviceAggregate> findOnlineDevices() {
        log.debug("Finding online devices");

        LambdaQueryWrapper<DeviceEntity> queryWrapper = Wrappers.lambdaQuery();
        queryWrapper.eq(DeviceEntity::getStatus, DeviceState.ONLINE);

        return Flux.fromIterable(deviceMapper.selectList(queryWrapper))
                .flatMap(entity -> convertToAggregate(entity))
                .doOnError(error -> log.error("Failed to find online devices", error));
    }

    @Override
    public Flux<DeviceAggregate> findOfflineDevices() {
        log.debug("Finding offline devices");

        LambdaQueryWrapper<DeviceEntity> queryWrapper = Wrappers.lambdaQuery();
        queryWrapper.eq(DeviceEntity::getStatus, DeviceState.OFFLINE);

        return Flux.fromIterable(deviceMapper.selectList(queryWrapper))
                .flatMap(entity -> convertToAggregate(entity))
                .doOnError(error -> log.error("Failed to find offline devices", error));
    }

    /**
     * 转换为聚合根
     */
    private Mono<DeviceAggregate> convertToAggregate(DeviceEntity entity) {
        DeviceAggregate.DeviceAggregateBuilder builder = DeviceAggregate.builder()
                .deviceId(DeviceId.of(entity.getId()))
                .deviceInfo(DeviceInfo.builder()
                        .deviceName(entity.getDeviceName())
                        .deviceType(entity.getDeviceType())
                        .deviceModel(entity.getDeviceModel())
                        .manufacturer(entity.getManufacturer())
                        .protocolId(entity.getProtocolId())
                        .productId(entity.getProductId())
                        .description(entity.getDescription())
                        .location(entity.getLocation())
                        .tags(entity.getTags())
                        .extensionInfo(entity.getExtensionInfo())
                        .build())
                .state(DeviceState.builder()
                        .status(entity.getStatus())
                        .lastOnlineTime(entity.getLastOnlineTime())
                        .lastOfflineTime(entity.getLastOfflineTime())
                        .connectionAddress(entity.getConnectionAddress())
                        .connectionPort(entity.getConnectionPort())
                        .protocolType(entity.getProtocolType())
                        .extensionInfo(entity.getStateExtensionInfo())
                        .build())
                .createdTime(entity.getCreatedTime())
                .updatedTime(entity.getUpdatedTime());

        // 查询设备属性
        LambdaQueryWrapper<DevicePropertyEntity> propertyQueryWrapper = Wrappers.lambdaQuery();
        propertyQueryWrapper.eq(DevicePropertyEntity::getDeviceId, entity.getId());

        return Mono.fromCallable(() -> {
            List<DevicePropertyEntity> propertyEntities = devicePropertyMapper.selectList(propertyQueryWrapper);
            builder.properties(propertyEntities.stream()
                    .map(prop -> DeviceProperty.builder()
                            .id(prop.getId())
                            .deviceId(prop.getDeviceId())
                            .propertyName(prop.getPropertyName())
                            .propertyValue(prop.getPropertyValue())
                            .propertyType(prop.getPropertyType())
                            .unit(prop.getUnit())
                            .reportedTime(prop.getReportedTime())
                            .description(prop.getDescription())
                            .extensionInfo(prop.getExtensionInfo())
                            .build())
                    .collect(Collectors.toList()));
            return builder.build();
        });
    }

    /**
     * 转换为实体
     */
    private DeviceEntity convertToEntity(DeviceAggregate device) {
        DeviceEntity entity = new DeviceEntity();
        entity.setId(device.getDeviceId().getId());

        if (device.getDeviceInfo() != null) {
            entity.setDeviceName(device.getDeviceInfo().getDeviceName());
            entity.setDeviceType(device.getDeviceInfo().getDeviceType());
            entity.setDeviceModel(device.getDeviceInfo().getDeviceModel());
            entity.setManufacturer(device.getDeviceInfo().getManufacturer());
            entity.setProtocolId(device.getDeviceInfo().getProtocolId());
            entity.setProductId(device.getDeviceInfo().getProductId());
            entity.setDescription(device.getDeviceInfo().getDescription());
            entity.setLocation(device.getDeviceInfo().getLocation());
            entity.setTags(device.getDeviceInfo().getTags());
            entity.setExtensionInfo(device.getDeviceInfo().getExtensionInfo());
        }

        if (device.getState() != null) {
            entity.setStatus(device.getState().getStatus());
            entity.setLastOnlineTime(device.getState().getLastOnlineTime());
            entity.setLastOfflineTime(device.getState().getLastOfflineTime());
            entity.setConnectionAddress(device.getState().getConnectionAddress());
            entity.setConnectionPort(device.getState().getConnectionPort());
            entity.setProtocolType(device.getState().getProtocolType());
            entity.setStateExtensionInfo(device.getState().getExtensionInfo());
        }

        entity.setCreatedTime(device.getCreatedTime() != null ? device.getCreatedTime() : LocalDateTime.now());
        entity.setUpdatedTime(device.getUpdatedTime() != null ? device.getUpdatedTime() : LocalDateTime.now());

        return entity;
    }
}