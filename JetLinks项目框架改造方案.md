# JetLinks 项目框架改造方案

## 一、改造目标

基于推荐的 DDD + CQRS 框架，对 JetLinks 项目进行架构改造，在保持响应式编程特性的同时，引入清晰的领域驱动设计分层架构。

### 1.1 改造原则

1. **保持响应式特性**：继续使用 WebFlux、Reactor、R2DBC 等响应式技术栈
2. **引入 DDD 分层**：采用推荐的 8 层架构（common → domain → service → application → query → api → listener → infrastructure）
3. **CQRS 分离**：读写分离，提升查询性能
4. **事件驱动**：使用 Smart Framework 的事件机制，支持事件溯源
5. **模块化设计**：保持 JetLinks 的组件化设计理念

### 1.2 技术栈融合

| 技术栈 | JetLinks 原技术 | 推荐框架技术 | 改造后技术 |
|--------|----------------|-------------|-----------|
| Web框架 | Spring WebFlux | Spring MVC | **Spring WebFlux**（保持） |
| 数据库 | R2DBC | MyBatis | **R2DBC**（保持）+ MyBatis（可选，用于复杂查询） |
| 编程模型 | Reactor | 传统同步 | **Reactor**（保持） |
| 领域框架 | 无 | Smart Framework | **Smart Framework v2**（新增） |
| 事件驱动 | 内置事件 | onion-pattern | **Smart Framework 事件**（新增） |
| 状态机 | 无 | spring-statemachine | **spring-statemachine**（新增） |

## 二、项目结构设计

### 2.1 顶层结构

```
jetlinks-platform/
├── jetlinks-deploy/                    # 部署配置模块
│   └── pom.xml                         # 版本、环境变量定义
├── jetlinks-parent/                    # 依赖管理模块
│   └── pom.xml                         # 统一依赖版本管理
├── jetlinks-common/                    # 项目级公共模块
│   ├── message/                        # 消息定义
│   ├── exception/                      # 异常定义
│   ├── constants/                      # 常量定义
│   ├── utils/                          # 工具类
│   └── enums/                          # 枚举定义
├── jetlinks-dao-auto/                  # DAO自动生成模块
│   ├── generator/                      # MyBatis Generator配置
│   └── templates/                      # 代码生成模板
├── jetlinks-components/                # 公共组件模块（保留）
│   ├── common-component/              # 通用组件
│   ├── gateway-component/             # 网关组件
│   ├── network-component/             # 网络组件
│   ├── protocol-component/            # 协议组件
│   ├── timeseries-component/          # 时序数据组件
│   ├── rule-engine-component/         # 规则引擎组件
│   └── ...                             # 其他组件
├── jetlinks-modules/                   # 业务模块（改造重点）
│   ├── device-module/                  # 设备管理模块
│   ├── network-module/                 # 网络管理模块
│   ├── protocol-module/                # 协议管理模块
│   ├── authentication-module/          # 认证授权模块
│   ├── notify-module/                  # 通知管理模块
│   ├── rule-engine-module/             # 规则引擎管理模块
│   ├── logging-module/                 # 日志管理模块
│   └── card-flow-module/               # 物联网卡流量管理模块（新增）
└── jetlinks-startup/                   # 应用启动模块
    ├── src/main/java/                  # 启动类、配置类
    └── src/main/resources/             # 配置文件
```

### 2.2 业务模块分层结构（以 device-module 为例）

