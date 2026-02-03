package com.popjoy.iot.device.infrastructure.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;

/**
 * 设备属性Mapper接口
 */
@Mapper
public interface DevicePropertyMapper extends BaseMapper<DevicePropertyEntity> {
}