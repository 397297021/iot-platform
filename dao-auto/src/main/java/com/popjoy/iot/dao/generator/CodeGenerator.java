package com.popjoy.iot.dao.generator;

import com.baomidou.mybatisplus.generator.FastAutoGenerator;
import com.baomidou.mybatisplus.generator.config.OutputFile;
import com.baomidou.mybatisplus.generator.engine.FreemarkerTemplateEngine;
import com.baomidou.mybatisplus.generator.fill.Column;

import java.util.Collections;
import java.util.List;

import static com.baomidou.mybatisplus.annotation.FieldFill.INSERT;
import static com.baomidou.mybatisplus.annotation.FieldFill.INSERT_UPDATE;

/**
 * 物联网平台代码生成器
 */
public class CodeGenerator {

    private final static String DB_ADDR = "localhost:3306";
    private final static String DB_NAME = "iot_platform";
    private final static String DB_USER_NAME = "root";
    private final static String DB_PWD = "root";

    private final static List<String> DATA_TABLES = List.of(
            "device",
            "device_property",
            "protocol",
            "card_flow",
            "card_flow_history",
            "card_flow_alert"
    );

    private final static String DB_URL = String.format(
            "jdbc:mysql://%s/%s?autoReconnect=true&allowMultiQueries=true&useUnicode=true&characterEncoding=utf8&zeroDateTimeBehavior=convertToNull&useSSL=false&serverTimezone=UTC",
            DB_ADDR, DB_NAME);

    public static void main(String[] args) {
        FastAutoGenerator.create(DB_URL, DB_USER_NAME, DB_PWD)
                .globalConfig(builder -> {
                    builder
                            .author("iot-platform")
                            .commentDate(() -> "2024")
                            .disableOpenDir()
                            .outputDir(getModulePath() + "/src/main/java"); // 输出目录
                })

                .packageConfig(builder -> {
                    builder.parent(getPackageDir() + ".dao") // 设置父包名
                            .entity("entity") // 设置实体类包名
                            .mapper("mapper") // 设置 Mapper 接口包名
                            .service("service") // 设置 Service 接口包名
                            .serviceImpl("service.impl") // 设置 Service 实现类包名
                            .xml("mapper") // 设置 Mapper XML 文件包名
                            .pathInfo(Collections.singletonMap(OutputFile.xml, getXmlPath()));
                })
                .strategyConfig(builder -> {
                    builder.addInclude(DATA_TABLES.toArray(new String[0])) // 设置需要生成的表名
                            //controller
                            .controllerBuilder() // 不要 controller
                            .disable()
                            //service
                            .serviceBuilder()
                            .formatServiceFileName("%sService")
                            .formatServiceImplFileName("%sServiceImpl")
                            //entity
                            .entityBuilder()
                            .enableLombok()
                            .logicDeleteColumnName("deleted")
                            .addTableFills(new Column("create_time", INSERT))
                            .addTableFills(new Column("update_time", INSERT_UPDATE))
                            .enableTableFieldAnnotation()
                            //mapper
                            .mapperBuilder()
                            .enableBaseResultMap()
                            .superClass("com.baomidou.mybatisplus.core.mapper.BaseMapper")
                            .formatMapperFileName("%sMapper")
                            .enableMapperAnnotation()
                            .formatXmlFileName("%sMapper");
                })
                .templateEngine(new FreemarkerTemplateEngine())
                .execute();
    }

    private static String getModulePath() {
        try {
            java.net.URI uri = CodeGenerator.class.getResource(".").toURI();
            String path = uri.getPath();
            // 去掉 target/classes 部分
            return path.substring(0, path.indexOf("/target/classes"));
        } catch (java.net.URISyntaxException e) {
            throw new RuntimeException(e);
        }
    }

    private static String getPackageDir() {
        return CodeGenerator.class.getPackage().getName().replace(".dao.generator", "");
    }

    private static String getXmlPath() {
        return getModulePath() + "/src/main/resources/mapper";
    }
}