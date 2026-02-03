# 物联网平台 (IoT Platform)

基于推荐的优化项目框架结构构建的物联网平台，支持多协议设备接入、统一MQTT数据汇聚、物联网卡流量管理等功能。

## 项目架构

本项目采用DDD+CQRS架构设计，分为8层架构：

```
iot-platform/
├── deploy/                    # 部署配置
├── parent/                    # 依赖管理
├── common/                    # 公共模块
├── dao-auto/                  # DAO自动生成
├── modules/                   # 业务模块
│   ├── device-module/         # 设备管理模块
│   │   ├── device-common/     # 模块通用层
│   │   ├── device-domain/     # 领域层
│   │   ├── device-service/    # 领域服务层
│   │   ├── device-application/# 应用层
│   │   ├── device-query/      # 查询层（CQRS）
│   │   ├── device-api/        # API层
│   │   ├── device-listener/   # 事件监听层
│   │   └── device-infrastructure/ # 基础设施层
│   ├── protocol-module/       # 协议管理模块
│   └── card-flow-module/      # 物联网卡流量管理模块
└── startup/                   # 应用启动
```

## 技术栈

- **框架**: Spring Boot 3.2.4, Spring WebFlux
- **数据库**: MySQL 8.0, R2DBC
- **缓存**: Redis
- **消息队列**: RocketMQ (可选)
- **领域框架**: Smart Framework v2.0.3-SNAPSHOT
- **API文档**: OpenAPI 3.0 (Swagger)
- **Java版本**: Java 21

## 快速开始

### 环境要求

- JDK 21+
- MySQL 8.0+
- Redis 6.0+
- Maven 3.8+

### 1. 克隆项目

```bash
git clone <repository-url>
cd iot-platform
```

### 2. 数据库初始化

创建MySQL数据库并执行初始化脚本：

```sql
-- 创建数据库
CREATE DATABASE iot_platform DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 执行初始化脚本
source startup/src/main/resources/db/init.sql
```

### 3. 配置数据库连接

编辑 `startup/src/main/resources/application-dev.yml`：

```yaml
spring:
  r2dbc:
    url: r2dbc:mysql://localhost:3306/iot_platform?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
    username: root
    password: your_password

  data:
    redis:
      host: localhost
      port: 6379
      password: your_redis_password
```

### 4. 编译项目

```bash
mvn clean compile
```

### 5. 运行项目

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

或者使用IDE运行 `IotPlatformApplication.java` 主类。

### 6. 访问应用

- **应用地址**: http://localhost:8080
- **API文档**: http://localhost:8080/swagger-ui.html
- **健康检查**: http://localhost:8080/actuator/health

## API接口

### 设备管理API

#### 注册设备
```http
POST /api/v1/devices/register
Content-Type: application/json

{
  "deviceName": "温度传感器001",
  "deviceType": "TEMPERATURE_SENSOR",
  "deviceModel": "TS-001",
  "manufacturer": "华为",
  "protocolId": "mqtt-protocol",
  "description": "室内温度监测传感器"
}
```

#### 获取设备信息
```http
GET /api/v1/devices/{deviceId}
```

#### 更新设备
```http
PUT /api/v1/devices/{deviceId}
Content-Type: application/json

{
  "deviceName": "温度传感器001-更新",
  "deviceType": "TEMPERATURE_SENSOR",
  "location": "1号楼101室"
}
```

#### 设备上线
```http
POST /api/v1/devices/{deviceId}/online
```

#### 设备下线
```http
POST /api/v1/devices/{deviceId}/offline
```

#### 上报设备属性
```http
POST /api/v1/devices/{deviceId}/properties
Content-Type: application/json

{
  "properties": {
    "temperature": 25.5,
    "humidity": 60.2,
    "battery": 85
  }
}
```

## 核心功能

### 1. 多协议设备接入
- 支持MQTT、TCP、UDP、HTTP、CoAP、Modbus、OPC UA等多种协议
- 协议动态加载和配置
- 统一的消息格式转换

### 2. 设备生命周期管理
- 设备注册和注销
- 设备状态监控（在线/离线）
- 设备属性实时上报
- 设备分组和标签管理

### 3. 物联网卡流量管理
- 流量数据同步和统计
- 流量使用监控和告警
- 多运营商支持
- 流量历史记录查询

### 4. CQRS架构
- 写模型：基于领域事件的命令处理
- 读模型：优化的查询性能
- 事件驱动：异步处理和解耦

## 项目结构详解

### 领域层 (Domain Layer)
- **聚合根 (Aggregate Root)**: 业务实体的根节点，维护业务规则
- **实体 (Entity)**: 具有唯一标识的对象
- **值对象 (Value Object)**: 无唯一标识的描述性对象
- **领域服务 (Domain Service)**: 跨聚合的业务逻辑
- **领域事件 (Domain Event)**: 领域内的重要业务事件

### 服务层 (Service Layer)
- **领域服务实现**: 领域服务的具体实现
- **状态机**: 管理业务对象的状态转换
- **业务规则验证**: 复杂的业务规则校验

### 应用层 (Application Layer)
- **应用服务**: 编排跨领域的业务流程
- **Saga事务**: 分布式事务管理
- **工作单元**: 事务边界管理

### 查询层 (Query Layer)
- **查询服务**: 专门的读操作服务
- **查询优化**: 使用MyBatis等进行复杂查询
- **读模型**: 优化的查询数据结构

### API层 (API Layer)
- **REST控制器**: HTTP接口定义
- **DTO转换**: 数据传输对象的转换
- **参数验证**: 请求参数的校验
- **异常处理**: 统一的异常处理

### 监听层 (Listener Layer)
- **领域事件监听**: 处理领域内事件
- **外部事件监听**: 处理外部系统事件
- **定时任务**: 周期性业务处理

### 基础设施层 (Infrastructure Layer)
- **仓储实现**: 数据访问的具体实现
- **外部服务调用**: 第三方服务的集成
- **消息队列**: 异步消息处理
- **缓存**: 数据缓存管理

## 开发指南

### 添加新业务模块

1. 在 `modules/` 目录下创建新的模块目录
2. 为每个模块创建8个子模块（common、domain、service、application、query、api、listener、infrastructure）
3. 在parent模块的pom.xml中添加模块依赖管理
4. 在startup模块中添加API依赖

### 数据库迁移

项目使用Flyway进行数据库版本管理：

```sql
-- 在 resources/db/migration/V1__init.sql 中添加新的数据库变更
```

### 测试

```bash
# 运行单元测试
mvn test

# 运行集成测试
mvn verify -Dspring.profiles.active=test
```

## 部署

### Docker部署

```dockerfile
FROM openjdk:21-jdk-slim
COPY target/iot-platform-1.0.0-SNAPSHOT.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","/app.jar"]
```

### Kubernetes部署

参考 `k8s/` 目录下的配置文件。

## 监控和运维

- **健康检查**: `/actuator/health`
- **应用指标**: `/actuator/metrics`
- **日志管理**: `/actuator/loggers`
- **线程信息**: `/actuator/threaddump`

## 许可证

本项目采用 Apache 2.0 许可证。

## 贡献

欢迎提交Issue和Pull Request来改进项目。

---

**版本**: 1.0.0
**最后更新**: 2024