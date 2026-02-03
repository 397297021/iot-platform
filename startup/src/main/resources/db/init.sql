-- 物联网平台数据库初始化脚本

-- 创建数据库
CREATE DATABASE IF NOT EXISTS iot_platform DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE iot_platform;

-- 设备表
CREATE TABLE IF NOT EXISTS device (
    id VARCHAR(64) PRIMARY KEY COMMENT '设备ID',
    device_name VARCHAR(255) NOT NULL COMMENT '设备名称',
    device_type VARCHAR(64) NOT NULL COMMENT '设备类型',
    device_model VARCHAR(128) COMMENT '设备型号',
    manufacturer VARCHAR(128) COMMENT '制造商',
    protocol_id VARCHAR(64) COMMENT '协议ID',
    product_id VARCHAR(64) COMMENT '产品ID',
    description TEXT COMMENT '设备描述',
    location VARCHAR(255) COMMENT '设备位置',
    tags JSON COMMENT '设备标签（JSON格式）',
    extension_info JSON COMMENT '扩展信息（JSON格式）',
    status VARCHAR(32) DEFAULT 'UNREGISTERED' COMMENT '设备状态',
    last_online_time DATETIME COMMENT '最后上线时间',
    last_offline_time DATETIME COMMENT '最后下线时间',
    connection_address VARCHAR(128) COMMENT '连接地址',
    connection_port INT COMMENT '连接端口',
    protocol_type VARCHAR(64) COMMENT '协议类型',
    state_extension_info JSON COMMENT '状态扩展信息（JSON格式）',
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_device_type (device_type),
    INDEX idx_protocol_id (protocol_id),
    INDEX idx_status (status),
    INDEX idx_created_time (created_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='设备表';

-- 设备属性表
CREATE TABLE IF NOT EXISTS device_property (
    id VARCHAR(64) PRIMARY KEY COMMENT '属性ID',
    device_id VARCHAR(64) NOT NULL COMMENT '设备ID',
    property_name VARCHAR(128) NOT NULL COMMENT '属性名称',
    property_value TEXT COMMENT '属性值',
    property_type VARCHAR(32) COMMENT '属性类型',
    unit VARCHAR(32) COMMENT '单位',
    reported_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '上报时间',
    description VARCHAR(255) COMMENT '描述',
    extension_info JSON COMMENT '扩展信息（JSON格式）',
    INDEX idx_device_id (device_id),
    INDEX idx_property_name (property_name),
    INDEX idx_reported_time (reported_time),
    FOREIGN KEY (device_id) REFERENCES device(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='设备属性表';

-- 协议表
CREATE TABLE IF NOT EXISTS protocol (
    id VARCHAR(64) PRIMARY KEY COMMENT '协议ID',
    protocol_name VARCHAR(128) NOT NULL COMMENT '协议名称',
    protocol_type VARCHAR(64) NOT NULL COMMENT '协议类型',
    protocol_version VARCHAR(32) COMMENT '协议版本',
    description TEXT COMMENT '协议描述',
    configuration JSON COMMENT '协议配置（JSON格式）',
    status VARCHAR(32) DEFAULT 'ENABLED' COMMENT '状态',
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_protocol_type (protocol_type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='协议表';

-- 物联网卡流量表
CREATE TABLE IF NOT EXISTS card_flow (
    id VARCHAR(64) PRIMARY KEY COMMENT '卡ID',
    iccid VARCHAR(32) NOT NULL UNIQUE COMMENT 'ICCID',
    card_number VARCHAR(32) COMMENT '卡号',
    operator VARCHAR(32) COMMENT '运营商',
    total_flow BIGINT DEFAULT 0 COMMENT '总流量（字节）',
    used_flow BIGINT DEFAULT 0 COMMENT '已使用流量（字节）',
    remaining_flow BIGINT DEFAULT 0 COMMENT '剩余流量（字节）',
    status VARCHAR(32) DEFAULT 'NORMAL' COMMENT '状态',
    alert_threshold DECIMAL(3,2) DEFAULT 0.80 COMMENT '告警阈值',
    last_sync_time DATETIME COMMENT '最后同步时间',
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_iccid (iccid),
    INDEX idx_status (status),
    INDEX idx_operator (operator)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='物联网卡流量表';

-- 流量历史记录表
CREATE TABLE IF NOT EXISTS card_flow_history (
    id VARCHAR(64) PRIMARY KEY COMMENT '记录ID',
    card_id VARCHAR(64) NOT NULL COMMENT '卡ID',
    iccid VARCHAR(32) NOT NULL COMMENT 'ICCID',
    used_flow BIGINT NOT NULL COMMENT '使用流量（字节）',
    record_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '记录时间',
    source VARCHAR(32) COMMENT '数据来源',
    remark VARCHAR(255) COMMENT '备注',
    INDEX idx_card_id (card_id),
    INDEX idx_iccid (iccid),
    INDEX idx_record_time (record_time),
    FOREIGN KEY (card_id) REFERENCES card_flow(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='流量历史记录表';

-- 流量告警记录表
CREATE TABLE IF NOT EXISTS card_flow_alert (
    id VARCHAR(64) PRIMARY KEY COMMENT '告警ID',
    card_id VARCHAR(64) NOT NULL COMMENT '卡ID',
    iccid VARCHAR(32) NOT NULL COMMENT 'ICCID',
    alert_type VARCHAR(32) NOT NULL COMMENT '告警类型',
    alert_message TEXT COMMENT '告警消息',
    threshold_value DECIMAL(3,2) COMMENT '阈值',
    current_value DECIMAL(3,2) COMMENT '当前值',
    status VARCHAR(32) DEFAULT 'ACTIVE' COMMENT '状态',
    alert_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '告警时间',
    resolved_time DATETIME COMMENT '解决时间',
    INDEX idx_card_id (card_id),
    INDEX idx_iccid (iccid),
    INDEX idx_alert_type (alert_type),
    INDEX idx_status (status),
    INDEX idx_alert_time (alert_time),
    FOREIGN KEY (card_id) REFERENCES card_flow(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='流量告警记录表';

-- 插入默认协议数据
INSERT IGNORE INTO protocol (id, protocol_name, protocol_type, protocol_version, description, configuration, status) VALUES
('mqtt-protocol', 'MQTT协议', 'MQTT', '3.1.1', 'MQTT物联网协议', '{"host":"localhost","port":1883,"qos":1}', 'ENABLED'),
('tcp-protocol', 'TCP协议', 'TCP', '1.0', 'TCP传输协议', '{"port":8080,"maxConnections":1000}', 'ENABLED'),
('http-protocol', 'HTTP协议', 'HTTP', '1.1', 'HTTP传输协议', '{"port":8081,"contextPath":"/api"}', 'ENABLED'),
('coap-protocol', 'CoAP协议', 'CoAP', '1.0', 'CoAP物联网协议', '{"port":5683,"secure":false}', 'ENABLED'),
('modbus-protocol', 'Modbus协议', 'MODBUS', '1.0', 'Modbus工业协议', '{"slaveId":1,"timeout":5000}', 'ENABLED'),
('opcua-protocol', 'OPC UA协议', 'OPC_UA', '1.04', 'OPC UA工业协议', '{"endpoint":"opc.tcp://localhost:4840"}', 'ENABLED');

-- 插入示例设备数据
INSERT IGNORE INTO device (id, device_name, device_type, device_model, manufacturer, protocol_id, status) VALUES
('device-001', '温度传感器001', 'TEMPERATURE_SENSOR', 'TS-001', '华为', 'mqtt-protocol', 'REGISTERED'),
('device-002', '湿度传感器001', 'HUMIDITY_SENSOR', 'HS-001', '中兴', 'mqtt-protocol', 'ONLINE'),
('device-003', '智能电表001', 'SMART_METER', 'SM-001', '格力', 'modbus-protocol', 'OFFLINE');

-- 插入示例物联网卡数据
INSERT IGNORE INTO card_flow (id, iccid, card_number, operator, total_flow, used_flow, remaining_flow, status) VALUES
('card-001', '89860000112233445566', '106480000011223344', '中国移动', 1073741824, 536870912, 536870912, 'NORMAL'),
('card-002', '89860100112233445577', '106490000011223344', '中国联通', 536870912, 268435456, 268435456, 'WARNING'),
('card-003', '89860300112233445588', '106470000011223344', '中国电信', 268435456, 201326592, 67108864, 'EXHAUSTED');

COMMIT;