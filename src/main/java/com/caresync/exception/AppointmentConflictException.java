package com.caresync.exception;

public class AppointmentConflictException extends CareSyncException {
    private static final long serialVersionUID = 1L;

    public AppointmentConflictException(String message) {
        super(message);
    }
}
