package com.popjoy.iot.startup;

import io.swagger.v3.oas.annotations.OpenAPIDefinition;
import io.swagger.v3.oas.annotations.info.Info;
import io.swagger.v3.oas.annotations.servers.Server;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.core.env.Environment;

/**
 * 物联网平台启动类
 */
@Slf4j
@SpringBootApplication(scanBasePackages = {
    "com.popjoy.iot",
    "com.popjoy.common.kits"
})
@OpenAPIDefinition(
    info = @Info(
        title = "物联网平台API",
        version = "1.0.0",
        description = "物联网平台设备管理、协议管理、流量监控等API"
    ),
    servers = {
        @Server(url = "http://localhost:8080", description = "本地开发环境"),
        @Server(url = "http://localhost:8848", description = "生产环境")
    }
)
public class IotPlatformApplication {

    public static void main(String[] args) {
        ConfigurableApplicationContext context = SpringApplication.run(IotPlatformApplication.class, args);
        Environment env = context.getEnvironment();

        String port = env.getProperty("server.port", "8080");
        String contextPath = env.getProperty("server.servlet.context-path", "");

        log.info("\n----------------------------------------------------------\n\t" +
                "物联网平台启动成功! Access URLs:\n\t" +
                "Local: \t\thttp://localhost:{}{}{}\n\t" +
                "API文档: \thttp://localhost:{}{}/swagger-ui.html\n\t" +
                "Actuator: \thttp://localhost:{}{}/actuator\n" +
                "----------------------------------------------------------",
                port, contextPath, "", port, contextPath, "", port, contextPath, "");
    }
}