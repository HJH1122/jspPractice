package com.hjh.practice.service.statistics;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.statistics.VisitorDailyStat;
import com.hjh.practice.mapper.statistics.VisitorStatisticsMapper;
import com.hjh.practice.service.site.SiteManagementService;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class VisitorStatisticsService {

    private static final DateTimeFormatter LABEL_FORMAT = DateTimeFormatter.ofPattern("MM/dd");

    private final VisitorStatisticsMapper visitorStatisticsMapper;
    private final SiteManagementService siteManagementService;

    public VisitorStatisticsService(VisitorStatisticsMapper visitorStatisticsMapper,
                                    SiteManagementService siteManagementService) {
        this.visitorStatisticsMapper = visitorStatisticsMapper;
        this.siteManagementService = siteManagementService;
    }

    public void recordVisit(String siteId, String visitorKey, String pagePath) {
        visitorStatisticsMapper.insertVisit(siteId, visitorKey, pagePath);
    }

    public List<VisitorDailyStat> getDailyStats(String siteId, int days) {
        if (days < 1 || days > 366) {
            throw new IllegalArgumentException("조회 기간은 1일부터 366일까지 선택할 수 있습니다.");
        }

        CmsSite site = siteManagementService.getSite(siteId);
        ZoneId zoneId = ZoneId.of(site.getTimezone());
        LocalDate endDate = LocalDate.now(zoneId);
        LocalDate startDate = endDate.minusDays(days - 1L);
        OffsetDateTime startAt = startDate.atStartOfDay(zoneId).toOffsetDateTime();
        OffsetDateTime endAt = endDate.plusDays(1).atStartOfDay(zoneId).toOffsetDateTime();
        List<VisitorDailyStat> totals = visitorStatisticsMapper.selectDailyStats(
                siteId, startAt, endAt, site.getTimezone());
        Map<LocalDate, VisitorDailyStat> byDate = new HashMap<>();
        for (VisitorDailyStat stat : totals) {
            byDate.put(stat.getDate(), stat);
        }

        List<VisitorDailyStat> dailyStats = new ArrayList<>(days);
        for (LocalDate date = startDate; !date.isAfter(endDate); date = date.plusDays(1)) {
            VisitorDailyStat stat = byDate.get(date);
            VisitorDailyStat dailyStat = new VisitorDailyStat();
            dailyStat.setDate(date);
            dailyStat.setLabel(date.format(LABEL_FORMAT));
            dailyStat.setVisitors(stat == null ? 0 : stat.getVisitors());
            dailyStat.setPageViews(stat == null ? 0 : stat.getPageViews());
            dailyStats.add(dailyStat);
        }
        return dailyStats;
    }
}
