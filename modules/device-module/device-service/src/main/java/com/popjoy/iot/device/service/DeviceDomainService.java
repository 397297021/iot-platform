package com.popjoy.iot.device.service;

import com.popjoy.iot.device.domain.aggregate.DeviceAggregate;
import com.popjoy.iot.device.domain.valueobject.DeviceId;
import reactor.core.publisher.Mono;

/**
 * 设备领域服务接口
 */
public interface DeviceDomainService {

    /**
     * 注册设备
     */
    Mono<DeviceId> registerDevice(DeviceAggregate device);

    /**
     * 更新设备
     */
    Mono<Void> updateDevice(DeviceId deviceId, DeviceAggregate device);

    /**
     * 删除设备
     */
    Mono<Void> deleteDevice(DeviceId deviceId);

    /**
     * 设备上线
     */
    Mono<Void> deviceOnline(DeviceId deviceId);

    /**
     * 设备下线
     */
    Mono<Void> deviceOffline(DeviceId deviceId);

    /**
     * 上报设备属性
     */
    Mono<Void> reportProperty(DeviceId deviceId, String propertyName, Object value);

    /**
     * 批量上报设备属性
     */
    Mono<Void> reportProperties(DeviceId deviceId, java.util.Map<String, Object> properties);

    /**
     * 获取设备聚合
     */
    Mono<DeviceAggregate> getDevice(DeviceId deviceId);

    /**
     * 检查设备是否存在
     */
    Mono<Boolean> deviceExists(DeviceId deviceId);
}