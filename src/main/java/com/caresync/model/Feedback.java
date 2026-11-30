package com.caresync.model;

import java.sql.Timestamp;

/**
 * Model representing visitor or patient feedback on CareSync healthcare services.
 */
public class Feedback {
    private int feedbackId;
    private String name;
    private String email;
    private String category;
    private int rating;
    private String message;
    private boolean isReviewed;
    private boolean isPublic;
    private String ipAddress;
    private Timestamp createdAt;

    public Feedback() {}

    public Feedback(String name, String email, String category, int rating, String message, String ipAddress) {
        this.name = name;
        this.email = email;
        this.category = category;
        this.rating = rating;
        this.message = message;
        this.ipAddress = ipAddress;
        this.isReviewed = false;
        this.isPublic = false;
    }

    public int getFeedbackId() {
        return feedbackId;
    }

    public void setFeedbackId(int feedbackId) {
        this.feedbackId = feedbackId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public boolean isReviewed() {
        return isReviewed;
    }

    public void setReviewed(boolean reviewed) {
        isReviewed = reviewed;
    }

    public boolean isPublic() {
        return isPublic;
    }

    public void setPublic(boolean aPublic) {
        isPublic = aPublic;
    }

    public String getIpAddress() {
        return ipAddress;
    }

    public void setIpAddress(String ipAddress) {
        this.ipAddress = ipAddress;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
