package com.hjh.practice.service.statistics;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.statistics.VisitorBreakdownStat;
import com.hjh.practice.dto.statistics.VisitorDailyStat;
import com.hjh.practice.dto.statistics.VisitorSummaryStat;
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
import java.util.UUID;

@Service
public class VisitorStatisticsService {

    private static final DateTimeFormatter LABEL_FORMAT = DateTimeFormatter.ofPattern("MM/dd");
    private static final List<BreakdownDefinition> REFERRER_TYPES = List.of(
            new BreakdownDefinition("SEARCH", "검색 엔진", "검색 서비스를 통한 유입", "#2271b1"),
            new BreakdownDefinition("DIRECT", "직접 방문", "주소 입력 또는 즐겨찾기", "#00a32a"),
            new BreakdownDefinition("EXTERNAL", "외부 링크", "다른 사이트에서 연결", "#dba617"),
            new BreakdownDefinition("INTERNAL", "내부 이동", "사이트 내부 페이지 이동", "#72a8d2"),
            new BreakdownDefinition("NO_REFERRER", "유입 정보 없음", "브라우저가 유입 주소를 전달하지 않음", "#a0a5aa"),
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

    public void recordVisit(UUID eventToken,
                            String siteId,
                            String visitorKey,
                            String pagePath,
                            String referrer,
                            String requestHost,
                            String userAgent,
                            String clientHintMobile,
                            String clientHintPlatform) {
        visitorStatisticsMapper.insertVisit(eventToken, siteId, visitorKey, pagePath,
                classifyReferrer(referrer, requestHost), classifyDevice(userAgent, clientHintMobile, clientHintPlatform));
    }

    public void recordVisitDuration(UUID eventToken, String visitorKey, int durationSeconds) {
        if (durationSeconds < 0 || durationSeconds > 1800) {
            throw new IllegalArgumentException("페이지 체류시간은 0초부터 30분까지 기록할 수 있습니다.");
        }
        if (visitorStatisticsMapper.updateVisitDuration(eventToken, visitorKey, durationSeconds) != 1) {
            throw new IllegalArgumentException("방문 기록을 찾을 수 없거나 현재 세션의 기록이 아닙니다.");
        }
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

    public VisitorSummaryStat getSummary(String siteId, int days) {
        DateRange range = dateRange(siteId, days);
        return visitorStatisticsMapper.selectSummary(siteId, range.startAt(), range.endAt());
    }

    public List<VisitorBreakdownStat> getHourlyStats(String siteId, int days) {
        DateRange range = dateRange(siteId, days);
        List<VisitorBreakdownStat> groupedStats = visitorStatisticsMapper.selectHourlyStats(
                siteId, range.startAt(), range.endAt(), range.timeZone());
        Map<String, Long> counts = new HashMap<>();
        long maxCount = 0;
        for (VisitorBreakdownStat stat : groupedStats) {
            counts.put(stat.getCategory(), stat.getCount());
            maxCount = Math.max(maxCount, stat.getCount());
        }

        List<VisitorBreakdownStat> result = new ArrayList<>(24);
        for (int hour = 0; hour < 24; hour++) {
            String category = String.format("%02d", hour);
            VisitorBreakdownStat stat = new VisitorBreakdownStat();
            stat.setCategory(category);
            stat.setLabel(category + "시");
            stat.setCount(counts.getOrDefault(category, 0L));
            stat.setPercentage(maxCount == 0 ? 0 : stat.getCount() * 100.0 / maxCount);
            result.add(stat);
        }
        return result;
    }

    public List<VisitorBreakdownStat> getPopularPages(String siteId, int days) {
        DateRange range = dateRange(siteId, days);
        List<VisitorBreakdownStat> stats = visitorStatisticsMapper.selectPopularPages(
                siteId, range.startAt(), range.endAt());
        for (VisitorBreakdownStat stat : stats) {
            stat.setLabel(stat.getCategory());
        }
        return stats;
    }

    private List<VisitorBreakdownStat> getBreakdown(String siteId,
                                                     int days,
                                                     List<BreakdownDefinition> definitions,
                                                     boolean referrers) {
        DateRange range = dateRange(siteId, days);
        List<VisitorBreakdownStat> groupedStats = referrers
                ? visitorStatisticsMapper.selectReferrerStats(siteId, range.startAt(), range.endAt())
                : visitorStatisticsMapper.selectDeviceStats(siteId, range.startAt(), range.endAt());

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

    private DateRange dateRange(String siteId, int days) {
        if (days < 1 || days > 366) {
            throw new IllegalArgumentException("조회 기간은 1일부터 366일까지 선택할 수 있습니다.");
        }
        CmsSite site = siteManagementService.getSite(siteId);
        ZoneId zoneId = ZoneId.of(site.getTimezone());
        LocalDate endDate = LocalDate.now(zoneId);
        LocalDate startDate = endDate.minusDays(days - 1L);
        return new DateRange(
                startDate.atStartOfDay(zoneId).toOffsetDateTime(),
                endDate.plusDays(1).atStartOfDay(zoneId).toOffsetDateTime(),
                site.getTimezone());
    }

    private String classifyReferrer(String referrer, String requestHost) {
        if (referrer == null || referrer.isBlank()) {
            return "NO_REFERRER";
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

        referrerHost = normalizeHost(referrerHost);
        if (isSearchEngine(referrerHost)) {
            return "SEARCH";
        }
        if (requestHost != null && isSameSiteHost(referrerHost, normalizeHost(requestHost))) {
            return "INTERNAL";
        }
        return "EXTERNAL";
    }

    private boolean isSearchEngine(String host) {
        return isDomainOrSubdomain(host, "google.com")
                || isDomainOrSubdomain(host, "google.co.kr")
                || isDomainOrSubdomain(host, "google.co.jp")
                || isDomainOrSubdomain(host, "google.co.uk")
                || isDomainOrSubdomain(host, "google.ca")
                || isDomainOrSubdomain(host, "google.com.au")
                || isDomainOrSubdomain(host, "google.co.in")
                || isDomainOrSubdomain(host, "google.com.br")
                || isDomainOrSubdomain(host, "bing.com")
                || isDomainOrSubdomain(host, "naver.com")
                || isDomainOrSubdomain(host, "daum.net")
                || isDomainOrSubdomain(host, "yahoo.com")
                || isDomainOrSubdomain(host, "duckduckgo.com")
                || isDomainOrSubdomain(host, "yandex.com")
                || isDomainOrSubdomain(host, "yandex.ru")
                || isDomainOrSubdomain(host, "yandex.com.tr");
    }

    private boolean isDomainOrSubdomain(String host, String domain) {
        return host.equals(domain) || host.endsWith("." + domain);
    }

    private String normalizeHost(String host) {
        String normalized = host.toLowerCase(java.util.Locale.ROOT);
        return normalized.startsWith("www.") ? normalized.substring(4) : normalized;
    }

    private boolean isSameSiteHost(String firstHost, String secondHost) {
        if (firstHost.equals(secondHost)) {
            return true;
        }
        return firstHost.endsWith("." + secondHost) || secondHost.endsWith("." + firstHost);
    }

    private String classifyDevice(String userAgent, String clientHintMobile, String clientHintPlatform) {
        if ("?1".equals(clientHintMobile)) {
            return "MOBILE";
        }
        String normalized = userAgent == null ? "" : userAgent.toLowerCase(java.util.Locale.ROOT);
        String platform = clientHintPlatform == null ? "" : clientHintPlatform.toLowerCase(java.util.Locale.ROOT);
        if ("?0".equals(clientHintMobile) && normalized.isBlank()) {
            return platform.contains("android") || platform.contains("ipad") ? "TABLET" : "DESKTOP";
        }
        if (normalized.isBlank() && platform.isBlank()) {
            return "UNKNOWN";
        }
        if (normalized.contains("ipad") || normalized.contains("tablet")
                || normalized.contains("kindle") || normalized.contains("silk")
                || normalized.contains("playbook")
                || (normalized.contains("android") && !normalized.contains("mobile"))
                || platform.contains("ipad") || platform.contains("tablet")) {
            return "TABLET";
        }
        if (normalized.contains("mobile") || normalized.contains("iphone")
                || normalized.contains("ipod") || normalized.contains("windows phone")
                || platform.contains("iphone") || platform.contains("android")) {
            return "MOBILE";
        }
        return "DESKTOP";
    }

    private record BreakdownDefinition(String category, String label, String description, String color) {
    }

    private record DateRange(OffsetDateTime startAt, OffsetDateTime endAt, String timeZone) {
    }
}
