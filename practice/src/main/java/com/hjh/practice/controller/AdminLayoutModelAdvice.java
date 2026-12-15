package com.hjh.practice.controller;

import com.hjh.practice.service.admin.AdminSystemSettingsService;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

@ControllerAdvice
public class AdminLayoutModelAdvice {

    private final AdminSystemSettingsService adminSystemSettingsService;

    public AdminLayoutModelAdvice(AdminSystemSettingsService adminSystemSettingsService) {
        this.adminSystemSettingsService = adminSystemSettingsService;
    }

    @ModelAttribute
    public void addSystemName(Model model) {
        model.addAttribute("systemName", adminSystemSettingsService.getSettings().getSystemName());
    }
}