```
device-module/
├── device-common/                       # 模块通用层
│   ├── dto/                            # DTO定义
│   ├── vo/                             # VO定义
│   ├── constants/                      # 模块常量
│   ├── enums/                          # 模块枚举
│   └── exception/                      # 模块异常
├── device-domain/                       # 领域层（核心）
│   ├── aggregate/                      # 聚合根
│   │   ├── DeviceAggregate.java       # 设备聚合根
│   │   └── DeviceState.java           # 设备状态聚合
│   ├── entity/                         # 实体
│   │   ├── DeviceInfo.java            # 设备信息实体
│   │   └── DeviceProperty.java        # 设备属性实体
│   ├── valueobject/                    # 值对象
│   │   ├── DeviceId.java              # 设备ID值对象
│   │   └── DeviceLocation.java        # 设备位置值对象
│   ├── service/                        # 领域服务接口
│   │   ├── DeviceDomainService.java   # 设备领域服务接口
│   │   └── DeviceStateService.java    # 设备状态服务接口
│   ├── event/                          # 领域事件
│   │   ├── DeviceRegisteredEvent.java   # 设备注册事件
│   │   ├── DeviceOnlineEvent.java     # 设备上线事件
│   │   └── DeviceOfflineEvent.java    # 设备下线事件
│   ├── command/                        # 命令
│   │   ├── RegisterDeviceCommand.java # 注册设备命令
│   │   └── UpdateDeviceCommand.java   # 更新设备命令
│   └── repository/                     # 仓储接口（领域层定义）
│       └── DeviceRepository.java      # 设备仓储接口
├── device-service/                      # 领域服务层
│   ├── impl/                           # 领域服务实现
│   │   ├── DeviceDomainServiceImpl.java
│   │   └── DeviceStateServiceImpl.java
│   └── statemachine/                   # 状态机配置
│       └── DeviceStateMachineConfig.java
├── device-application/                  # 应用层（可选）
│   ├── saga/                           # Saga流程编排
│   │   └── DeviceRegistrationSaga.java
│   └── orchestrator/                   # 流程编排器
│       └── DeviceOrchestrator.java
├── device-query/                        # 查询层（CQRS读模型）
│   ├── service/                        # 查询服务
│   │   ├── DeviceQueryService.java    # 设备查询服务接口
│   │   └── DeviceQueryServiceImpl.java
│   ├── dto/                            # 查询DTO
│   │   ├── DeviceQueryDTO.java
│   │   └── DeviceListDTO.java
│   └── repository/                     # 查询仓储
│       └── DeviceQueryRepository.java
├── device-api/                          # API层
│   ├── controller/                     # REST控制器
│   │   ├── DeviceController.java
│   │   └── DeviceStateController.java
│   ├── rpc/                            # RPC接口
│   │   └── DeviceRpcService.java
│   └── schedule/                       # 定时任务
│       └── DeviceSyncSchedule.java
├── device-listener/                     # 事件监听层（独立模块）
│   ├── domain/                         # 领域事件监听
│   │   ├── DeviceRegisteredListener.java
│   │   └── DeviceOnlineListener.java
│   ├── external/                       # 外部事件监听
│   │   └── MqttMessageListener.java
│   └── schedule/                       # 定时任务监听
│       └── DeviceStatusCheckListener.java
└── device-infrastructure/               # 基础设施层
    ├── repository/                     # 仓储实现
    │   ├── R2dbcDeviceRepository.java  # R2DBC实现
    │   └── MyBatisDeviceRepository.java # MyBatis实现（可选）
    ├── feign/                          # Feign客户端
    │   └── ProtocolServiceClient.java
    ├── redis/                          # Redis操作
    │   └── DeviceCacheService.java
    ├── mqtt/                           # MQTT客户端
    │   └── DeviceMqttClient.java
    └── mapper/                         # MyBatis Mapper（可选）
        └── DeviceMapper.xml
```

## 三、核心模块设计

### 3.1 设备管理模块（device-module）

#### 3.1.1 领域模型设计

**聚合根：DeviceAggregate**
```java
// 设备聚合根，管理设备的完整生命周期
public class DeviceAggregate {
    private DeviceId deviceId;              // 设备ID（值对象）
    private DeviceInfo deviceInfo;          // 设备信息（实体）
    private DeviceState state;              // 设备状态（聚合根）
    private List<DeviceProperty> properties; // 设备属性（实体列表）
    
    // 领域方法
    public Mono<Void> register(RegisterDeviceCommand command);
    public Mono<Void> update(UpdateDeviceCommand command);
    public Mono<Void> online();
    public Mono<Void> offline();
    public Mono<Void> reportProperty(DeviceProperty property);
}
```

**领域事件**
- `DeviceRegisteredEvent`：设备注册事件
- `DeviceOnlineEvent`：设备上线事件
- `DeviceOfflineEvent`：设备下线事件
- `DevicePropertyReportedEvent`：设备属性上报事件

#### 3.1.2 服务层设计

