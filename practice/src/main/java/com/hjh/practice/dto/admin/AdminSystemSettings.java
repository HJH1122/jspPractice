package com.hjh.practice.dto.admin;

import java.util.ArrayList;
import java.util.List;

public class AdminSystemSettings {

    private String systemName;
    private String defaultLanguage;
    private String defaultTimezone;
    private Integer maxUploadSizeMb;
    private List<String> allowedUploadExtensions = new ArrayList<>();
    private String allowedUploadExtensionsCsv;

    public String getSystemName() {
        return systemName;
    }

    public void setSystemName(String systemName) {
        this.systemName = systemName;
    }

    public String getDefaultLanguage() {
        return defaultLanguage;
    }

    public void setDefaultLanguage(String defaultLanguage) {
        this.defaultLanguage = defaultLanguage;
    }

    public String getDefaultTimezone() {
        return defaultTimezone;
    }

    public void setDefaultTimezone(String defaultTimezone) {
        this.defaultTimezone = defaultTimezone;
    }

    public Integer getMaxUploadSizeMb() {
        return maxUploadSizeMb;
    }

    public void setMaxUploadSizeMb(Integer maxUploadSizeMb) {
        this.maxUploadSizeMb = maxUploadSizeMb;
    }

    public List<String> getAllowedUploadExtensions() {
        return allowedUploadExtensions;
    }

    public void setAllowedUploadExtensions(List<String> allowedUploadExtensions) {
        this.allowedUploadExtensions = allowedUploadExtensions == null
                ? new ArrayList<>()
                : new ArrayList<>(allowedUploadExtensions);
    }

    public boolean isUploadExtensionAllowed(String extension) {
        return allowedUploadExtensions.contains(extension);
    }

    public String getAllowedUploadExtensionsCsv() {
        if (allowedUploadExtensionsCsv != null) {
            return allowedUploadExtensionsCsv;
        }
        return String.join(",", allowedUploadExtensions);
    }

    public void setAllowedUploadExtensionsCsv(String allowedUploadExtensionsCsv) {
        this.allowedUploadExtensionsCsv = allowedUploadExtensionsCsv;
    }
}
