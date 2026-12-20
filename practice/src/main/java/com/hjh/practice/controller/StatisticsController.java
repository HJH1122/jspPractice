package com.hjh.practice.controller;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.statistics.VisitorDailyStat;
import com.hjh.practice.service.site.SiteManagementService;
import com.hjh.practice.service.statistics.VisitorStatisticsService;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;

@Controller
public class StatisticsController {

    private final VisitorStatisticsService visitorStatisticsService;
    private final SiteManagementService siteManagementService;

    public StatisticsController(VisitorStatisticsService visitorStatisticsService,
                                SiteManagementService siteManagementService) {
        this.visitorStatisticsService = visitorStatisticsService;
        this.siteManagementService = siteManagementService;
    }

    @GetMapping("/statistics/visitors")
    public String visitorStatistics(Model model, HttpSession session) {
        String siteId = resolveSiteId(session);
        List<VisitorDailyStat> monthlyStats = visitorStatisticsService.getDailyStats(siteId, 30);
        List<VisitorDailyStat> weeklyStats = monthlyStats.subList(monthlyStats.size() - 7, monthlyStats.size());
        VisitorDailyStat today = monthlyStats.get(monthlyStats.size() - 1);
        VisitorDailyStat yesterday = monthlyStats.get(monthlyStats.size() - 2);

        model.addAttribute("dailyVisitorLabels", labels(weeklyStats));
        model.addAttribute("dailyVisitorValues", visitorCounts(weeklyStats));
        model.addAttribute("monthlyVisitorLabels", labels(monthlyStats));
        model.addAttribute("monthlyVisitorValues", visitorCounts(monthlyStats));
        model.addAttribute("weekDateRange", dateRange(weeklyStats));
        model.addAttribute("monthDateRange", dateRange(monthlyStats));
        model.addAttribute("todayVisitors", today.getVisitors());
        model.addAttribute("todayPageViews", today.getPageViews());
        model.addAttribute("visitorChange", percentageChange(today.getVisitors(), yesterday.getVisitors()));
        model.addAttribute("pageViewChange", percentageChange(today.getPageViews(), yesterday.getPageViews()));
        model.addAttribute("referrerStats", visitorStatisticsService.getReferrerStats(siteId, 30));
        model.addAttribute("deviceStats", visitorStatisticsService.getDeviceStats(siteId, 30));
        return "visitor-statistics";
    }

    private String resolveSiteId(HttpSession session) {
        List<CmsSite> sites = siteManagementService.getSites();
        Object selectedSiteId = session.getAttribute("selectedSiteId");
        if (selectedSiteId instanceof String siteId
                && sites.stream().anyMatch(site -> site.getSiteId().equals(siteId))) {
            return siteId;
        }

        String defaultSiteId = sites.stream()
                .filter(CmsSite::isDefaultSite)
                .map(CmsSite::getSiteId)
                .findFirst()
                .orElseThrow(() -> new IllegalStateException("기본 사이트를 찾을 수 없습니다."));
        session.setAttribute("selectedSiteId", defaultSiteId);
        return defaultSiteId;
    }

    private List<String> labels(List<VisitorDailyStat> stats) {
        return stats.stream().map(VisitorDailyStat::getLabel).toList();
    }

    private List<Long> visitorCounts(List<VisitorDailyStat> stats) {
        return stats.stream().map(VisitorDailyStat::getVisitors).toList();
    }

    private String dateRange(List<VisitorDailyStat> stats) {
        return stats.get(0).getDate() + " ~ " + stats.get(stats.size() - 1).getDate();
    }

    private String percentageChange(long current, long previous) {
        if (previous == 0) {
            return current == 0 ? "변동 없음" : "신규 집계";
        }

        long percentage = Math.round((current - previous) * 100.0 / previous);
        if (percentage > 0) {
            return "▲ " + percentage + "%";
        }
        if (percentage < 0) {
            return "▼ " + Math.abs(percentage) + "%";
        }
        return "변동 없음";
    }
}