**领域服务：DeviceDomainService**
```java
public interface DeviceDomainService {
    // 注册设备
    Mono<DeviceId> registerDevice(RegisterDeviceCommand command);
    
    // 更新设备
    Mono<Void> updateDevice(UpdateDeviceCommand command);
    
    // 设备上线
    Mono<Void> deviceOnline(DeviceId deviceId);
    
    // 设备下线
    Mono<Void> deviceOffline(DeviceId deviceId);
    
    // 上报设备属性
    Mono<Void> reportProperty(DeviceId deviceId, Map<String, Object> properties);
}
```

**状态机管理：DeviceStateMachine**
- 状态：未注册 → 已注册 → 在线 → 离线
- 转换：注册 → 上线 → 离线 → 上线

#### 3.1.3 查询层设计（CQRS）

**查询服务：DeviceQueryService**
```java
public interface DeviceQueryService {
    // 查询设备列表（分页）
    Mono<PageResult<DeviceQueryDTO>> queryDeviceList(DeviceQueryRequest request);
    
    // 查询设备详情
    Mono<DeviceDetailDTO> getDeviceDetail(DeviceId deviceId);
    
    // 查询设备状态
    Mono<DeviceStateDTO> getDeviceState(DeviceId deviceId);
    
    // 查询设备属性历史
    Mono<List<DevicePropertyHistoryDTO>> getPropertyHistory(
        DeviceId deviceId, String property, LocalDateTime start, LocalDateTime end);
}
```

**读模型设计**
- 使用 R2DBC 或 MyBatis 实现高性能查询
- 支持时序数据库（TimescaleDB/TDengine）存储设备属性历史
- 使用 ElasticSearch 支持全文检索

### 3.2 网络管理模块（network-module）

#### 3.2.1 领域模型

**聚合根：NetworkGatewayAggregate**
- 管理网络网关的配置和状态
- 支持 MQTT、TCP、UDP、HTTP、CoAP 等协议

**领域事件**
- `GatewayCreatedEvent`：网关创建事件
- `GatewayStartedEvent`：网关启动事件
- `GatewayStoppedEvent`：网关停止事件
- `GatewayMessageReceivedEvent`：网关消息接收事件

#### 3.2.2 服务层

**NetworkGatewayService**
- 创建网关
- 启动/停止网关
- 处理网关消息
- 管理网关连接

### 3.3 协议管理模块（protocol-module）

#### 3.3.1 领域模型

**聚合根：ProtocolSupportAggregate**
- 管理协议支持的配置
- 支持动态加载协议 JAR 包

**领域事件**
- `ProtocolRegisteredEvent`：协议注册事件
- `ProtocolLoadedEvent`：协议加载事件
- `ProtocolUnloadedEvent`：协议卸载事件

#### 3.3.2 服务层

**ProtocolSupportService**
- 注册协议
- 加载/卸载协议
- 协议消息编解码

### 3.4 物联网卡流量管理模块（card-flow-module，新增）

#### 3.4.1 领域模型

**聚合根：CardFlowAggregate**
```java
public class CardFlowAggregate {
    private CardId cardId;                 // 卡ID
    private String iccid;                  // ICCID
    private FlowInfo totalFlow;            // 总流量
    private FlowInfo usedFlow;              // 已使用流量
    private FlowInfo remainingFlow;         // 剩余流量
    private FlowAlertConfig alertConfig;    // 告警配置
    
    // 领域方法
    public Mono<Void> syncFlow(Double apiUsed);
    public Mono<Void> checkFlowAlert();
    public Mono<FlowCalculationResult> calculateFlow(Double apiUsed);
}
```

**领域事件**
- `FlowSyncedEvent`：流量同步事件
- `FlowAlertEvent`：流量告警事件
- `FlowExhaustedEvent`：流量耗尽事件

#### 3.4.2 服务层

**CardFlowService**
```java
public interface CardFlowService {
    // 查询卡流量
    Mono<CardFlowInfo> queryFlow(String iccid);
    
    // 同步流量数据
    Mono<Void> syncFlow(String iccid, Double usedFlow);
    
    // 计算流量
    Mono<FlowCalculationResult> calculateFlow(String iccid, Double apiUsed);
    
    // 流量告警
    Mono<Void> checkFlowAlert(String iccid);
}
```

## 四、依赖关系设计

