package com.caresync.exception;

/**
 * Base custom application exception.
 */
public class CareSyncException extends Exception {
    private static final long serialVersionUID = 1L;

    public CareSyncException(String message) {
        super(message);
    }

    public CareSyncException(String message, Throwable cause) {
        super(message, cause);
    }
}
