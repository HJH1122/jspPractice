package com.hjh.practice.dto.admin;

public class AdminNotificationSettings {

    private String username;
    private boolean commentNotifications;
    private boolean publishingNotifications;
    private boolean mediaNotifications;

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public boolean isCommentNotifications() {
        return commentNotifications;
    }

    public void setCommentNotifications(boolean commentNotifications) {
        this.commentNotifications = commentNotifications;
    }

    public boolean isPublishingNotifications() {
        return publishingNotifications;
    }

    public void setPublishingNotifications(boolean publishingNotifications) {
        this.publishingNotifications = publishingNotifications;
    }

    public boolean isMediaNotifications() {
        return mediaNotifications;
    }

    public void setMediaNotifications(boolean mediaNotifications) {
        this.mediaNotifications = mediaNotifications;
    }
}