### 4.1 模块间依赖

```
┌─────────────────────────────────────────────────┐
│              jetlinks-startup                    │
│            (应用启动模块)                        │
└──────────────────┬──────────────────────────────┘
                   │
        ┌──────────┴──────────┐
        │                     │
┌───────▼────────┐   ┌────────▼────────┐
│  jetlinks-api  │   │ jetlinks-query  │
│   (API层)      │   │  (查询层)       │
└───────┬────────┘   └────────┬────────┘
        │                     │
        └──────────┬──────────┘
                   │
        ┌──────────▼──────────┐
        │  jetlinks-application│
        │    (应用层)          │
        └──────────┬───────────┘
                   │
        ┌──────────▼──────────┐
        │   jetlinks-service  │
        │   (领域服务层)      │
        └──────────┬───────────┘
                   │
        ┌──────────▼──────────┐
        │   jetlinks-domain   │
        │    (领域层)         │
        └──────────┬───────────┘
                   │
        ┌──────────▼──────────┐
        │   jetlinks-common   │
        │   (通用层)          │
        └─────────────────────┘

┌─────────────────────────────────────────────────┐
│         jetlinks-listener (独立)                │
│         (事件监听层)                            │
└──────────┬──────────────────────────────────────┘
           │
           │ 依赖 service/domain
           │
┌──────────▼──────────────────────────────────────┐
│      jetlinks-infrastructure                     │
│      (基础设施层)                                │
│  - R2DBC Repository                             │
│  - MyBatis Mapper                                │
│  - Feign Client                                 │
│  - Redis Service                                │
│  - MQTT Client                                  │
└──────────┬──────────────────────────────────────┘
           │
           │ 实现 domain 层接口
           │
           ▼
      domain 层接口
```

### 4.2 组件依赖

```
jetlinks-modules/
├── device-module
│   └── 依赖: gateway-component, protocol-component
├── network-module
│   └── 依赖: network-component, gateway-component
├── protocol-module
│   └── 依赖: protocol-component
└── card-flow-module
    └── 依赖: timeseries-component (可选)
```

## 五、技术实现细节

### 5.1 响应式编程适配

#### 5.1.1 领域层响应式设计

```java
// 领域服务接口使用 Mono/Flux
public interface DeviceDomainService {
    Mono<DeviceId> registerDevice(RegisterDeviceCommand command);
    Flux<Device> findAllDevices();
}

// 仓储接口使用 R2DBC
public interface DeviceRepository {
    Mono<Device> findById(DeviceId deviceId);
    Mono<Void> save(Device device);
    Flux<Device> findAll();
}
```

#### 5.1.2 Smart Framework 响应式集成

```java
// 使用 Smart Framework 的响应式支持
@SmartService
public class DeviceDomainServiceImpl implements DeviceDomainService {
    
    @Autowired
    private DeviceRepository deviceRepository;
    
    @Override
    public Mono<DeviceId> registerDevice(RegisterDeviceCommand command) {
        return deviceRepository.save(device)
            .map(Device::getId)
            .doOnNext(id -> {
                // 发布领域事件
                eventPublisher.publish(new DeviceRegisteredEvent(id));
            });
    }
}
```

### 5.2 CQRS 实现

#### 5.2.1 写模型（领域层）

```java
// 使用 R2DBC 实现写模型仓储
@Repository
public class R2dbcDeviceRepository implements DeviceRepository {
    
    @Autowired
    private R2dbcEntityTemplate template;
    
    @Override
    public Mono<Void> save(Device device) {
        return template.insert(device)
            .then();
    }
}
```

#### 5.2.2 读模型（查询层）

```java
// 使用 MyBatis 或 R2DBC 实现读模型
@Repository
public class DeviceQueryRepository {
    
    // 使用 MyBatis 实现复杂查询
    @Autowired
    private DeviceMapper deviceMapper;
    
    // 使用 R2DBC 实现简单查询
    @Autowired
    private R2dbcEntityTemplate template;
    
    public Mono<PageResult<DeviceQueryDTO>> queryDeviceList(DeviceQueryRequest request) {
        // 复杂查询使用 MyBatis
        return Mono.fromCallable(() -> 
            deviceMapper.selectDeviceList(request)
        ).subscribeOn(Schedulers.boundedElastic());
    }
}
```

