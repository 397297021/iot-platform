package com.popjoy.iot.common.constants;

/**
 * 物联网平台常量定义
 */
public class IotConstants {

    /**
     * 设备状态常量
     */
    public static class DeviceState {
        public static final String UNREGISTERED = "UNREGISTERED";
        public static final String REGISTERED = "REGISTERED";
        public static final String ONLINE = "ONLINE";
        public static final String OFFLINE = "OFFLINE";
        public static final String DISABLED = "DISABLED";
    }

    /**
     * 协议类型常量
     */
    public static class ProtocolType {
        public static final String MQTT = "MQTT";
        public static final String TCP = "TCP";
        public static final String UDP = "UDP";
        public static final String HTTP = "HTTP";
        public static final String COAP = "COAP";
        public static final String MODBUS = "MODBUS";
        public static final String OPC_UA = "OPC_UA";
    }

    /**
     * 物联网卡流量状态
     */
    public static class CardFlowState {
        public static final String NORMAL = "NORMAL";
        public static final String WARNING = "WARNING";
        public static final String EXHAUSTED = "EXHAUSTED";
        public static final String DISABLED = "DISABLED";
    }

    /**
     * 消息类型
     */
    public static class MessageType {
        public static final String UPLINK = "UPLINK";     // 上行消息
        public static final String DOWNLINK = "DOWNLINK"; // 下行消息
        public static final String EVENT = "EVENT";       // 事件消息
        public static final String COMMAND = "COMMAND";   // 命令消息
    }

    /**
     * 时间格式
     */
    public static class TimeFormat {
        public static final String DATETIME_FORMAT = "yyyy-MM-dd HH:mm:ss";
        public static final String DATE_FORMAT = "yyyy-MM-dd";
        public static final String TIME_FORMAT = "HH:mm:ss";
    }
}