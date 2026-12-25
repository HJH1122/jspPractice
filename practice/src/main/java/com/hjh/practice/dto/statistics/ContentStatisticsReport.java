package com.hjh.practice.dto.statistics;

import java.util.List;

public class ContentStatisticsReport {

    private final ContentStatisticsSummary summary;
    private final List<ContentDailyStat> dailyStats;
    private final List<PopularContentStat> popularContents;
    private final String dateRange;

    public ContentStatisticsReport(ContentStatisticsSummary summary,
                                   List<ContentDailyStat> dailyStats,
                                   List<PopularContentStat> popularContents,
                                   String dateRange) {
        this.summary = summary;
        this.dailyStats = dailyStats;
        this.popularContents = popularContents;
        this.dateRange = dateRange;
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
}
