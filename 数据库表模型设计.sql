-- =====================================================
-- 物联网平台数据库表模型设计
-- 数据库：PostgreSQL
-- 版本：v1.0
-- 创建日期：2025-01-27
-- =====================================================

-- =====================================================
-- 1. 设备管理相关表
-- =====================================================

-- 1.1 设备信息表
CREATE TABLE iot_device (
    id VARCHAR(64) PRIMARY KEY,
    device_code VARCHAR(128) UNIQUE NOT NULL COMMENT '设备编码',
    device_name VARCHAR(128) NOT NULL COMMENT '设备名称',
    product_id VARCHAR(64) COMMENT '产品ID',
    protocol_id VARCHAR(64) NOT NULL COMMENT '协议ID',
    gateway_id VARCHAR(64) COMMENT '网关ID',
    transport VARCHAR(32) NOT NULL COMMENT '传输协议：TCP/UDP/HTTP/MQTT/CoAP',
    device_type VARCHAR(32) COMMENT '设备类型',
    manufacturer VARCHAR(128) COMMENT '制造商',
    model VARCHAR(128) COMMENT '设备型号',
    firmware_version VARCHAR(64) COMMENT '固件版本',
    device_state VARCHAR(16) DEFAULT 'offline' COMMENT '设备状态：online/offline/unknown',
    online_time BIGINT COMMENT '上线时间',
    offline_time BIGINT COMMENT '下线时间',
    last_active_time BIGINT COMMENT '最后活跃时间',
    ip_address VARCHAR(64) COMMENT 'IP地址',
    port INT COMMENT '端口号',
    configuration TEXT COMMENT '设备配置（JSON）',
    metadata TEXT COMMENT '设备元数据（JSON）',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识：0未删除，1已删除'
);

CREATE INDEX idx_device_code ON iot_device(device_code);
CREATE INDEX idx_device_product_id ON iot_device(product_id);
CREATE INDEX idx_device_protocol_id ON iot_device(protocol_id);
CREATE INDEX idx_device_gateway_id ON iot_device(gateway_id);
CREATE INDEX idx_device_state ON iot_device(device_state);
CREATE INDEX idx_device_online_time ON iot_device(online_time);

