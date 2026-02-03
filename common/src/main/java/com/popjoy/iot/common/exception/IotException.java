package com.popjoy.iot.common.exception;

/**
 * 物联网平台基础异常类
 */
public class IotException extends RuntimeException {

    private final String errorCode;
    private final String errorMessage;

    public IotException(String errorCode, String errorMessage) {
        super(errorMessage);
        this.errorCode = errorCode;
        this.errorMessage = errorMessage;
    }

    public IotException(String errorCode, String errorMessage, Throwable cause) {
        super(errorMessage, cause);
        this.errorCode = errorCode;
        this.errorMessage = errorMessage;
    }

    public String getErrorCode() {
        return errorCode;
    }

    public String getErrorMessage() {
        return errorMessage;
    }
}