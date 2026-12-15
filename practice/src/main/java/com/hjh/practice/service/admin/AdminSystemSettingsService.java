package com.hjh.practice.service.admin;

import com.hjh.practice.dto.admin.AdminSystemSettings;
import com.hjh.practice.mapper.admin.AdminSystemSettingsMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Set;

@Service
public class AdminSystemSettingsService {

    private static final Set<String> SUPPORTED_LANGUAGES = Set.of("ko-KR", "en-US");
    private static final Set<String> SUPPORTED_TIMEZONES = Set.of("Asia/Seoul", "UTC");

    private final AdminSystemSettingsMapper settingsMapper;

    public AdminSystemSettingsService(AdminSystemSettingsMapper settingsMapper) {
        this.settingsMapper = settingsMapper;
    }

    public AdminSystemSettings getSettings() {
        AdminSystemSettings settings = settingsMapper.selectSettings();
        if (settings != null) {
            return settings;
        }

        AdminSystemSettings defaults = new AdminSystemSettings();
        defaults.setSystemName("Practice CMS");
        defaults.setDefaultLanguage("ko-KR");
        defaults.setDefaultTimezone("Asia/Seoul");
        return defaults;
    }

    @Transactional
    public void saveSettings(AdminSystemSettings settings) {
        if (settings == null) {
            throw new IllegalArgumentException("시스템 설정 정보가 없습니다.");
        }

        settings.setSystemName(normalizeSystemName(settings.getSystemName()));
        settings.setDefaultLanguage(normalizeOption(
                settings.getDefaultLanguage(), SUPPORTED_LANGUAGES, "기본 언어를 선택해 주세요."));
        settings.setDefaultTimezone(normalizeOption(
                settings.getDefaultTimezone(), SUPPORTED_TIMEZONES, "기본 시간대를 선택해 주세요."));

        if (settingsMapper.saveSettings(settings) != 1) {
            throw new IllegalStateException("시스템 설정을 저장하지 못했습니다.");
        }
    }

    private String normalizeSystemName(String systemName) {
        String normalized = systemName == null ? "" : systemName.trim();
        if (normalized.isEmpty()) {
            throw new IllegalArgumentException("시스템 이름을 입력해 주세요.");
        }
        if (normalized.length() > 100) {
            throw new IllegalArgumentException("시스템 이름은 100자 이내로 입력해 주세요.");
        }
        return normalized;
    }

    private String normalizeOption(String value, Set<String> supportedValues, String errorMessage) {
        String normalized = value == null ? "" : value.trim();
        if (!supportedValues.contains(normalized)) {
            throw new IllegalArgumentException(errorMessage);
        }
        return normalized;
    }
}