-- 1.2 产品信息表
CREATE TABLE iot_product (
    id VARCHAR(64) PRIMARY KEY,
    product_code VARCHAR(128) UNIQUE NOT NULL COMMENT '产品编码',
    product_name VARCHAR(128) NOT NULL COMMENT '产品名称',
    category VARCHAR(64) COMMENT '产品分类',
    protocol_id VARCHAR(64) NOT NULL COMMENT '协议ID',
    transport VARCHAR(32) NOT NULL COMMENT '传输协议',
    message_format VARCHAR(32) COMMENT '消息格式：JSON/BINARY/CUSTOM',
    metadata TEXT COMMENT '产品元数据（JSON）',
    description TEXT COMMENT '描述',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_product_code ON iot_product(product_code);
CREATE INDEX idx_product_protocol_id ON iot_product(protocol_id);

-- 1.3 设备属性表（物模型）
CREATE TABLE iot_device_property (
    id VARCHAR(64) PRIMARY KEY,
    product_id VARCHAR(64) NOT NULL COMMENT '产品ID',
    property_code VARCHAR(64) NOT NULL COMMENT '属性编码',
    property_name VARCHAR(128) NOT NULL COMMENT '属性名称',
    data_type VARCHAR(32) NOT NULL COMMENT '数据类型：int/float/string/bool/object/array',
    unit VARCHAR(32) COMMENT '单位',
    min_value DECIMAL(10,2) COMMENT '最小值',
    max_value DECIMAL(10,2) COMMENT '最大值',
    default_value TEXT COMMENT '默认值',
    access_mode VARCHAR(16) COMMENT '访问模式：r只读，w只写，rw读写',
    description TEXT COMMENT '描述',
    sort_order INT DEFAULT 0 COMMENT '排序',
    create_time BIGINT NOT NULL,
    update_time BIGINT,
    deleted TINYINT DEFAULT 0
);

CREATE INDEX idx_property_product_id ON iot_device_property(product_id);
CREATE INDEX idx_property_code ON iot_device_property(property_code);

-- 1.4 设备会话表
CREATE TABLE iot_device_session (
    id VARCHAR(64) PRIMARY KEY,
    device_id VARCHAR(64) NOT NULL COMMENT '设备ID',
    gateway_id VARCHAR(64) NOT NULL COMMENT '网关ID',
    session_id VARCHAR(128) UNIQUE NOT NULL COMMENT '会话ID',
    transport VARCHAR(32) NOT NULL COMMENT '传输协议',
    connection_id VARCHAR(128) COMMENT '连接ID',
    client_id VARCHAR(128) COMMENT '客户端ID（MQTT）',
    ip_address VARCHAR(64) COMMENT 'IP地址',
    port INT COMMENT '端口号',
    state VARCHAR(16) DEFAULT 'active' COMMENT '会话状态：active/inactive',
    connect_time BIGINT NOT NULL COMMENT '连接时间',
    last_active_time BIGINT COMMENT '最后活跃时间',
    disconnect_time BIGINT COMMENT '断开时间',
    keep_alive INT COMMENT '保活时间（秒）',
    metadata TEXT COMMENT '会话元数据（JSON）'
);

CREATE INDEX idx_session_device_id ON iot_device_session(device_id);
CREATE INDEX idx_session_gateway_id ON iot_device_session(gateway_id);
CREATE INDEX idx_session_state ON iot_device_session(state);
CREATE INDEX idx_session_connect_time ON iot_device_session(connect_time);

-- =====================================================
-- 2. 网关管理相关表
-- =====================================================

-- 2.1 设备网关表
CREATE TABLE iot_device_gateway (
    id VARCHAR(64) PRIMARY KEY,
    gateway_code VARCHAR(128) UNIQUE NOT NULL COMMENT '网关编码',
    gateway_name VARCHAR(128) NOT NULL COMMENT '网关名称',
    provider VARCHAR(64) NOT NULL COMMENT '网关提供者：tcp-server-gateway/udp-server-gateway/http-server-gateway/mqtt-server-gateway/mqtt-client-gateway',
    channel VARCHAR(64) NOT NULL COMMENT '接入通道：network/modbus',
    channel_id VARCHAR(64) COMMENT '通道ID',
    protocol_id VARCHAR(64) NOT NULL COMMENT '协议ID',
    transport VARCHAR(32) NOT NULL COMMENT '传输协议：TCP/UDP/HTTP/MQTT/CoAP',
    state VARCHAR(16) DEFAULT 'disabled' COMMENT '网关状态：enabled/disabled/started/stopped',
    configuration TEXT COMMENT '网关配置（JSON）',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    start_time BIGINT COMMENT '启动时间',
    stop_time BIGINT COMMENT '停止时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_gateway_code ON iot_device_gateway(gateway_code);
CREATE INDEX idx_gateway_provider ON iot_device_gateway(provider);
CREATE INDEX idx_gateway_protocol_id ON iot_device_gateway(protocol_id);
CREATE INDEX idx_gateway_state ON iot_device_gateway(state);

-- 2.2 网络组件表
CREATE TABLE iot_network_component (
    id VARCHAR(64) PRIMARY KEY,
    component_code VARCHAR(128) UNIQUE NOT NULL COMMENT '组件编码',
    component_name VARCHAR(128) NOT NULL COMMENT '组件名称',
    network_type VARCHAR(32) NOT NULL COMMENT '网络类型：tcp-server/tcp-client/udp-server/udp-client/http-server/http-client/mqtt-server/mqtt-client',
    configuration TEXT COMMENT '网络配置（JSON）',
    state VARCHAR(16) DEFAULT 'disabled' COMMENT '状态：enabled/disabled',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_network_component_code ON iot_network_component(component_code);
CREATE INDEX idx_network_component_type ON iot_network_component(network_type);

-- =====================================================
-- 3. 协议管理相关表
-- =====================================================

-- 3.1 协议支持表
CREATE TABLE iot_protocol_support (
    id VARCHAR(64) PRIMARY KEY,
    protocol_code VARCHAR(128) UNIQUE NOT NULL COMMENT '协议编码',
    protocol_name VARCHAR(128) NOT NULL COMMENT '协议名称',
    protocol_type VARCHAR(64) NOT NULL COMMENT '协议类型：modbus/opcua/custom',
    provider VARCHAR(64) COMMENT '提供者：jar/spring',
    jar_url VARCHAR(512) COMMENT 'JAR包地址',
    jar_version VARCHAR(32) COMMENT 'JAR版本',
    class_name VARCHAR(256) COMMENT '协议类名',
    supported_transport TEXT COMMENT '支持的传输协议（JSON数组）',
    configuration TEXT COMMENT '协议配置（JSON）',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_protocol_code ON iot_protocol_support(protocol_code);
CREATE INDEX idx_protocol_type ON iot_protocol_support(protocol_type);
CREATE INDEX idx_protocol_state ON iot_protocol_support(state);

-- 3.2 协议适配器表
CREATE TABLE iot_protocol_adapter (
    id VARCHAR(64) PRIMARY KEY,
    adapter_code VARCHAR(128) UNIQUE NOT NULL COMMENT '适配器编码',
    adapter_name VARCHAR(128) NOT NULL COMMENT '适配器名称',
    protocol_id VARCHAR(64) NOT NULL COMMENT '协议ID',
    adapter_type VARCHAR(32) NOT NULL COMMENT '适配器类型：encoder/decoder/converter',
    message_format VARCHAR(32) COMMENT '消息格式：JSON/BINARY/CUSTOM',
    configuration TEXT COMMENT '适配器配置（JSON）',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_adapter_code ON iot_protocol_adapter(adapter_code);
CREATE INDEX idx_adapter_protocol_id ON iot_protocol_adapter(protocol_id);

-- =====================================================
-- 4. MQTT统一接入相关表
-- =====================================================

-- 4.1 MQTT连接器表
CREATE TABLE iot_mqtt_connector (
    id VARCHAR(64) PRIMARY KEY,
    connector_code VARCHAR(128) UNIQUE NOT NULL COMMENT '连接器编码',
    connector_name VARCHAR(128) NOT NULL COMMENT '连接器名称',
    connector_type VARCHAR(32) NOT NULL COMMENT '连接器类型：server/client',
    broker_url VARCHAR(256) NOT NULL COMMENT 'Broker地址',
    client_id VARCHAR(128) COMMENT '客户端ID',
    username VARCHAR(128) COMMENT '用户名',
    password VARCHAR(256) COMMENT '密码（加密）',
    keep_alive INT DEFAULT 60 COMMENT '保活时间（秒）',
    clean_session TINYINT DEFAULT 1 COMMENT '清理会话：1是，0否',
    auto_reconnect TINYINT DEFAULT 1 COMMENT '自动重连：1是，0否',
    connection_timeout INT DEFAULT 30 COMMENT '连接超时（秒）',
    qos INT DEFAULT 1 COMMENT '默认QoS：0/1/2',
    configuration TEXT COMMENT '连接器配置（JSON）',
    state VARCHAR(16) DEFAULT 'disabled' COMMENT '状态：enabled/disabled/connected/disconnected',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    connect_time BIGINT COMMENT '连接时间',
    disconnect_time BIGINT COMMENT '断开时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_mqtt_connector_code ON iot_mqtt_connector(connector_code);
CREATE INDEX idx_mqtt_connector_type ON iot_mqtt_connector(connector_type);
CREATE INDEX idx_mqtt_connector_state ON iot_mqtt_connector(state);

-- 4.2 MQTT主题订阅表
CREATE TABLE iot_mqtt_subscription (
    id VARCHAR(64) PRIMARY KEY,
    connector_id VARCHAR(64) NOT NULL COMMENT '连接器ID',
    topic VARCHAR(512) NOT NULL COMMENT '主题',
    qos INT DEFAULT 1 COMMENT 'QoS：0/1/2',
    subscription_type VARCHAR(32) DEFAULT 'normal' COMMENT '订阅类型：normal/shared',
    share_name VARCHAR(128) COMMENT '共享订阅组名',
    state VARCHAR(16) DEFAULT 'active' COMMENT '状态：active/inactive',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_subscription_connector_id ON iot_mqtt_subscription(connector_id);
CREATE INDEX idx_subscription_topic ON iot_mqtt_subscription(topic);
CREATE INDEX idx_subscription_state ON iot_mqtt_subscription(state);

-- 4.3 MQTT消息路由表
CREATE TABLE iot_mqtt_route (
    id VARCHAR(64) PRIMARY KEY,
    route_code VARCHAR(128) UNIQUE NOT NULL COMMENT '路由编码',
    route_name VARCHAR(128) NOT NULL COMMENT '路由名称',
    source_topic VARCHAR(512) NOT NULL COMMENT '源主题',
    target_topic VARCHAR(512) NOT NULL COMMENT '目标主题',
    route_type VARCHAR(32) NOT NULL COMMENT '路由类型：device-up/device-down/system',
    device_id VARCHAR(64) COMMENT '设备ID（设备路由）',
    protocol_id VARCHAR(64) COMMENT '协议ID',
    message_filter TEXT COMMENT '消息过滤条件（JSON）',
    qos INT DEFAULT 1 COMMENT 'QoS',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_route_code ON iot_mqtt_route(route_code);
CREATE INDEX idx_route_source_topic ON iot_mqtt_route(source_topic);
CREATE INDEX idx_route_target_topic ON iot_mqtt_route(target_topic);
CREATE INDEX idx_route_device_id ON iot_mqtt_route(device_id);
CREATE INDEX idx_route_type ON iot_mqtt_route(route_type);

-- =====================================================
-- 5. 物联网卡管理相关表
-- =====================================================

-- 5.1 物联网卡信息表
CREATE TABLE iot_card (
    id VARCHAR(64) PRIMARY KEY,
    iccid VARCHAR(32) UNIQUE NOT NULL COMMENT 'ICCID',
    imsi VARCHAR(32) COMMENT 'IMSI',
    msisdn VARCHAR(32) COMMENT '手机号',
    operator VARCHAR(16) NOT NULL COMMENT '运营商：CHINA_MOBILE/CHINA_TELECOM/CHINA_UNICOM/THIRD_PARTY',
    card_type VARCHAR(32) COMMENT '卡类型：2G/3G/4G/5G/NB-IoT',
    total_flow DECIMAL(10,2) DEFAULT 0 COMMENT '总流量（MB）',
    used_flow DECIMAL(10,2) DEFAULT 0 COMMENT '已用流量（MB）',
    remaining_flow DECIMAL(10,2) DEFAULT 0 COMMENT '剩余流量（MB）',
    flow_unit VARCHAR(8) DEFAULT 'MB' COMMENT '流量单位：MB/GB',
    card_status VARCHAR(16) DEFAULT 'active' COMMENT '卡状态：active/inactive/suspended/expired',
    activation_time BIGINT COMMENT '激活时间',
    expiry_time BIGINT COMMENT '到期时间',
    device_id VARCHAR(64) COMMENT '关联设备ID',
    customer_id VARCHAR(64) COMMENT '客户ID',
    package_id VARCHAR(64) COMMENT '套餐ID',
    configuration TEXT COMMENT '卡配置（JSON）',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    last_sync_time BIGINT COMMENT '最后同步时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_card_iccid ON iot_card(iccid);
CREATE INDEX idx_card_imsi ON iot_card(imsi);
CREATE INDEX idx_card_operator ON iot_card(operator);
CREATE INDEX idx_card_device_id ON iot_card(device_id);
CREATE INDEX idx_card_status ON iot_card(card_status);

-- 5.2 物联网卡流量历史表
CREATE TABLE iot_card_flow_history (
    id VARCHAR(64) PRIMARY KEY,
    iccid VARCHAR(32) NOT NULL COMMENT 'ICCID',
    used_flow DECIMAL(10,2) NOT NULL COMMENT '已用流量（MB）',
    remaining_flow DECIMAL(10,2) COMMENT '剩余流量（MB）',
    flow_change DECIMAL(10,2) COMMENT '流量变化（MB）',
    sync_source VARCHAR(32) COMMENT '同步来源：API/MANUAL',
    sync_time BIGINT NOT NULL COMMENT '同步时间',
    sync_status VARCHAR(16) DEFAULT 'success' COMMENT '同步状态：success/failed',
    error_message TEXT COMMENT '错误信息',
    create_time BIGINT NOT NULL COMMENT '创建时间'
);

CREATE INDEX idx_flow_history_iccid ON iot_card_flow_history(iccid);
CREATE INDEX idx_flow_history_sync_time ON iot_card_flow_history(sync_time);
CREATE INDEX idx_flow_history_iccid_time ON iot_card_flow_history(iccid, sync_time);

-- 5.3 物联网卡流量统计表（按日）
CREATE TABLE iot_card_flow_daily (
    id VARCHAR(64) PRIMARY KEY,
    iccid VARCHAR(32) NOT NULL COMMENT 'ICCID',
    stat_date DATE NOT NULL COMMENT '统计日期',
    used_flow DECIMAL(10,2) DEFAULT 0 COMMENT '当日使用流量（MB）',
    remaining_flow DECIMAL(10,2) DEFAULT 0 COMMENT '当日剩余流量（MB）',
    peak_flow DECIMAL(10,2) COMMENT '峰值流量（MB）',
    avg_flow DECIMAL(10,2) COMMENT '平均流量（MB）',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT COMMENT '更新时间',
    UNIQUE KEY uk_iccid_date (iccid, stat_date)
);

CREATE INDEX idx_flow_daily_iccid ON iot_card_flow_daily(iccid);
CREATE INDEX idx_flow_daily_date ON iot_card_flow_daily(stat_date);
CREATE INDEX idx_flow_daily_iccid_date ON iot_card_flow_daily(iccid, stat_date);

-- 5.4 物联网卡流量告警表
CREATE TABLE iot_card_flow_alert (
    id VARCHAR(64) PRIMARY KEY,
    iccid VARCHAR(32) NOT NULL COMMENT 'ICCID',
    alert_type VARCHAR(32) NOT NULL COMMENT '告警类型：flow_threshold/flow_exceeded/flow_abnormal',
    alert_level VARCHAR(16) DEFAULT 'warning' COMMENT '告警级别：info/warning/error/critical',
    threshold_value DECIMAL(10,2) COMMENT '阈值',
    current_value DECIMAL(10,2) COMMENT '当前值',
    alert_message TEXT COMMENT '告警消息',
    alert_status VARCHAR(16) DEFAULT 'active' COMMENT '告警状态：active/resolved/ignored',
    alert_time BIGINT NOT NULL COMMENT '告警时间',
    resolve_time BIGINT COMMENT '解决时间',
    resolve_message TEXT COMMENT '解决说明',
    create_time BIGINT NOT NULL COMMENT '创建时间'
);

CREATE INDEX idx_flow_alert_iccid ON iot_card_flow_alert(iccid);
CREATE INDEX idx_flow_alert_type ON iot_card_flow_alert(alert_type);
CREATE INDEX idx_flow_alert_status ON iot_card_flow_alert(alert_status);
CREATE INDEX idx_flow_alert_time ON iot_card_flow_alert(alert_time);

-- 5.5 物联网卡运营商通道表
CREATE TABLE iot_card_operator_channel (
    id VARCHAR(64) PRIMARY KEY,
    channel_code VARCHAR(128) UNIQUE NOT NULL COMMENT '通道编码',
    channel_name VARCHAR(128) NOT NULL COMMENT '通道名称',
    operator VARCHAR(16) NOT NULL COMMENT '运营商',
    api_url VARCHAR(512) NOT NULL COMMENT 'API地址',
    api_key VARCHAR(256) COMMENT 'API密钥',
    api_secret VARCHAR(256) COMMENT 'API密钥（加密）',
    sync_enabled TINYINT DEFAULT 1 COMMENT '是否启用同步：1是，0否',
    sync_interval INT DEFAULT 3600 COMMENT '同步间隔（秒）',
    configuration TEXT COMMENT '通道配置（JSON）',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_operator_channel_code ON iot_card_operator_channel(channel_code);
CREATE INDEX idx_operator_channel_operator ON iot_card_operator_channel(operator);

-- =====================================================
-- 6. 消息管理相关表
-- =====================================================

-- 6.1 设备消息表（上行）
CREATE TABLE iot_device_message_up (
    id VARCHAR(64) PRIMARY KEY,
    device_id VARCHAR(64) NOT NULL COMMENT '设备ID',
    message_id VARCHAR(128) COMMENT '消息ID',
    message_type VARCHAR(32) NOT NULL COMMENT '消息类型：property/report/event/alarm',
    topic VARCHAR(512) COMMENT 'MQTT主题',
    payload TEXT COMMENT '消息内容（JSON）',
    payload_type VARCHAR(16) DEFAULT 'JSON' COMMENT '内容类型：JSON/BINARY',
    qos INT DEFAULT 1 COMMENT 'QoS',
    protocol_id VARCHAR(64) COMMENT '协议ID',
    gateway_id VARCHAR(64) COMMENT '网关ID',
    session_id VARCHAR(128) COMMENT '会话ID',
    timestamp BIGINT NOT NULL COMMENT '消息时间戳',
    create_time BIGINT NOT NULL COMMENT '创建时间'
);

CREATE INDEX idx_message_up_device_id ON iot_device_message_up(device_id);
CREATE INDEX idx_message_up_message_type ON iot_device_message_up(message_type);
CREATE INDEX idx_message_up_timestamp ON iot_device_message_up(timestamp);
CREATE INDEX idx_message_up_device_time ON iot_device_message_up(device_id, timestamp);

-- 6.2 设备消息表（下行）
CREATE TABLE iot_device_message_down (
    id VARCHAR(64) PRIMARY KEY,
    device_id VARCHAR(64) NOT NULL COMMENT '设备ID',
    message_id VARCHAR(128) COMMENT '消息ID',
    command_id VARCHAR(128) COMMENT '命令ID',
    message_type VARCHAR(32) NOT NULL COMMENT '消息类型：property/setting/command',
    topic VARCHAR(512) COMMENT 'MQTT主题',
    payload TEXT COMMENT '消息内容（JSON）',
    payload_type VARCHAR(16) DEFAULT 'JSON' COMMENT '内容类型：JSON/BINARY',
    qos INT DEFAULT 1 COMMENT 'QoS',
    protocol_id VARCHAR(64) COMMENT '协议ID',
    gateway_id VARCHAR(64) COMMENT '网关ID',
    send_status VARCHAR(16) DEFAULT 'pending' COMMENT '发送状态：pending/sent/delivered/failed',
    send_time BIGINT COMMENT '发送时间',
    deliver_time BIGINT COMMENT '送达时间',
    error_message TEXT COMMENT '错误信息',
    timestamp BIGINT NOT NULL COMMENT '消息时间戳',
    create_time BIGINT NOT NULL COMMENT '创建时间'
);

CREATE INDEX idx_message_down_device_id ON iot_device_message_down(device_id);
CREATE INDEX idx_message_down_command_id ON iot_device_message_down(command_id);
CREATE INDEX idx_message_down_send_status ON iot_device_message_down(send_status);
CREATE INDEX idx_message_down_timestamp ON iot_device_message_down(timestamp);

-- 6.3 统一消息表（MQTT）
CREATE TABLE iot_unified_message (
    id VARCHAR(64) PRIMARY KEY,
    message_id VARCHAR(128) UNIQUE NOT NULL COMMENT '消息ID',
    device_id VARCHAR(64) NOT NULL COMMENT '设备ID',
    direction VARCHAR(16) NOT NULL COMMENT '方向：up/down',
    message_type VARCHAR(32) NOT NULL COMMENT '消息类型',
    topic VARCHAR(512) COMMENT 'MQTT主题',
    payload TEXT COMMENT '消息内容（JSON）',
    qos INT DEFAULT 1 COMMENT 'QoS',
    protocol_id VARCHAR(64) COMMENT '协议ID',
    gateway_id VARCHAR(64) COMMENT '网关ID',
    timestamp BIGINT NOT NULL COMMENT '消息时间戳',
    create_time BIGINT NOT NULL COMMENT '创建时间'
);

CREATE INDEX idx_unified_message_id ON iot_unified_message(message_id);
CREATE INDEX idx_unified_message_device_id ON iot_unified_message(device_id);
CREATE INDEX idx_unified_message_direction ON iot_unified_message(direction);
CREATE INDEX idx_unified_message_timestamp ON iot_unified_message(timestamp);

-- =====================================================
-- 7. 配置管理相关表
-- =====================================================

-- 7.1 系统配置表
CREATE TABLE iot_system_config (
    id VARCHAR(64) PRIMARY KEY,
    config_key VARCHAR(128) UNIQUE NOT NULL COMMENT '配置键',
    config_value TEXT COMMENT '配置值',
    config_type VARCHAR(32) DEFAULT 'string' COMMENT '配置类型：string/number/boolean/json',
    config_group VARCHAR(64) COMMENT '配置分组',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间'
);

CREATE INDEX idx_config_key ON iot_system_config(config_key);
CREATE INDEX idx_config_group ON iot_system_config(config_group);

-- =====================================================
-- 8. 日志管理相关表
-- =====================================================

-- 8.1 操作日志表
CREATE TABLE iot_operation_log (
    id VARCHAR(64) PRIMARY KEY,
    user_id VARCHAR(64) COMMENT '用户ID',
    user_name VARCHAR(128) COMMENT '用户名称',
    operation_type VARCHAR(32) NOT NULL COMMENT '操作类型：create/update/delete/start/stop',
    resource_type VARCHAR(32) NOT NULL COMMENT '资源类型：device/gateway/protocol/mqtt/card',
    resource_id VARCHAR(64) COMMENT '资源ID',
    operation_desc TEXT COMMENT '操作描述',
    request_params TEXT COMMENT '请求参数（JSON）',
    response_result TEXT COMMENT '响应结果（JSON）',
    operation_status VARCHAR(16) DEFAULT 'success' COMMENT '操作状态：success/failed',
    error_message TEXT COMMENT '错误信息',
    ip_address VARCHAR(64) COMMENT 'IP地址',
    operation_time BIGINT NOT NULL COMMENT '操作时间'
);

CREATE INDEX idx_operation_log_user_id ON iot_operation_log(user_id);
CREATE INDEX idx_operation_log_resource_type ON iot_operation_log(resource_type);
CREATE INDEX idx_operation_log_resource_id ON iot_operation_log(resource_id);
CREATE INDEX idx_operation_log_operation_time ON iot_operation_log(operation_time);

-- 8.2 系统日志表
CREATE TABLE iot_system_log (
    id VARCHAR(64) PRIMARY KEY,
    log_level VARCHAR(16) NOT NULL COMMENT '日志级别：DEBUG/INFO/WARN/ERROR',
    log_type VARCHAR(32) NOT NULL COMMENT '日志类型：gateway/protocol/mqtt/device',
    module_name VARCHAR(64) COMMENT '模块名称',
    log_message TEXT NOT NULL COMMENT '日志消息',
    exception_stack TEXT COMMENT '异常堆栈',
    thread_name VARCHAR(128) COMMENT '线程名称',
    class_name VARCHAR(256) COMMENT '类名',
    method_name VARCHAR(128) COMMENT '方法名',
    line_number INT COMMENT '行号',
    ip_address VARCHAR(64) COMMENT 'IP地址',
    log_time BIGINT NOT NULL COMMENT '日志时间'
);

CREATE INDEX idx_system_log_level ON iot_system_log(log_level);
CREATE INDEX idx_system_log_type ON iot_system_log(log_type);
CREATE INDEX idx_system_log_time ON iot_system_log(log_time);

-- =====================================================
-- 9. 用户权限相关表（基础）
-- =====================================================

-- 9.1 用户表
CREATE TABLE iot_user (
    id VARCHAR(64) PRIMARY KEY,
    username VARCHAR(128) UNIQUE NOT NULL COMMENT '用户名',
    password VARCHAR(256) NOT NULL COMMENT '密码（加密）',
    nickname VARCHAR(128) COMMENT '昵称',
    email VARCHAR(128) COMMENT '邮箱',
    phone VARCHAR(32) COMMENT '手机号',
    avatar VARCHAR(512) COMMENT '头像',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    last_login_time BIGINT COMMENT '最后登录时间',
    last_login_ip VARCHAR(64) COMMENT '最后登录IP',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_user_username ON iot_user(username);
CREATE INDEX idx_user_state ON iot_user(state);

-- 9.2 角色表
CREATE TABLE iot_role (
    id VARCHAR(64) PRIMARY KEY,
    role_code VARCHAR(128) UNIQUE NOT NULL COMMENT '角色编码',
    role_name VARCHAR(128) NOT NULL COMMENT '角色名称',
    role_type VARCHAR(32) COMMENT '角色类型：admin/user/guest',
    description TEXT COMMENT '描述',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_role_code ON iot_role(role_code);

-- 9.3 用户角色关联表
CREATE TABLE iot_user_role (
    id VARCHAR(64) PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    role_id VARCHAR(64) NOT NULL COMMENT '角色ID',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    UNIQUE KEY uk_user_role (user_id, role_id)
);

CREATE INDEX idx_user_role_user_id ON iot_user_role(user_id);
CREATE INDEX idx_user_role_role_id ON iot_user_role(role_id);

-- =====================================================
-- 10. 数据字典表
-- =====================================================

-- 10.1 数据字典类型表
CREATE TABLE iot_dict_type (
    id VARCHAR(64) PRIMARY KEY,
    dict_type VARCHAR(64) UNIQUE NOT NULL COMMENT '字典类型',
    dict_name VARCHAR(128) NOT NULL COMMENT '字典名称',
    description TEXT COMMENT '描述',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_dict_type ON iot_dict_type(dict_type);

-- 10.2 数据字典值表
CREATE TABLE iot_dict_value (
    id VARCHAR(64) PRIMARY KEY,
    dict_type VARCHAR(64) NOT NULL COMMENT '字典类型',
    dict_code VARCHAR(64) NOT NULL COMMENT '字典编码',
    dict_value VARCHAR(128) NOT NULL COMMENT '字典值',
    dict_label VARCHAR(128) NOT NULL COMMENT '字典标签',
    sort_order INT DEFAULT 0 COMMENT '排序',
    description TEXT COMMENT '描述',
    state TINYINT DEFAULT 1 COMMENT '状态：1启用，0禁用',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识',
    UNIQUE KEY uk_dict_type_code (dict_type, dict_code)
);

CREATE INDEX idx_dict_value_type ON iot_dict_value(dict_type);
CREATE INDEX idx_dict_value_code ON iot_dict_value(dict_code);

-- =====================================================
-- 11. 监控管理相关表
-- =====================================================

-- 11.1 监控指标表
CREATE TABLE iot_metrics (
    id VARCHAR(64) PRIMARY KEY,
    metric_name VARCHAR(128) NOT NULL COMMENT '指标名称',
    metric_type VARCHAR(32) NOT NULL COMMENT '指标类型：counter/gauge/timer/histogram',
    metric_value DECIMAL(20,4) COMMENT '指标值',
    tags TEXT COMMENT '标签（JSON）',
    timestamp BIGINT NOT NULL COMMENT '时间戳',
    node_id VARCHAR(64) COMMENT '节点ID',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    INDEX idx_metric_name ON iot_metrics(metric_name),
    INDEX idx_timestamp ON iot_metrics(timestamp),
    INDEX idx_node_id ON iot_metrics(node_id),
    INDEX idx_metric_name_time ON iot_metrics(metric_name, timestamp)
);

-- 11.2 告警记录表
CREATE TABLE iot_alert (
    id VARCHAR(64) PRIMARY KEY,
    alert_name VARCHAR(128) NOT NULL COMMENT '告警名称',
    alert_rule_id VARCHAR(64) COMMENT '告警规则ID',
    alert_level VARCHAR(16) NOT NULL COMMENT '告警级别：info/warning/error/critical',
    alert_message TEXT COMMENT '告警消息',
    alert_source VARCHAR(64) COMMENT '告警来源：device/gateway/protocol/mqtt/system',
    resource_type VARCHAR(32) COMMENT '资源类型',
    resource_id VARCHAR(64) COMMENT '资源ID',
    alert_status VARCHAR(16) DEFAULT 'active' COMMENT '告警状态：active/resolved/ignored',
    alert_time BIGINT NOT NULL COMMENT '告警时间',
    resolve_time BIGINT COMMENT '解决时间',
    resolve_message TEXT COMMENT '解决说明',
    resolve_user_id VARCHAR(64) COMMENT '解决人ID',
    resolve_user_name VARCHAR(128) COMMENT '解决人名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    update_time BIGINT COMMENT '更新时间'
);

CREATE INDEX idx_alert_name ON iot_alert(alert_name);
CREATE INDEX idx_alert_level ON iot_alert(alert_level);
CREATE INDEX idx_alert_status ON iot_alert(alert_status);
CREATE INDEX idx_alert_time ON iot_alert(alert_time);
CREATE INDEX idx_alert_source ON iot_alert(alert_source);
CREATE INDEX idx_alert_resource ON iot_alert(resource_type, resource_id);

-- 11.3 告警规则表
CREATE TABLE iot_alert_rule (
    id VARCHAR(64) PRIMARY KEY,
    rule_code VARCHAR(128) UNIQUE NOT NULL COMMENT '规则编码',
    rule_name VARCHAR(128) NOT NULL COMMENT '规则名称',
    rule_type VARCHAR(32) NOT NULL COMMENT '规则类型：threshold/rate/trend',
    metric_name VARCHAR(128) NOT NULL COMMENT '监控指标名称',
    alert_condition TEXT NOT NULL COMMENT '告警条件（JSON）',
    alert_level VARCHAR(16) NOT NULL COMMENT '告警级别',
    alert_message_template TEXT COMMENT '告警消息模板',
    enabled TINYINT DEFAULT 1 COMMENT '是否启用：1是，0否',
    duration INT DEFAULT 0 COMMENT '持续时间（秒）',
    notification_channels TEXT COMMENT '通知渠道（JSON数组）',
    description TEXT COMMENT '描述',
    creator_id VARCHAR(64) COMMENT '创建者ID',
    creator_name VARCHAR(128) COMMENT '创建者名称',
    create_time BIGINT NOT NULL COMMENT '创建时间',
    modifier_id VARCHAR(64) COMMENT '修改者ID',
    modifier_name VARCHAR(128) COMMENT '修改者名称',
    update_time BIGINT COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标识'
);

CREATE INDEX idx_alert_rule_code ON iot_alert_rule(rule_code);
CREATE INDEX idx_alert_rule_enabled ON iot_alert_rule(enabled);

-- =====================================================
-- 表设计说明
-- =====================================================

-- 1. 所有表都包含以下通用字段：
--    - id: 主键，使用VARCHAR(64)，建议使用雪花算法生成
--    - create_time: 创建时间，BIGINT类型，存储时间戳（毫秒）
--    - update_time: 更新时间，BIGINT类型，存储时间戳（毫秒）
--    - creator_id/creator_name: 创建者信息
--    - modifier_id/modifier_name: 修改者信息
--    - deleted: 逻辑删除标识，TINYINT类型，0未删除，1已删除

-- 2. 索引设计原则：
--    - 主键自动创建索引
--    - 外键字段创建索引
--    - 查询频繁的字段创建索引
--    - 时间字段创建索引（用于时间范围查询）
--    - 组合索引用于多字段联合查询

-- 3. 字段类型说明：
--    - VARCHAR: 可变长度字符串
--    - TEXT: 长文本，用于存储JSON或大文本
--    - BIGINT: 大整数，用于存储时间戳
--    - DECIMAL: 精确小数，用于存储金额、流量等
--    - TINYINT: 小整数，用于存储状态标识

-- 4. 时间字段统一使用BIGINT类型存储时间戳（毫秒），便于跨时区处理

-- 5. JSON字段使用TEXT类型存储，应用层进行JSON序列化/反序列化

-- 6. 密码、密钥等敏感信息字段需要加密存储

-- 7. 对于高频写入的表（如消息表），建议：
--    - 定期归档历史数据
--    - 使用分区表（按时间分区）
--    - 考虑使用时序数据库（如InfluxDB）存储消息数据

-- 8. 对于物联网卡流量相关表，建议：
--    - 流量历史表按时间分区
--    - 定期清理过期数据
--    - 流量统计表可以按日/月汇总
