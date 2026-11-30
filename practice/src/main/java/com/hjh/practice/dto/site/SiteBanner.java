package com.hjh.practice.dto.site;

import java.time.LocalDate;

public class SiteBanner {

    private Long bannerId;
    private String siteId;
    private String bannerName;
    private String position;
    private String imageUrl;
    private String linkType;
    private String linkTarget;
    private LocalDate startDate;
    private LocalDate endDate;
    private Integer displayOrder;
    private boolean visible;
    private String description;

    public Long getBannerId() {
        return bannerId;
    }

    public void setBannerId(Long bannerId) {
        this.bannerId = bannerId;
    }

    public String getSiteId() {
        return siteId;
    }

    public void setSiteId(String siteId) {
        this.siteId = siteId;
    }

    public String getBannerName() {
        return bannerName;
    }

    public void setBannerName(String bannerName) {
        this.bannerName = bannerName;
    }

    public String getPosition() {
        return position;
    }

    public void setPosition(String position) {
        this.position = position;
    }

    public String getPositionLabel() {
        return switch (position == null ? "" : position) {
            case "MAIN_TOP" -> "메인 상단";
            case "MAIN_MIDDLE" -> "메인 중단";
            case "MAIN_BOTTOM" -> "메인 하단";
            default -> "미지정";
        };
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getLinkType() {
        return linkType;
    }

    public void setLinkType(String linkType) {
        this.linkType = linkType;
    }

    public String getLinkTarget() {
        return linkTarget;
    }

    public void setLinkTarget(String linkTarget) {
        this.linkTarget = linkTarget;
    }

    public LocalDate getStartDate() {
        return startDate;
    }

    public void setStartDate(LocalDate startDate) {
        this.startDate = startDate;
    }

    public LocalDate getEndDate() {
        return endDate;
    }

    public void setEndDate(LocalDate endDate) {
        this.endDate = endDate;
    }

    public Integer getDisplayOrder() {
        return displayOrder;
    }

    public void setDisplayOrder(Integer displayOrder) {
        this.displayOrder = displayOrder;
    }

    public boolean isVisible() {
        return visible;
    }

    public void setVisible(boolean visible) {
        this.visible = visible;
    }

    public String getExposureStatus() {
        LocalDate today = LocalDate.now();
        if (!visible) {
            return "숨김";
        }
        if (startDate != null && today.isBefore(startDate)) {
            return "예약";
        }
        if (endDate != null && today.isAfter(endDate)) {
            return "기간 종료";
        }
        return "노출";
    }

    public String getExposureStatusCssClass() {
        return switch (getExposureStatus()) {
            case "노출" -> "success";
            case "예약" -> "warning";
            default -> "neutral";
        };
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}
