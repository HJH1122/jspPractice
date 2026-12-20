package com.hjh.practice.service.statistics;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.statistics.VisitorBreakdownStat;
import com.hjh.practice.dto.statistics.VisitorDailyStat;
import com.hjh.practice.mapper.statistics.VisitorStatisticsMapper;
import com.hjh.practice.service.site.SiteManagementService;
import org.springframework.stereotype.Service;

import java.net.URI;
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
    private static final List<BreakdownDefinition> REFERRER_TYPES = List.of(
            new BreakdownDefinition("SEARCH", "검색 엔진", "검색 서비스를 통한 유입", "#2271b1"),
            new BreakdownDefinition("DIRECT", "직접 방문", "주소 입력 또는 즐겨찾기", "#00a32a"),
            new BreakdownDefinition("EXTERNAL", "외부 링크", "다른 사이트에서 연결", "#dba617"),
            new BreakdownDefinition("INTERNAL", "내부 이동", "사이트 내부 페이지 이동", "#72a8d2"),
            new BreakdownDefinition("UNKNOWN", "알 수 없음", "분류할 수 없는 유입", "#8c8f94"));
    private static final List<BreakdownDefinition> DEVICE_TYPES = List.of(
            new BreakdownDefinition("MOBILE", "모바일", "휴대전화", "#2271b1"),
            new BreakdownDefinition("DESKTOP", "데스크톱", "PC 브라우저", "#00a32a"),
            new BreakdownDefinition("TABLET", "태블릿", "태블릿 기기", "#dba617"),
            new BreakdownDefinition("UNKNOWN", "알 수 없음", "기기를 확인할 수 없음", "#8c8f94"));

    private final VisitorStatisticsMapper visitorStatisticsMapper;
    private final SiteManagementService siteManagementService;

    public VisitorStatisticsService(VisitorStatisticsMapper visitorStatisticsMapper,
                                    SiteManagementService siteManagementService) {
        this.visitorStatisticsMapper = visitorStatisticsMapper;
        this.siteManagementService = siteManagementService;
    }

    public void recordVisit(String siteId,
                            String visitorKey,
                            String pagePath,
                            String referrer,
                            String requestHost,
                            String userAgent) {
        visitorStatisticsMapper.insertVisit(siteId, visitorKey, pagePath,
                classifyReferrer(referrer, requestHost), classifyDevice(userAgent));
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

    public List<VisitorBreakdownStat> getReferrerStats(String siteId, int days) {
        return getBreakdown(siteId, days, REFERRER_TYPES, true);
    }

    public List<VisitorBreakdownStat> getDeviceStats(String siteId, int days) {
        return getBreakdown(siteId, days, DEVICE_TYPES, false);
    }

    private List<VisitorBreakdownStat> getBreakdown(String siteId,
                                                     int days,
                                                     List<BreakdownDefinition> definitions,
                                                     boolean referrers) {
        if (days < 1 || days > 366) {
            throw new IllegalArgumentException("조회 기간은 1일부터 366일까지 선택할 수 있습니다.");
        }

        CmsSite site = siteManagementService.getSite(siteId);
        ZoneId zoneId = ZoneId.of(site.getTimezone());
        LocalDate endDate = LocalDate.now(zoneId);
        LocalDate startDate = endDate.minusDays(days - 1L);
        OffsetDateTime startAt = startDate.atStartOfDay(zoneId).toOffsetDateTime();
        OffsetDateTime endAt = endDate.plusDays(1).atStartOfDay(zoneId).toOffsetDateTime();
        List<VisitorBreakdownStat> groupedStats = referrers
                ? visitorStatisticsMapper.selectReferrerStats(siteId, startAt, endAt)
                : visitorStatisticsMapper.selectDeviceStats(siteId, startAt, endAt);

        Map<String, Long> counts = new HashMap<>();
        long total = 0;
        for (VisitorBreakdownStat stat : groupedStats) {
            counts.put(stat.getCategory(), stat.getCount());
            total += stat.getCount();
        }

        List<VisitorBreakdownStat> result = new ArrayList<>(definitions.size());
        for (BreakdownDefinition definition : definitions) {
            VisitorBreakdownStat stat = new VisitorBreakdownStat();
            stat.setCategory(definition.category());
            stat.setLabel(definition.label());
            stat.setDescription(definition.description());
            stat.setColor(definition.color());
            long count = counts.getOrDefault(definition.category(), 0L);
            stat.setCount(count);
            stat.setPercentage(total == 0 ? 0 : Math.round(count * 1000.0 / total) / 10.0);
            result.add(stat);
        }
        return result;
    }

    private String classifyReferrer(String referrer, String requestHost) {
        if (referrer == null || referrer.isBlank()) {
            return "DIRECT";
        }

        String referrerHost;
        try {
            referrerHost = URI.create(referrer).getHost();
        } catch (IllegalArgumentException exception) {
            return "UNKNOWN";
        }
        if (referrerHost == null || referrerHost.isBlank()) {
            return "UNKNOWN";
        }

        referrerHost = referrerHost.toLowerCase(java.util.Locale.ROOT);
        if (isSearchEngine(referrerHost)) {
            return "SEARCH";
        }
        if (requestHost != null && referrerHost.equals(requestHost.toLowerCase(java.util.Locale.ROOT))) {
            return "INTERNAL";
        }
        return "EXTERNAL";
    }

    private boolean isSearchEngine(String host) {
        return isDomainOrSubdomain(host, "google.com")
                || isDomainOrSubdomain(host, "google.co.kr")
                || isDomainOrSubdomain(host, "bing.com")
                || isDomainOrSubdomain(host, "naver.com")
                || isDomainOrSubdomain(host, "daum.net")
                || isDomainOrSubdomain(host, "yahoo.com")
                || isDomainOrSubdomain(host, "duckduckgo.com");
    }

    private boolean isDomainOrSubdomain(String host, String domain) {
        return host.equals(domain) || host.endsWith("." + domain);
    }

    private String classifyDevice(String userAgent) {
        if (userAgent == null || userAgent.isBlank()) {
            return "UNKNOWN";
        }
        String normalized = userAgent.toLowerCase(java.util.Locale.ROOT);
        if (normalized.contains("ipad") || normalized.contains("tablet")
                || normalized.contains("kindle") || normalized.contains("silk")) {
            return "TABLET";
        }
        if (normalized.contains("mobile") || normalized.contains("iphone")
                || normalized.contains("ipod") || normalized.contains("android")) {
            return "MOBILE";
        }
        return "DESKTOP";
    }

    private record BreakdownDefinition(String category, String label, String description, String color) {
    }
}
