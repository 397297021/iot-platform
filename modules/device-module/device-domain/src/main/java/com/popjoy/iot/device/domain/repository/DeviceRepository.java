package com.popjoy.iot.device.domain.repository;

import com.popjoy.iot.device.domain.aggregate.DeviceAggregate;
import com.popjoy.iot.device.domain.valueobject.DeviceId;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

/**
 * 设备仓储接口
 */
public interface DeviceRepository {

    /**
     * 根据ID查找设备
     */
    Mono<DeviceAggregate> findById(DeviceId deviceId);

    /**
     * 保存设备
     */
    Mono<DeviceAggregate> save(DeviceAggregate device);

    /**
     * 根据ID删除设备
     */
    Mono<Void> deleteById(DeviceId deviceId);

    /**
     * 检查设备是否存在
     */
    Mono<Boolean> existsById(DeviceId deviceId);

    /**
     * 查找所有设备
     */
    Flux<DeviceAggregate> findAll();

    /**
     * 根据设备类型查找设备
     */
    Flux<DeviceAggregate> findByDeviceType(String deviceType);

    /**
     * 根据协议ID查找设备
     */
    Flux<DeviceAggregate> findByProtocolId(String protocolId);

    /**
     * 查找在线设备
     */
    Flux<DeviceAggregate> findOnlineDevices();

    /**
     * 查找离线设备
     */
    Flux<DeviceAggregate> findOfflineDevices();
}