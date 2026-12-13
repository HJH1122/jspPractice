package com.hjh.practice.mapper.admin;

import com.hjh.practice.dto.admin.AdminNotificationSettings;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface AdminNotificationSettingsMapper {

    AdminNotificationSettings selectSettings(@Param("username") String username);

    int saveSettings(@Param("settings") AdminNotificationSettings settings);
}
