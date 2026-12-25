package com.hjh.practice.dto.statistics;

public class ContentStatisticsSummary {

    private long pageViews;
    private long postViews;
    private long viewedContentCount;

    public long getPageViews() {
        return pageViews;
    }

    public void setPageViews(long pageViews) {
        this.pageViews = pageViews;
    }

    public long getPostViews() {
        return postViews;
    }

    public void setPostViews(long postViews) {
        this.postViews = postViews;
    }

    public long getTotalViews() {
        return pageViews + postViews;
    }

    public long getViewedContentCount() {
        return viewedContentCount;
    }

    public void setViewedContentCount(long viewedContentCount) {
        this.viewedContentCount = viewedContentCount;
    }

    public double getPagePercentage() {
        return getTotalViews() == 0 ? 0 : pageViews * 100.0 / getTotalViews();
    }

    public double getPostPercentage() {
        return getTotalViews() == 0 ? 0 : postViews * 100.0 / getTotalViews();
    }
}
