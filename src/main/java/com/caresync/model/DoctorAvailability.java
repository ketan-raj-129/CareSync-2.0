package com.caresync.model;

import java.io.Serializable;
import java.sql.Date;
import java.sql.Time;

/**
 * DoctorAvailability represents open working slots for a doctor.
 */
public class DoctorAvailability implements Serializable {
    private static final long serialVersionUID = 1L;

    private int availabilityId;
    private int doctorId;
    private Date availableDate;
    private Time startTime;
    private Time endTime;
    private boolean isAvailable;

    public DoctorAvailability() {
    }

    public DoctorAvailability(int availabilityId, int doctorId, Date availableDate, Time startTime, Time endTime, boolean isAvailable) {
        this.availabilityId = availabilityId;
        this.doctorId = doctorId;
        this.availableDate = availableDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.isAvailable = isAvailable;
    }

    public int getAvailabilityId() {
        return availabilityId;
    }

    public void setAvailabilityId(int availabilityId) {
        this.availabilityId = availabilityId;
    }

    public int getDoctorId() {
        return doctorId;
    }

    public void setDoctorId(int doctorId) {
        this.doctorId = doctorId;
    }

    public Date getAvailableDate() {
        return availableDate;
    }

    public void setAvailableDate(Date availableDate) {
        this.availableDate = availableDate;
    }

    public Time getStartTime() {
        return startTime;
    }

    public void setStartTime(Time startTime) {
        this.startTime = startTime;
    }

    public Time getEndTime() {
        return endTime;
    }

    public void setEndTime(Time endTime) {
        this.endTime = endTime;
    }

    public boolean isAvailable() {
        return isAvailable;
    }

    public void setAvailable(boolean available) {
        isAvailable = available;
    }
}
