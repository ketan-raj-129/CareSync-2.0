package com.caresync.exception;

public class AuthenticationException extends CareSyncException {
    private static final long serialVersionUID = 1L;

    public AuthenticationException(String message) {
        super(message);
    }
}
