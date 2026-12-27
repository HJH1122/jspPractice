package com.hjh.practice.dto.statistics;

import java.util.Locale;

public class ContentStatComparison {

    private final long currentValue;
    private final long previousValue;

    public ContentStatComparison(long currentValue, long previousValue) {
        this.currentValue = currentValue;
        this.previousValue = previousValue;
    }

    public long getDifference() {
        return currentValue - previousValue;
    }

    public Double getPercentChange() {
        if (previousValue == 0) {
            return null;
        }
        return getDifference() * 100.0 / previousValue;
    }

    public String getChangeLabel() {
        Double percentChange = getPercentChange();
        if (percentChange == null) {
            return currentValue == 0 ? "이전 기간 조회 0건" : "이전 기간 대비 신규 발생";
        }
        if (percentChange == 0) {
            return "이전 기간과 동일";
        }
        return "이전 기간 대비 " + String.format(Locale.ROOT, "%.1f%% %s", Math.abs(percentChange),
                percentChange > 0 ? "증가" : "감소");
    }

    public String getTrendCssClass() {
        if (getPercentChange() == null || getPercentChange() == 0) {
            return "trend-neutral";
        }
        return getPercentChange() > 0 ? "trend-up" : "trend-down";
    }
}
