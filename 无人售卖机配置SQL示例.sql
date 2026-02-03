-- =====================================================
-- 无人售卖机配置SQL示例
-- 包含TCP、HTTP、MQTT三种协议的完整配置
-- 创建日期：2025-01-27
-- =====================================================

-- =====================================================
-- 网络组件配置（公共部分）
-- =====================================================

-- 创建TCP网络组件
INSERT INTO iot_network_component (
    id, component_code, component_name, network_type,
    configuration, state, description, create_time
) VALUES (
    'network_tcp_001',
    'NETWORK_TCP_VENDING',
    'TCP网络组件（无人售卖机）',
    'tcp-server',
    '{
        "host": "0.0.0.0",
        "port": 8888,
        "bossThreadCount": 1,
        "workerThreadCount": 8,
        "keepAlive": true,
        "reuseAddress": true,
        "tcpNoDelay": true,
        "soBacklog": 128,
        "maxConnections": 1000
    }',
    'enabled',
    'TCP网络组件，用于无人售卖机设备接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 创建HTTP网络组件
INSERT INTO iot_network_component (
    id, component_code, component_name, network_type,
    configuration, state, description, create_time
) VALUES (
    'network_http_001',
    'NETWORK_HTTP_VENDING',
    'HTTP网络组件（无人售卖机）',
    'http-server',
    '{
        "host": "0.0.0.0",
        "port": 8080,
        "contextPath": "/iot",
        "maxContentLength": 10485760,
        "enableCors": true,
        "corsOrigins": ["*"],
        "maxConnections": 500
    }',
    'enabled',
    'HTTP网络组件，用于无人售卖机设备接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 创建MQTT网络组件
INSERT INTO iot_network_component (
    id, component_code, component_name, network_type,
    configuration, state, description, create_time
) VALUES (
    'network_mqtt_001',
    'NETWORK_MQTT_VENDING',
    'MQTT网络组件（无人售卖机）',
    'mqtt-server',
    '{
        "brokerUrl": "tcp://mqtt.example.com:1883",
        "clientId": "iot-platform-server",
        "username": "admin",
        "password": "encrypted_password_here",
        "keepAlive": 60,
        "cleanSession": true,
        "autoReconnect": true,
        "connectionTimeout": 30,
        "maxInFlight": 100,
        "reconnectDelay": 5000
    }',
    'enabled',
    'MQTT网络组件，用于无人售卖机设备接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- =====================================================
-- 一、TCP协议配置（无人售卖机）
-- =====================================================

-- 1.1 创建TCP协议支持
INSERT INTO iot_protocol_support (
    id, protocol_code, protocol_name, protocol_type, 
    provider, supported_transport, configuration, 
    state, description, create_time
) VALUES (
    'protocol_tcp_vending_001',
    'TCP_VENDING_MACHINE',
    '无人售卖机TCP协议',
    'custom',
    'spring',
    '["TCP"]',
    '{
        "delimiter": "\\r\\n",
        "maxFrameLength": 1024,
        "timeout": 30000,
        "keepAlive": true,
        "heartbeatInterval": 60000,
        "heartbeatMessage": "PING",
        "heartbeatResponse": "PONG",
        "messageFormat": "JSON",
        "encoding": "UTF-8",
        "byteOrder": "BIG_ENDIAN"
    }',
    1,
    '无人售卖机TCP协议，使用JSON格式，换行符分隔',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 1.2 创建TCP协议解码器
