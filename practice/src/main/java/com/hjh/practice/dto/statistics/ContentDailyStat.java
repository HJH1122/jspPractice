package com.hjh.practice.dto.statistics;

import java.time.LocalDate;

public class ContentDailyStat {

    private LocalDate date;
    private String label;
    private long pageViews;
    private double percentage;
    private String previousDateLabel;
    private long previousPageViews;
    private double previousPercentage;

    public LocalDate getDate() {
        return date;
    }

    public void setDate(LocalDate date) {
        this.date = date;
    }

    public String getLabel() {
        return label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public long getPageViews() {
        return pageViews;
    }

    public void setPageViews(long pageViews) {
        this.pageViews = pageViews;
    }

    public double getPercentage() {
        return percentage;
    }

    public void setPercentage(double percentage) {
        this.percentage = percentage;
    }

    public String getPreviousDateLabel() {
        return previousDateLabel;
    }

    public void setPreviousDateLabel(String previousDateLabel) {
        this.previousDateLabel = previousDateLabel;
    }

    public long getPreviousPageViews() {
        return previousPageViews;
    }

    public void setPreviousPageViews(long previousPageViews) {
        this.previousPageViews = previousPageViews;
    }

    public double getPreviousPercentage() {
        return previousPercentage;
    }

    public void setPreviousPercentage(double previousPercentage) {
        this.previousPercentage = previousPercentage;
    }
}
