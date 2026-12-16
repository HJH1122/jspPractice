package com.hjh.practice.dto.site;

import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;

public class SitePopup {

    private static final DateTimeFormatter DATE_TIME_FORMAT =
            DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final DateTimeFormatter DATETIME_LOCAL_FORMAT =
            DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");

    private Long popupId;
    private String siteId;
    private String title;
    private String imageUrl;
    private String content;
    private String popupType;
    private String displayLocation;
    private Long pageId;
    private String pageTitle;
    private Integer width;
    private Integer height;
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime startAt;
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime endAt;
    private boolean displayPc;
    private boolean displayMobile;
    private boolean visible;
    private boolean dismissToday;
    private boolean showCloseButton;
    private String timezone = "Asia/Seoul";

    public Long getPopupId() {
        return popupId;
    }

    public void setPopupId(Long popupId) {
        this.popupId = popupId;
    }

    public String getSiteId() {
        return siteId;
    }

    public void setSiteId(String siteId) {
        this.siteId = siteId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getPopupType() {
        return popupType;
    }

    public void setPopupType(String popupType) {
        this.popupType = popupType;
    }

    public String getPopupTypeLabel() {
        return "MODAL".equals(popupType) ? "모달 팝업" : "레이어 팝업";
    }

    public String getDisplayLocation() {
        return displayLocation;
    }

    public void setDisplayLocation(String displayLocation) {
        this.displayLocation = displayLocation;
    }

    public Long getPageId() {
        return pageId;
    }

    public void setPageId(Long pageId) {
        this.pageId = pageId;
    }

    public String getPageTitle() {
        return pageTitle;
    }

    public void setPageTitle(String pageTitle) {
        this.pageTitle = pageTitle;
    }

    public Integer getWidth() {
        return width;
    }

    public void setWidth(Integer width) {
        this.width = width;
    }

    public Integer getHeight() {
        return height;
    }

    public void setHeight(Integer height) {
        this.height = height;
    }

    public String getDisplayLocationLabel() {
        return switch (displayLocation == null ? "" : displayLocation) {
            case "MAIN" -> "메인 페이지";
            case "PAGE" -> pageTitle == null || pageTitle.isBlank()
                    ? "특정 페이지"
                    : "특정 페이지 · " + pageTitle;
            default -> "전체 페이지";
        };
    }

    public LocalDateTime getStartAt() {
        return startAt;
    }

    public void setStartAt(LocalDateTime startAt) {
        this.startAt = startAt;
    }

    public String getStartAtInputValue() {
        return startAt == null ? "" : DATETIME_LOCAL_FORMAT.format(startAt);
    }

    public LocalDateTime getEndAt() {
        return endAt;
    }

    public void setEndAt(LocalDateTime endAt) {
        this.endAt = endAt;
    }

    public String getEndAtInputValue() {
        return endAt == null ? "" : DATETIME_LOCAL_FORMAT.format(endAt);
    }

    public String getExposurePeriodDisplay() {
        String start = startAt == null ? "시작 제한 없음" : DATE_TIME_FORMAT.format(startAt);
        String end = endAt == null ? "종료 제한 없음" : DATE_TIME_FORMAT.format(endAt);
        return start + " ~ " + end;
    }

    public boolean isDisplayPc() {
        return displayPc;
    }

    public void setDisplayPc(boolean displayPc) {
        this.displayPc = displayPc;
    }

    public boolean isDisplayMobile() {
        return displayMobile;
    }

    public void setDisplayMobile(boolean displayMobile) {
        this.displayMobile = displayMobile;
    }

    public String getDeviceDisplay() {
        if (displayPc && displayMobile) {
            return "PC · 모바일";
        }
        if (displayPc) {
            return "PC";
        }
        if (displayMobile) {
            return "모바일";
        }
        return "미설정";
    }

    public boolean isVisible() {
        return visible;
    }

    public void setVisible(boolean visible) {
        this.visible = visible;
    }

    public boolean isDismissToday() {
        return dismissToday;
    }

    public void setDismissToday(boolean dismissToday) {
        this.dismissToday = dismissToday;
    }

    public boolean isShowCloseButton() {
        return showCloseButton;
    }

    public void setShowCloseButton(boolean showCloseButton) {
        this.showCloseButton = showCloseButton;
    }

    public void setTimezone(String timezone) {
        this.timezone = timezone;
    }

    public String getExposureStatus() {
        return getExposureStatus(LocalDateTime.now(ZoneId.of(timezone)));
    }

    public String getExposureStatus(LocalDateTime now) {
        if (!visible) {
            return "숨김";
        }
        if (startAt != null && now.isBefore(startAt)) {
            return "노출 예약";
        }
        if (endAt != null && now.isAfter(endAt)) {
            return "기간 종료";
        }
        return "노출 중";
    }

    public String getExposureStatusCssClass() {
        return switch (getExposureStatus()) {
            case "노출 중" -> "success";
            case "노출 예약" -> "warning";
            default -> "neutral";
        };
    }
}
