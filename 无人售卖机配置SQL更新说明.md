# 无人售卖机配置SQL更新说明

## 更新内容

针对用户反馈的"无人机售卖配置SQL没有iot_network_component的配置"问题，已进行以下更新：

### 1. 新增网络组件配置（公共部分）

在SQL文件开头添加了三种网络组件的配置：

#### 1.1 TCP网络组件
```sql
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
```

#### 1.2 HTTP网络组件
```sql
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
```

#### 1.3 MQTT网络组件
```sql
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
```

### 2. 更新网关配置

#### 2.1 TCP网关配置更新
- 添加了 `"componentId": "network_tcp_001"` 字段
- 增强了TCP连接参数配置
- 更新了描述信息

#### 2.2 HTTP网关配置更新
- 添加了 `"componentId": "network_http_001"` 字段
- 增加了CORS和内容长度限制配置
- 更新了描述信息

#### 2.3 MQTT网关配置更新
- 添加了 `"componentId": "network_mqtt_001"` 字段
- 增加了认证和主题映射配置
- 保持了原有的connectorId配置

## 配置关系说明

### 1. 配置层次关系
```
网络组件 (iot_network_component)
    ↓
网关 (iot_device_gateway) - 关联network_component
    ↓
协议 (iot_protocol_support)
    ↓
产品 (iot_product) - 关联protocol
    ↓
物模型 (iot_device_property) - 关联product
    ↓
设备 (iot_device) - 关联product和protocol
```

### 2. 执行顺序
1. **网络组件** → 2. **协议配置** → 3. **产品配置** → 4. **物模型配置** → 5. **网关配置** → 6. **设备配置**

### 3. 关键关联字段
- `iot_device_gateway.channel_id` → `iot_network_component.id`
- `iot_device_gateway.protocol_id` → `iot_protocol_support.id`
- `iot_product.protocol_id` → `iot_protocol_support.id`
- `iot_device_property.product_id` → `iot_product.id`
- `iot_device.product_id` → `iot_product.id`
- `iot_device.protocol_id` → `iot_protocol_support.id`
- `iot_device.gateway_id` → `iot_device_gateway.id`

## 配置执行说明

### 1. 执行顺序
```bash
# 1. 执行网络组件配置
# 2. 执行协议配置部分
# 3. 执行产品配置部分
# 4. 执行网关配置部分
# 5. 执行设备配置部分
```

### 2. 注意事项
- 网络组件配置需要在协议和网关配置之前执行
- 每个协议类型（TCP/HTTP/MQTT）可以独立配置和使用
- 设备可以根据部署环境选择合适的协议类型
- 所有配置中的JSON字段需要根据实际环境进行调整

### 3. 配置验证
- 检查网络组件ID是否正确引用
- 验证协议ID和产品ID的关联关系
- 确认网关配置中的端口是否可用
- 确保MQTT连接器配置中的Broker地址正确

## 文件更新记录

- **文件名**：无人售卖机配置SQL示例.sql
- **更新时间**：2025-01-27
- **更新内容**：
  - 新增网络组件配置部分
  - 更新TCP网关配置
  - 更新HTTP网关配置
  - 更新MQTT网关配置
  - 完善配置关系说明

---

**更新说明完成时间**：2025-01-27