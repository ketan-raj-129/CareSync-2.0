package com.caresync.exception;

public class ValidationException extends CareSyncException {
    private static final long serialVersionUID = 1L;

    public ValidationException(String message) {
        super(message);
    }
}
