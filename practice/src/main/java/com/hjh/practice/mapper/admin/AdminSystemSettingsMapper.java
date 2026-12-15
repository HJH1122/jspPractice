package com.hjh.practice.mapper.admin;

import com.hjh.practice.dto.admin.AdminSystemSettings;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface AdminSystemSettingsMapper {

    AdminSystemSettings selectSettings();

    int saveSettings(AdminSystemSettings settings);
}
