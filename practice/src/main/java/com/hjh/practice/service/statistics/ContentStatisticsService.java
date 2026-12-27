package com.hjh.practice.service.statistics;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.statistics.ContentDailyStat;
import com.hjh.practice.dto.statistics.ContentStatComparison;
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

    private static final int POPULAR_PAGE_SIZE = 10;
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
                                             Long tagId,
                                             int requestedPage,
                                             String sortBy,
                                             String sortDirection) {
        validateFilters(days, contentType, categoryId, tagId);
        Sort sort = validateSort(sortBy, sortDirection);
        DateRange range = dateRange(siteId, days);
        DateRange previousRange = previousDateRange(range, days);

        ContentStatisticsSummary summary = contentStatisticsMapper.selectSummary(
                siteId, range.startAt(), range.endAt(), contentType, categoryId, tagId);
        if (summary == null) {
            throw new IllegalStateException("콘텐츠 통계 요약을 조회할 수 없습니다.");
        }
        ContentStatisticsSummary previousSummary = contentStatisticsMapper.selectSummary(
                siteId, previousRange.startAt(), previousRange.endAt(), contentType, categoryId, tagId);
        if (previousSummary == null) {
            throw new IllegalStateException("이전 기간 콘텐츠 통계 요약을 조회할 수 없습니다.");
        }

        List<ContentDailyStat> groupedStats = contentStatisticsMapper.selectDailyStats(
                siteId, range.startAt(), range.endAt(), range.timeZone(), contentType, categoryId, tagId);
        List<ContentDailyStat> previousGroupedStats = contentStatisticsMapper.selectDailyStats(
                siteId, previousRange.startAt(), previousRange.endAt(), previousRange.timeZone(),
                contentType, categoryId, tagId);
        Map<LocalDate, Long> countsByDate = countsByDate(groupedStats);
        Map<LocalDate, Long> previousCountsByDate = countsByDate(previousGroupedStats);
        long maximumCount = 0;
        for (long pageViews : countsByDate.values()) {
            maximumCount = Math.max(maximumCount, pageViews);
        }
        for (long pageViews : previousCountsByDate.values()) {
            maximumCount = Math.max(maximumCount, pageViews);
        }

        List<ContentDailyStat> dailyStats = new ArrayList<>(days);
        for (int dayOffset = 0; dayOffset < days; dayOffset++) {
            LocalDate date = range.startDate().plusDays(dayOffset);
            LocalDate previousDate = previousRange.startDate().plusDays(dayOffset);
            long pageViews = countsByDate.getOrDefault(date, 0L);
            long previousPageViews = previousCountsByDate.getOrDefault(previousDate, 0L);
            ContentDailyStat stat = new ContentDailyStat();
            stat.setDate(date);
            stat.setLabel(date.format(DAY_LABEL_FORMAT));
            stat.setPageViews(pageViews);
            stat.setPreviousDateLabel(previousDate.format(DAY_LABEL_FORMAT));
            stat.setPreviousPageViews(previousPageViews);
            stat.setPercentage(maximumCount == 0 ? 0 : pageViews * 100.0 / maximumCount);
            stat.setPreviousPercentage(maximumCount == 0 ? 0 : previousPageViews * 100.0 / maximumCount);
            dailyStats.add(stat);
        }

        long popularContentCount = contentStatisticsMapper.countPopularContents(
                siteId, range.startAt(), range.endAt(), contentType, categoryId, tagId);
        int totalPages = (int) Math.ceil((double) popularContentCount / POPULAR_PAGE_SIZE);
        int currentPage = Math.max(1, Math.min(requestedPage, Math.max(totalPages, 1)));
        long offset = (long) (currentPage - 1) * POPULAR_PAGE_SIZE;
        List<PopularContentStat> popularContents = contentStatisticsMapper.selectPopularContents(
                siteId, range.startAt(), range.endAt(), contentType, categoryId, tagId,
                sort.sortBy(), sort.direction(), POPULAR_PAGE_SIZE, offset);
        String dateRange = range.startDate().format(DATE_RANGE_FORMAT)
                + " ~ " + range.endDate().format(DATE_RANGE_FORMAT);
        String previousDateRange = previousRange.startDate().format(DATE_RANGE_FORMAT)
                + " ~ " + previousRange.endDate().format(DATE_RANGE_FORMAT);
        return new ContentStatisticsReport(summary, dailyStats, popularContents, dateRange,
                popularContentCount, currentPage, totalPages, sort.sortBy(), sort.direction(),
                previousSummary, previousDateRange,
                comparison(summary.getTotalViews(), previousSummary.getTotalViews()),
                comparison(summary.getPageViews(), previousSummary.getPageViews()),
                comparison(summary.getPostViews(), previousSummary.getPostViews()),
                comparison(summary.getViewedContentCount(), previousSummary.getViewedContentCount()));
    }

    public List<PopularContentStat> getPopularContentsForExport(String siteId,
                                                                int days,
                                                                String contentType,
                                                                Long categoryId,
                                                                Long tagId,
                                                                String sortBy,
                                                                String sortDirection) {
        validateFilters(days, contentType, categoryId, tagId);
        Sort sort = validateSort(sortBy, sortDirection);
        DateRange range = dateRange(siteId, days);
        return contentStatisticsMapper.selectPopularContentsForExport(
                siteId, range.startAt(), range.endAt(), contentType, categoryId, tagId,
                sort.sortBy(), sort.direction());
    }

    private void validateFilters(int days, String contentType, Long categoryId, Long tagId) {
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
            throw new IllegalArgumentException("카테고리·태그 필터는 게시글 유형에서만 사용할 수 있습니다.");
        }
    }

    private Sort validateSort(String sortBy, String sortDirection) {
        if (!List.of("views", "title", "type", "publishedAt").contains(sortBy)) {
            throw new IllegalArgumentException("지원하지 않는 정렬 기준입니다.");
        }
        if (!"asc".equals(sortDirection) && !"desc".equals(sortDirection)) {
            throw new IllegalArgumentException("지원하지 않는 정렬 방향입니다.");
        }
        return new Sort(sortBy, sortDirection);
    }

    private DateRange dateRange(String siteId, int days) {
        CmsSite site = siteManagementService.getSite(siteId);
        ZoneId zoneId = ZoneId.of(site.getTimezone());
        LocalDate endDate = LocalDate.now(zoneId);
        LocalDate startDate = endDate.minusDays(days - 1L);
        return new DateRange(startDate, endDate,
                startDate.atStartOfDay(zoneId).toOffsetDateTime(),
                endDate.plusDays(1).atStartOfDay(zoneId).toOffsetDateTime(),
                site.getTimezone());
    }

    private DateRange previousDateRange(DateRange currentRange, int days) {
        LocalDate previousEndDate = currentRange.startDate().minusDays(1);
        LocalDate previousStartDate = previousEndDate.minusDays(days - 1L);
        ZoneId zoneId = ZoneId.of(currentRange.timeZone());
        return new DateRange(previousStartDate, previousEndDate,
                previousStartDate.atStartOfDay(zoneId).toOffsetDateTime(),
                previousEndDate.plusDays(1).atStartOfDay(zoneId).toOffsetDateTime(),
                currentRange.timeZone());
    }

    private Map<LocalDate, Long> countsByDate(List<ContentDailyStat> stats) {
        Map<LocalDate, Long> counts = new HashMap<>();
        for (ContentDailyStat stat : stats) {
            counts.put(stat.getDate(), stat.getPageViews());
        }
        return counts;
    }

    private ContentStatComparison comparison(long currentValue, long previousValue) {
        return new ContentStatComparison(currentValue, previousValue);
    }

    private record DateRange(LocalDate startDate,
                             LocalDate endDate,
                             OffsetDateTime startAt,
                             OffsetDateTime endAt,
                             String timeZone) {
    }

    private record Sort(String sortBy, String direction) {
    }
}