### 5.3 事件驱动实现

#### 5.3.1 领域事件发布

```java
// 在领域服务中发布事件
@SmartService
public class DeviceDomainServiceImpl {
    
    @Autowired
    private SmartEventPublisher eventPublisher;
    
    public Mono<Void> deviceOnline(DeviceId deviceId) {
        return deviceRepository.findById(deviceId)
            .flatMap(device -> {
                device.online();
                return deviceRepository.save(device);
            })
            .doOnNext(device -> {
                // 发布领域事件
                eventPublisher.publish(new DeviceOnlineEvent(deviceId));
            })
            .then();
    }
}
```

#### 5.3.2 事件监听

```java
// 在 listener 模块中监听事件
@SmartEventListener
public class DeviceOnlineListener {
    
    @Autowired
    private DeviceQueryService deviceQueryService;
    
    @EventListener
    public Mono<Void> handleDeviceOnline(DeviceOnlineEvent event) {
        // 更新读模型
        return deviceQueryService.updateDeviceState(event.getDeviceId(), DeviceState.ONLINE)
            .then();
    }
}
```

### 5.4 状态机实现

```java
// 使用 spring-statemachine 管理设备状态
@Configuration
public class DeviceStateMachineConfig {
    
    @Bean
    public StateMachine<DeviceState, DeviceEvent> deviceStateMachine() {
        StateMachineBuilder.Builder<DeviceState, DeviceEvent> builder = 
            StateMachineBuilder.builder();
        
        builder.configureStates()
            .withStates()
            .initial(DeviceState.UNREGISTERED)
            .states(EnumSet.allOf(DeviceState.class));
        
        builder.configureTransitions()
            .withExternal()
            .source(DeviceState.UNREGISTERED)
            .target(DeviceState.REGISTERED)
            .event(DeviceEvent.REGISTER)
            .and()
            .withExternal()
            .source(DeviceState.REGISTERED)
            .target(DeviceState.ONLINE)
            .event(DeviceEvent.ONLINE);
        
        return builder.build();
    }
}
```

## 六、数据模型设计

### 6.1 写模型（领域模型）

```sql
-- 设备表（写模型）
CREATE TABLE device (
    id VARCHAR(64) PRIMARY KEY,
    device_name VARCHAR(255) NOT NULL,
    device_type VARCHAR(64),
    protocol_id VARCHAR(64),
    state VARCHAR(32),
    created_time TIMESTAMP,
    updated_time TIMESTAMP
);

-- 设备属性表（写模型）
CREATE TABLE device_property (
    id VARCHAR(64) PRIMARY KEY,
    device_id VARCHAR(64) NOT NULL,
    property_name VARCHAR(64),
    property_value TEXT,
    reported_time TIMESTAMP
);
```

### 6.2 读模型（查询优化）

```sql
-- 设备查询视图（读模型）
CREATE VIEW device_query_view AS
SELECT 
    d.id,
    d.device_name,
    d.device_type,
    p.protocol_name,
    d.state,
    d.created_time,
    d.updated_time
FROM device d
LEFT JOIN protocol p ON d.protocol_id = p.id;

-- 设备属性历史表（时序数据，使用 TimescaleDB）
CREATE TABLE device_property_history (
    device_id VARCHAR(64),
    property_name VARCHAR(64),
    property_value TEXT,
    reported_time TIMESTAMP
);

-- 转换为时序表
SELECT create_hypertable('device_property_history', 'reported_time');
```

## 七、迁移策略

### 7.1 分阶段迁移

#### 阶段一：基础设施搭建（2-3周）
1. 创建新的项目结构
2. 引入 Smart Framework v2
3. 搭建公共模块（common、dao-auto）
4. 配置响应式数据库（R2DBC）

#### 阶段二：核心模块改造（4-6周）
1. 改造 device-module
   - 设计领域模型
   - 实现领域服务
   - 实现查询层
   - 实现 API 层
2. 改造 network-module
3. 改造 protocol-module

#### 阶段三：功能模块改造（3-4周）
1. 改造 authentication-module
2. 改造 notify-module
3. 改造 rule-engine-module
4. 新增 card-flow-module

