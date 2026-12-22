package com.hjh.practice.dto.statistics;

public class VisitorSummaryStat {

    private long visitors;
    private long pageViews;
    private Double averageDurationSeconds;
    private double bounceRate;

    public long getVisitors() {
        return visitors;
    }

    public void setVisitors(long visitors) {
        this.visitors = visitors;
    }

    public long getPageViews() {
        return pageViews;
    }

    public void setPageViews(long pageViews) {
        this.pageViews = pageViews;
    }

    public Double getAverageDurationSeconds() {
        return averageDurationSeconds;
    }

    public void setAverageDurationSeconds(Double averageDurationSeconds) {
        this.averageDurationSeconds = averageDurationSeconds;
    }

    public double getBounceRate() {
        return bounceRate;
    }

    public void setBounceRate(double bounceRate) {
        this.bounceRate = bounceRate;
    }

    public String getAverageDurationDisplay() {
        if (averageDurationSeconds == null) {
            return "수집 중";
        }
        long totalSeconds = Math.round(averageDurationSeconds);
        return String.format("%02d:%02d", totalSeconds / 60, totalSeconds % 60);
    }
}