INSERT INTO iot_protocol_adapter (
    id, adapter_code, adapter_name, protocol_id,
    adapter_type, message_format, configuration,
    state, description, create_time
) VALUES (
    'adapter_tcp_decoder_001',
    'TCP_VENDING_DECODER',
    'TCP协议解码器',
    'protocol_tcp_vending_001',
    'decoder',
    'JSON',
    '{
        "messageTypeMapping": {
            "01": "PROPERTY_REPORT",
            "02": "EVENT_REPORT",
            "03": "ALARM_REPORT",
            "04": "HEARTBEAT"
        },
        "dataMapping": {
            "temperature": "temperature",
            "inventory": "inventory",
            "doorStatus": "doorStatus",
            "paymentStatus": "paymentStatus",
            "faultStatus": "faultStatus",
            "location": "location"
        }
    }',
    1,
    'TCP协议消息解码器',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 1.3 创建TCP协议编码器
INSERT INTO iot_protocol_adapter (
    id, adapter_code, adapter_name, protocol_id,
    adapter_type, message_format, configuration,
    state, description, create_time
) VALUES (
    'adapter_tcp_encoder_001',
    'TCP_VENDING_ENCODER',
    'TCP协议编码器',
    'protocol_tcp_vending_001',
    'encoder',
    'JSON',
    '{
        "messageTypeMapping": {
            "PROPERTY_READ": "10",
            "PROPERTY_WRITE": "11",
            "COMMAND_EXECUTE": "12",
            "CONFIG_UPDATE": "13"
        }
    }',
    1,
    'TCP协议消息编码器',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 1.4 创建TCP产品
