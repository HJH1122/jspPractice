package com.hjh.practice.service.statistics;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.statistics.ContentDailyStat;
import com.hjh.practice.dto.statistics.ContentStatisticsReport;
import com.hjh.practice.dto.statistics.ContentStatisticsSummary;
import com.hjh.practice.dto.statistics.PopularContentStat;
import com.hjh.practice.mapper.statistics.ContentStatisticsMapper;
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
public class ContentStatisticsService {

    private static final DateTimeFormatter DAY_LABEL_FORMAT = DateTimeFormatter.ofPattern("MM/dd");
    private static final DateTimeFormatter DATE_RANGE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    private final ContentStatisticsMapper contentStatisticsMapper;
    private final SiteManagementService siteManagementService;

    public ContentStatisticsService(ContentStatisticsMapper contentStatisticsMapper,
                                    SiteManagementService siteManagementService) {
        this.contentStatisticsMapper = contentStatisticsMapper;
        this.siteManagementService = siteManagementService;
    }

    public ContentStatisticsReport getReport(String siteId,
                                             int days,
                                             String contentType,
                                             Long categoryId,
                                             Long tagId) {
        if (days != 7 && days != 30 && days != 90) {
            throw new IllegalArgumentException("조회 기간은 7일, 30일 또는 90일이어야 합니다.");
        }
        if (!"ALL".equals(contentType) && !"PAGE".equals(contentType) && !"POST".equals(contentType)) {
            throw new IllegalArgumentException("지원하지 않는 콘텐츠 유형입니다.");
        }
        if ((categoryId != null && categoryId < 1) || (tagId != null && tagId < 1)) {
            throw new IllegalArgumentException("카테고리 또는 태그 선택값이 올바르지 않습니다.");
        }
        if ((categoryId != null || tagId != null) && "PAGE".equals(contentType)) {
            contentType = "POST";
        }

        CmsSite site = siteManagementService.getSite(siteId);
        ZoneId zoneId = ZoneId.of(site.getTimezone());
        LocalDate endDate = LocalDate.now(zoneId);
        LocalDate startDate = endDate.minusDays(days - 1L);
        OffsetDateTime startAt = startDate.atStartOfDay(zoneId).toOffsetDateTime();
        OffsetDateTime endAt = endDate.plusDays(1).atStartOfDay(zoneId).toOffsetDateTime();

        ContentStatisticsSummary summary = contentStatisticsMapper.selectSummary(
                siteId, startAt, endAt, contentType, categoryId, tagId);
        if (summary == null) {
            throw new IllegalStateException("콘텐츠 통계 요약을 조회할 수 없습니다.");
        }

        List<ContentDailyStat> groupedStats = contentStatisticsMapper.selectDailyStats(
                siteId, startAt, endAt, site.getTimezone(), contentType, categoryId, tagId);
        Map<LocalDate, Long> countsByDate = new HashMap<>();
        long maximumCount = 0;
        for (ContentDailyStat stat : groupedStats) {
            countsByDate.put(stat.getDate(), stat.getPageViews());
            maximumCount = Math.max(maximumCount, stat.getPageViews());
        }

        List<ContentDailyStat> dailyStats = new ArrayList<>(days);
        for (LocalDate date = startDate; !date.isAfter(endDate); date = date.plusDays(1)) {
            long pageViews = countsByDate.getOrDefault(date, 0L);
            ContentDailyStat stat = new ContentDailyStat();
            stat.setDate(date);
            stat.setLabel(date.format(DAY_LABEL_FORMAT));
            stat.setPageViews(pageViews);
            stat.setPercentage(maximumCount == 0 ? 0 : pageViews * 100.0 / maximumCount);
            dailyStats.add(stat);
        }

        List<PopularContentStat> popularContents = contentStatisticsMapper.selectPopularContents(
                siteId, startAt, endAt, contentType, categoryId, tagId);
        String dateRange = startDate.format(DATE_RANGE_FORMAT) + " ~ " + endDate.format(DATE_RANGE_FORMAT);
        return new ContentStatisticsReport(summary, dailyStats, popularContents, dateRange);
    }
}
