package com.hjh.practice.service.site;

import com.hjh.practice.dto.site.SitePopup;
import com.hjh.practice.mapper.site.SitePopupMapper;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class SitePopupService {

    private final SitePopupMapper sitePopupMapper;

    public SitePopupService(SitePopupMapper sitePopupMapper) {
        this.sitePopupMapper = sitePopupMapper;
    }

    public List<SitePopup> getPopups(String siteId) {
        return sitePopupMapper.selectPopups(siteId);
    }
}
