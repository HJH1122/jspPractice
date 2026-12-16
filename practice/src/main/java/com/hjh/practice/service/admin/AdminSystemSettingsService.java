package com.hjh.practice.service.admin;

import com.hjh.practice.dto.admin.AdminSystemSettings;
import com.hjh.practice.mapper.admin.AdminSystemSettingsMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
public class AdminSystemSettingsService {

    private static final Set<String> SUPPORTED_LANGUAGES = Set.of("ko-KR", "en-US");
    private static final Set<String> SUPPORTED_TIMEZONES = Set.of("Asia/Seoul", "UTC");
    private static final Set<Integer> SUPPORTED_UPLOAD_SIZES_MB = Set.of(10, 20, 50);
    private static final List<String> DEFAULT_UPLOAD_EXTENSIONS = List.of(
            "jpg", "jpeg", "png", "gif", "webp", "svg",
            "mp4", "webm", "mov", "avi",
            "pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt");
    private static final Set<String> SUPPORTED_UPLOAD_EXTENSIONS =
            Set.copyOf(DEFAULT_UPLOAD_EXTENSIONS);

    private final AdminSystemSettingsMapper settingsMapper;

    public AdminSystemSettingsService(AdminSystemSettingsMapper settingsMapper) {
        this.settingsMapper = settingsMapper;
    }

    public AdminSystemSettings getSettings() {
        AdminSystemSettings settings = settingsMapper.selectSettings();
        if (settings != null) {
            settings.setAllowedUploadExtensions(parseExtensions(settings.getAllowedUploadExtensionsCsv()));
            return settings;
        }

        AdminSystemSettings defaults = new AdminSystemSettings();
        defaults.setSystemName("Practice CMS");
        defaults.setDefaultLanguage("ko-KR");
        defaults.setDefaultTimezone("Asia/Seoul");
        defaults.setMaxUploadSizeMb(50);
        defaults.setAllowedUploadExtensions(DEFAULT_UPLOAD_EXTENSIONS);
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
        Integer maxUploadSizeMb = settings.getMaxUploadSizeMb();
        if (maxUploadSizeMb == null || !SUPPORTED_UPLOAD_SIZES_MB.contains(maxUploadSizeMb)) {
            throw new IllegalArgumentException("최대 업로드 크기를 선택해 주세요.");
        }
        settings.setAllowedUploadExtensions(normalizeExtensions(settings.getAllowedUploadExtensions()));
        settings.setAllowedUploadExtensionsCsv(String.join(",", settings.getAllowedUploadExtensions()));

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

    private List<String> normalizeExtensions(List<String> extensions) {
        if (extensions == null || extensions.isEmpty()) {
            throw new IllegalArgumentException("업로드 형식을 하나 이상 선택해 주세요.");
        }

        LinkedHashSet<String> normalizedExtensions = new LinkedHashSet<>();
        for (String extension : extensions) {
            String normalized = extension == null ? "" : extension.trim().toLowerCase(Locale.ROOT);
            if (!SUPPORTED_UPLOAD_EXTENSIONS.contains(normalized)) {
                throw new IllegalArgumentException("지원하지 않는 업로드 형식이 포함되어 있습니다.");
            }
            normalizedExtensions.add(normalized);
        }
        return new ArrayList<>(normalizedExtensions);
    }

    private List<String> parseExtensions(String extensionsCsv) {
        if (extensionsCsv == null || extensionsCsv.isBlank()) {
            throw new IllegalStateException("저장된 업로드 형식 설정이 비어 있습니다.");
        }
        return normalizeExtensions(List.of(extensionsCsv.split(",", -1)));
    }
}
