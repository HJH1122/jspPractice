package com.hjh.practice.service.admin;

import com.hjh.practice.dto.admin.AdminNotificationSettings;
import com.hjh.practice.mapper.admin.AdminNotificationSettingsMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AdminNotificationSettingsService {

    private final AdminNotificationSettingsMapper settingsMapper;

    public AdminNotificationSettingsService(AdminNotificationSettingsMapper settingsMapper) {
        this.settingsMapper = settingsMapper;
    }

    public AdminNotificationSettings getSettings(String username) {
        String normalizedUsername = requireUsername(username);
        AdminNotificationSettings settings = settingsMapper.selectSettings(normalizedUsername);
        if (settings != null) {
            return settings;
        }

        AdminNotificationSettings defaults = new AdminNotificationSettings();
        defaults.setUsername(normalizedUsername);
        defaults.setCommentNotifications(true);
        defaults.setPublishingNotifications(true);
        defaults.setMediaNotifications(false);
        return defaults;
    }

    @Transactional
    public void saveSettings(String username, AdminNotificationSettings settings) {
        if (settings == null) {
            throw new IllegalArgumentException("알림 설정 정보가 없습니다.");
        }
        settings.setUsername(requireUsername(username));
        if (settingsMapper.saveSettings(settings) != 1) {
            throw new IllegalStateException("관리자 알림 설정을 저장하지 못했습니다.");
        }
    }

    private String requireUsername(String username) {
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("로그인한 관리자 계정을 확인할 수 없습니다.");
        }
        return username.trim();
    }
}