INSERT INTO iot_product (
    id, product_code, product_name, category,
    protocol_id, transport, message_format,
    metadata, description, state, create_time
) VALUES (
    'product_vending_tcp_001',
    'VENDING_MACHINE_TCP',
    '无人售卖机（TCP）',
    'VENDING_MACHINE',
    'protocol_tcp_vending_001',
    'TCP',
    'JSON',
    '{
        "manufacturer": "VendingTech",
        "model": "VT-2024",
        "version": "1.0.0"
    }',
    '无人售卖机产品，使用TCP协议通信',
    1,
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 1.5 创建TCP产品物模型（属性）
-- 温度属性
INSERT INTO iot_device_property (
    id, product_id, property_code, property_name,
    data_type, unit, min_value, max_value,
    default_value, access_mode, description, sort_order, create_time
) VALUES 
('prop_temp_tcp_001', 'product_vending_tcp_001', 'temperature', '温度', 'float', '℃', -20.0, 50.0, '25.0', 'r', '设备温度', 1, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_inventory_tcp_001', 'product_vending_tcp_001', 'inventory', '库存', 'object', NULL, NULL, NULL, '{}', 'r', '商品库存信息', 2, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_door_status_tcp_001', 'product_vending_tcp_001', 'doorStatus', '门状态', 'string', NULL, NULL, NULL, 'closed', 'r', '门状态：open/closed', 3, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_payment_status_tcp_001', 'product_vending_tcp_001', 'paymentStatus', '支付状态', 'string', NULL, NULL, NULL, 'idle', 'r', '支付状态', 4, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_fault_status_tcp_001', 'product_vending_tcp_001', 'faultStatus', '故障状态', 'string', NULL, NULL, NULL, 'normal', 'r', '故障状态', 5, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_location_tcp_001', 'product_vending_tcp_001', 'location', '位置', 'object', NULL, NULL, NULL, '{"latitude": 0, "longitude": 0}', 'r', '设备位置信息', 6, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_door_control_tcp_001', 'product_vending_tcp_001', 'doorControl', '开门控制', 'string', NULL, NULL, NULL, 'close', 'w', '开门控制：open/close', 7, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_restart_tcp_001', 'product_vending_tcp_001', 'restart', '重启', 'bool', NULL, NULL, NULL, 'false', 'w', '设备重启', 8, EXTRACT(EPOCH FROM NOW()) * 1000);

-- 1.6 创建TCP网关
INSERT INTO iot_device_gateway (
    id, gateway_code, gateway_name, provider,
    channel, channel_id, protocol_id, transport,
    state, configuration, description, create_time
) VALUES (
    'gateway_tcp_001',
    'TCP_GATEWAY_VENDING',
    'TCP网关（无人售卖机）',
    'tcp-server-gateway',
    'network',
    'network_tcp_001',
    'protocol_tcp_vending_001',
    'TCP',
    'enabled',
    '{
        "componentId": "network_tcp_001",
        "host": "0.0.0.0",
        "port": 8888,
        "bossThreadCount": 1,
        "workerThreadCount": 8,
        "keepAlive": true,
        "reuseAddress": true,
        "tcpNoDelay": true,
        "soBacklog": 128
    }',
    'TCP网关，监听8888端口，用于无人售卖机接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 1.7 创建TCP设备实例
INSERT INTO iot_device (
    id, device_code, device_name, product_id,
    protocol_id, gateway_id, transport,
    device_type, manufacturer, model,
    firmware_version, device_state,
    configuration, description, create_time
) VALUES (
    'device_vending_tcp_001',
    'VM_TCP_001',
    '无人售卖机-TCP-001',
    'product_vending_tcp_001',
    'protocol_tcp_vending_001',
    'gateway_tcp_001',
    'TCP',
    'VENDING_MACHINE',
    'VendingTech',
    'VT-2024',
    '1.0.0',
    'offline',
    '{
        "deviceKey": "VM_TCP_001",
        "deviceSecret": "secret123"
    }',
    '无人售卖机设备实例（TCP）',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- =====================================================
-- 二、HTTP协议配置（无人售卖机）
-- =====================================================

-- 2.1 创建HTTP协议支持
INSERT INTO iot_protocol_support (
    id, protocol_code, protocol_name, protocol_type,
    provider, supported_transport, configuration,
    state, description, create_time
) VALUES (
    'protocol_http_vending_001',
    'HTTP_VENDING_MACHINE',
    '无人售卖机HTTP协议',
    'custom',
    'spring',
    '["HTTP"]',
    '{
        "method": "POST",
        "contentType": "application/json",
        "charset": "UTF-8",
        "timeout": 30000,
        "retryTimes": 3,
        "messageFormat": "JSON"
    }',
    1,
    '无人售卖机HTTP协议，使用POST方法，JSON格式',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 2.2 创建HTTP协议解码器
INSERT INTO iot_protocol_adapter (
    id, adapter_code, adapter_name, protocol_id,
    adapter_type, message_format, configuration,
    state, description, create_time
) VALUES (
    'adapter_http_decoder_001',
    'HTTP_VENDING_DECODER',
    'HTTP协议解码器',
    'protocol_http_vending_001',
    'decoder',
    'JSON',
    '{
        "pathMapping": {
            "/device/report": "PROPERTY_REPORT",
            "/device/event": "EVENT_REPORT",
            "/device/alarm": "ALARM_REPORT",
            "/device/heartbeat": "HEARTBEAT"
        }
    }',
    1,
    'HTTP协议消息解码器',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 2.3 创建HTTP协议编码器
INSERT INTO iot_protocol_adapter (
    id, adapter_code, adapter_name, protocol_id,
    adapter_type, message_format, configuration,
    state, description, create_time
) VALUES (
    'adapter_http_encoder_001',
    'HTTP_VENDING_ENCODER',
    'HTTP协议编码器',
    'protocol_http_vending_001',
    'encoder',
    'JSON',
    '{
        "pathMapping": {
            "PROPERTY_READ": "/device/read",
            "PROPERTY_WRITE": "/device/write",
            "COMMAND_EXECUTE": "/device/command"
        }
    }',
    1,
    'HTTP协议消息编码器',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 2.4 创建HTTP产品
INSERT INTO iot_product (
    id, product_code, product_name, category,
    protocol_id, transport, message_format,
    metadata, description, state, create_time
) VALUES (
    'product_vending_http_001',
    'VENDING_MACHINE_HTTP',
    '无人售卖机（HTTP）',
    'VENDING_MACHINE',
    'protocol_http_vending_001',
    'HTTP',
    'JSON',
    '{
        "manufacturer": "VendingTech",
        "model": "VT-2024",
        "version": "1.0.0"
    }',
    '无人售卖机产品，使用HTTP协议通信',
    1,
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 2.5 创建HTTP产品物模型（与TCP相同）
INSERT INTO iot_device_property (
    id, product_id, property_code, property_name,
    data_type, unit, min_value, max_value,
    default_value, access_mode, description, sort_order, create_time
) VALUES 
('prop_temp_http_001', 'product_vending_http_001', 'temperature', '温度', 'float', '℃', -20.0, 50.0, '25.0', 'r', '设备温度', 1, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_inventory_http_001', 'product_vending_http_001', 'inventory', '库存', 'object', NULL, NULL, NULL, '{}', 'r', '商品库存信息', 2, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_door_status_http_001', 'product_vending_http_001', 'doorStatus', '门状态', 'string', NULL, NULL, NULL, 'closed', 'r', '门状态', 3, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_payment_status_http_001', 'product_vending_http_001', 'paymentStatus', '支付状态', 'string', NULL, NULL, NULL, 'idle', 'r', '支付状态', 4, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_fault_status_http_001', 'product_vending_http_001', 'faultStatus', '故障状态', 'string', NULL, NULL, NULL, 'normal', 'r', '故障状态', 5, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_location_http_001', 'product_vending_http_001', 'location', '位置', 'object', NULL, NULL, NULL, '{"latitude": 0, "longitude": 0}', 'r', '设备位置信息', 6, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_door_control_http_001', 'product_vending_http_001', 'doorControl', '开门控制', 'string', NULL, NULL, NULL, 'close', 'w', '开门控制', 7, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_restart_http_001', 'product_vending_http_001', 'restart', '重启', 'bool', NULL, NULL, NULL, 'false', 'w', '设备重启', 8, EXTRACT(EPOCH FROM NOW()) * 1000);

-- 2.6 创建HTTP网关
INSERT INTO iot_device_gateway (
    id, gateway_code, gateway_name, provider,
    channel, channel_id, protocol_id, transport,
    state, configuration, description, create_time
) VALUES (
    'gateway_http_001',
    'HTTP_GATEWAY_VENDING',
    'HTTP网关（无人售卖机）',
    'http-server-gateway',
    'network',
    'network_http_001',
    'protocol_http_vending_001',
    'HTTP',
    'enabled',
    '{
        "componentId": "network_http_001",
        "host": "0.0.0.0",
        "port": 8080,
        "contextPath": "/iot",
        "maxContentLength": 10485760,
        "enableCors": true,
        "corsOrigins": ["*"]
    }',
    'HTTP网关，监听8080端口，用于无人售卖机接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 2.7 创建HTTP设备实例
INSERT INTO iot_device (
    id, device_code, device_name, product_id,
    protocol_id, gateway_id, transport,
    device_type, manufacturer, model,
    firmware_version, device_state,
    configuration, description, create_time
) VALUES (
    'device_vending_http_001',
    'VM_HTTP_001',
    '无人售卖机-HTTP-001',
    'product_vending_http_001',
    'protocol_http_vending_001',
    'gateway_http_001',
    'HTTP',
    'VENDING_MACHINE',
    'VendingTech',
    'VT-2024',
    '1.0.0',
    'offline',
    '{
        "deviceKey": "VM_HTTP_001",
        "deviceSecret": "secret123",
        "apiBaseUrl": "https://api.vendingtech.com"
    }',
    '无人售卖机设备实例（HTTP）',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- =====================================================
-- 三、MQTT协议配置（无人售卖机）
-- =====================================================

-- 3.1 创建MQTT协议支持
INSERT INTO iot_protocol_support (
    id, protocol_code, protocol_name, protocol_type,
    provider, supported_transport, configuration,
    state, description, create_time
) VALUES (
    'protocol_mqtt_vending_001',
    'MQTT_VENDING_MACHINE',
    '无人售卖机MQTT协议',
    'custom',
    'spring',
    '["MQTT"]',
    '{
        "qos": 1,
        "retain": false,
        "cleanSession": true,
        "keepAlive": 60,
        "messageFormat": "JSON",
        "topicMapping": {
            "propertyReport": "device/{deviceId}/up/property",
            "eventReport": "device/{deviceId}/up/event",
            "alarmReport": "device/{deviceId}/up/alarm",
            "heartbeat": "device/{deviceId}/up/heartbeat"
        }
    }',
    1,
    '无人售卖机MQTT协议，使用JSON格式，QoS=1',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.2 创建MQTT协议解码器
INSERT INTO iot_protocol_adapter (
    id, adapter_code, adapter_name, protocol_id,
    adapter_type, message_format, configuration,
    state, description, create_time
) VALUES (
    'adapter_mqtt_decoder_001',
    'MQTT_VENDING_DECODER',
    'MQTT协议解码器',
    'protocol_mqtt_vending_001',
    'decoder',
    'JSON',
    '{
        "topicMapping": {
            "device/+/up/property": "PROPERTY_REPORT",
            "device/+/up/event": "EVENT_REPORT",
            "device/+/up/alarm": "ALARM_REPORT",
            "device/+/up/heartbeat": "HEARTBEAT"
        }
    }',
    1,
    'MQTT协议消息解码器',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.3 创建MQTT协议编码器
INSERT INTO iot_protocol_adapter (
    id, adapter_code, adapter_name, protocol_id,
    adapter_type, message_format, configuration,
    state, description, create_time
) VALUES (
    'adapter_mqtt_encoder_001',
    'MQTT_VENDING_ENCODER',
    'MQTT协议编码器',
    'protocol_mqtt_vending_001',
    'encoder',
    'JSON',
    '{
        "topicMapping": {
            "PROPERTY_READ": "device/{deviceId}/down/property/read",
            "PROPERTY_WRITE": "device/{deviceId}/down/property/write",
            "COMMAND_EXECUTE": "device/{deviceId}/down/command"
        },
        "qos": 1
    }',
    1,
    'MQTT协议消息编码器',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.4 创建MQTT产品
INSERT INTO iot_product (
    id, product_code, product_name, category,
    protocol_id, transport, message_format,
    metadata, description, state, create_time
) VALUES (
    'product_vending_mqtt_001',
    'VENDING_MACHINE_MQTT',
    '无人售卖机（MQTT）',
    'VENDING_MACHINE',
    'protocol_mqtt_vending_001',
    'MQTT',
    'JSON',
    '{
        "manufacturer": "VendingTech",
        "model": "VT-2024",
        "version": "1.0.0"
    }',
    '无人售卖机产品，使用MQTT协议通信',
    1,
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.5 创建MQTT产品物模型（与TCP相同）
INSERT INTO iot_device_property (
    id, product_id, property_code, property_name,
    data_type, unit, min_value, max_value,
    default_value, access_mode, description, sort_order, create_time
) VALUES 
('prop_temp_mqtt_001', 'product_vending_mqtt_001', 'temperature', '温度', 'float', '℃', -20.0, 50.0, '25.0', 'r', '设备温度', 1, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_inventory_mqtt_001', 'product_vending_mqtt_001', 'inventory', '库存', 'object', NULL, NULL, NULL, '{}', 'r', '商品库存信息', 2, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_door_status_mqtt_001', 'product_vending_mqtt_001', 'doorStatus', '门状态', 'string', NULL, NULL, NULL, 'closed', 'r', '门状态', 3, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_payment_status_mqtt_001', 'product_vending_mqtt_001', 'paymentStatus', '支付状态', 'string', NULL, NULL, NULL, 'idle', 'r', '支付状态', 4, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_fault_status_mqtt_001', 'product_vending_mqtt_001', 'faultStatus', '故障状态', 'string', NULL, NULL, NULL, 'normal', 'r', '故障状态', 5, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_location_mqtt_001', 'product_vending_mqtt_001', 'location', '位置', 'object', NULL, NULL, NULL, '{"latitude": 0, "longitude": 0}', 'r', '设备位置信息', 6, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_door_control_mqtt_001', 'product_vending_mqtt_001', 'doorControl', '开门控制', 'string', NULL, NULL, NULL, 'close', 'w', '开门控制', 7, EXTRACT(EPOCH FROM NOW()) * 1000),
('prop_restart_mqtt_001', 'product_vending_mqtt_001', 'restart', '重启', 'bool', NULL, NULL, NULL, 'false', 'w', '设备重启', 8, EXTRACT(EPOCH FROM NOW()) * 1000);

-- 3.6 创建MQTT连接器
INSERT INTO iot_mqtt_connector (
    id, connector_code, connector_name, connector_type,
    broker_url, client_id, username, password,
    keep_alive, clean_session, auto_reconnect,
    connection_timeout, qos, configuration,
    state, description, create_time
) VALUES (
    'mqtt_connector_001',
    'MQTT_CONNECTOR_VENDING',
    'MQTT连接器（无人售卖机）',
    'server',
    'tcp://mqtt.example.com:1883',
    'iot-platform-server',
    'admin',
    'encrypted_password_here',
    60,
    1,
    1,
    30,
    1,
    '{}',
    'enabled',
    'MQTT连接器，用于无人售卖机设备接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.7 创建MQTT订阅
INSERT INTO iot_mqtt_subscription (
    id, connector_id, topic, qos,
    subscription_type, share_name, state, create_time
) VALUES (
    'mqtt_sub_001',
    'mqtt_connector_001',
    'device/+/up/+',
    1,
    'shared',
    'gateway-group',
    'active',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.8 创建MQTT网关
INSERT INTO iot_device_gateway (
    id, gateway_code, gateway_name, provider,
    channel, channel_id, protocol_id, transport,
    state, configuration, description, create_time
) VALUES (
    'gateway_mqtt_001',
    'MQTT_GATEWAY_VENDING',
    'MQTT网关（无人售卖机）',
    'mqtt-server-gateway',
    'network',
    'network_mqtt_001',
    'protocol_mqtt_vending_001',
    'MQTT',
    'enabled',
    '{
        "componentId": "network_mqtt_001",
        "connectorId": "mqtt_connector_001",
        "authentication": {
            "type": "device",
            "deviceKeyField": "username",
            "deviceSecretField": "password"
        },
        "topicMapping": {
            "up": "device/{deviceId}/up/+",
            "down": "device/{deviceId}/down/+"
        }
    }',
    'MQTT网关，用于无人售卖机设备接入',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- 3.9 创建MQTT设备实例
INSERT INTO iot_device (
    id, device_code, device_name, product_id,
    protocol_id, gateway_id, transport,
    device_type, manufacturer, model,
    firmware_version, device_state,
    configuration, description, create_time
) VALUES (
    'device_vending_mqtt_001',
    'VM_MQTT_001',
    '无人售卖机-MQTT-001',
    'product_vending_mqtt_001',
    'protocol_mqtt_vending_001',
    'gateway_mqtt_001',
    'MQTT',
    'VENDING_MACHINE',
    'VendingTech',
    'VT-2024',
    '1.0.0',
    'offline',
    '{
        "deviceKey": "VM_MQTT_001",
        "deviceSecret": "secret123",
        "mqttBroker": "tcp://mqtt.example.com:1883"
    }',
    '无人售卖机设备实例（MQTT）',
    EXTRACT(EPOCH FROM NOW()) * 1000
);

-- =====================================================
-- 配置完成
-- =====================================================
