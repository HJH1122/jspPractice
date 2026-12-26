package com.hjh.practice.dto.statistics;

import java.util.List;

public class ContentStatisticsReport {

    private final ContentStatisticsSummary summary;
    private final List<ContentDailyStat> dailyStats;
    private final List<PopularContentStat> popularContents;
    private final String dateRange;
    private final long popularContentCount;
    private final int currentPage;
    private final int totalPages;
    private final String sortBy;
    private final String sortDirection;

    public ContentStatisticsReport(ContentStatisticsSummary summary,
                                   List<ContentDailyStat> dailyStats,
                                   List<PopularContentStat> popularContents,
                                   String dateRange,
                                   long popularContentCount,
                                   int currentPage,
                                   int totalPages,
                                   String sortBy,
                                   String sortDirection) {
        this.summary = summary;
        this.dailyStats = dailyStats;
        this.popularContents = popularContents;
        this.dateRange = dateRange;
        this.popularContentCount = popularContentCount;
        this.currentPage = currentPage;
        this.totalPages = totalPages;
        this.sortBy = sortBy;
        this.sortDirection = sortDirection;
    }

    public ContentStatisticsSummary getSummary() {
        return summary;
    }

    public List<ContentDailyStat> getDailyStats() {
        return dailyStats;
    }

    public List<PopularContentStat> getPopularContents() {
        return popularContents;
    }

    public String getDateRange() {
        return dateRange;
    }

    public long getPopularContentCount() {
        return popularContentCount;
    }

    public int getCurrentPage() {
        return currentPage;
    }

    public int getTotalPages() {
        return totalPages;
    }

    public String getSortBy() {
        return sortBy;
    }

    public String getSortDirection() {
        return sortDirection;
    }

    public boolean isHasPreviousPage() {
        return currentPage > 1;
    }

    public boolean isHasNextPage() {
        return currentPage < totalPages;
    }
}