#### 阶段四：测试与优化（2-3周）
1. 单元测试
2. 集成测试
3. 性能优化
4. 文档完善

### 7.2 兼容性处理

#### 7.2.1 API 兼容
- 保持原有 REST API 接口不变
- 内部实现逐步迁移到新架构

#### 7.2.2 数据兼容
- 保持数据库表结构不变（初期）
- 逐步优化表结构，支持 CQRS

#### 7.2.3 组件兼容
- 保留原有 components 模块
- 新模块通过依赖注入使用 components

## 八、配置文件设计

### 8.1 应用配置（application.yml）

```yaml
spring:
  application:
    name: jetlinks-platform
  
  # R2DBC 配置
  r2dbc:
    url: r2dbc:postgresql://localhost:5432/jetlinks
    username: jetlinks
    password: jetlinks
  
  # WebFlux 配置
  webflux:
    base-path: /api
  
  # Redis 配置
  data:
    redis:
      host: localhost
      port: 6379

# Smart Framework 配置
smart:
  framework:
    version: 2.0.3-SNAPSHOT
    event:
      enabled: true
      publisher: rocketmq  # 或 kafka, rabbitmq
    cqrs:
      enabled: true
      read-model-sync: async

# 设备管理配置
device:
  cache:
    enabled: true
    ttl: 3600
  state-machine:
    enabled: true

# 物联网卡流量管理配置
card-flow:
  sync:
    enabled: true
    interval: 300  # 5分钟同步一次
  alert:
    enabled: true
    threshold: 0.8  # 80%告警阈值
```

### 8.2 模块配置

每个模块可以有自己的配置文件：
- `device-module/src/main/resources/application-device.yml`
- `network-module/src/main/resources/application-network.yml`

## 九、开发规范

### 9.1 包命名规范

```
com.jetlinks.platform.{module}.{layer}.{package}

示例：
com.jetlinks.platform.device.domain.aggregate
com.jetlinks.platform.device.service.impl
com.jetlinks.platform.device.query.service
com.jetlinks.platform.device.api.controller
```

### 9.2 类命名规范

- **聚合根**：`{Entity}Aggregate`，如 `DeviceAggregate`
- **实体**：`{Entity}`，如 `DeviceInfo`
- **值对象**：`{Value}`，如 `DeviceId`
- **领域服务**：`{Entity}DomainService`，如 `DeviceDomainService`
- **应用服务**：`{Entity}ApplicationService`，如 `DeviceApplicationService`
- **查询服务**：`{Entity}QueryService`，如 `DeviceQueryService`
- **命令**：`{Action}{Entity}Command`，如 `RegisterDeviceCommand`
- **事件**：`{Action}{Entity}Event`，如 `DeviceRegisteredEvent`

### 9.3 代码组织规范

1. **领域层**：只包含业务逻辑，不依赖基础设施
2. **服务层**：实现领域服务，可以依赖领域层和基础设施层接口
3. **应用层**：编排业务流程，可以调用多个领域服务
4. **查询层**：只读操作，可以绕过领域层直接查询数据库
5. **API层**：薄层，只做参数转换和调用转发
6. **基础设施层**：实现领域层定义的接口

## 十、总结

### 10.1 改造优势

1. **清晰的架构**：8层架构，职责明确
2. **DDD 实践**：领域驱动设计，业务逻辑内聚
3. **CQRS 分离**：读写分离，提升性能
4. **事件驱动**：支持事件溯源，异步处理
5. **响应式保持**：继续使用 WebFlux、Reactor
6. **易于扩展**：模块化设计，易于添加新功能

### 10.2 注意事项

1. **学习成本**：团队需要学习 DDD 和 CQRS 理念
2. **开发效率**：初期开发可能较慢，但长期维护成本低
3. **性能考虑**：CQRS 需要维护读模型，增加存储成本
4. **响应式适配**：需要确保 Smart Framework 与响应式编程良好集成

### 10.3 后续优化

1. **微服务拆分**：模块可以独立部署为微服务
2. **事件溯源**：完整实现事件溯源机制
3. **Saga 编排**：实现分布式事务的 Saga 模式
4. **性能优化**：优化查询性能，使用缓存、索引等

---

**文档版本**: 1.0  
**创建日期**: 2024  
**最后更新**: 2024
