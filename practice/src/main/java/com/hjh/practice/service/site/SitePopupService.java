package com.hjh.practice.service.site;

import com.hjh.practice.dto.site.SitePopup;
import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.mapper.site.SiteManagementMapper;
import com.hjh.practice.mapper.site.SitePopupMapper;
import com.hjh.practice.service.page.PageManagementService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.net.URI;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
public class SitePopupService {

    private static final Set<String> STATUSES = Set.of("", "VISIBLE", "SCHEDULED", "ENDED_HIDDEN");
    private static final Set<String> POPUP_TYPES = Set.of("", "LAYER", "MODAL");
    private static final Set<String> DISPLAY_LOCATIONS = Set.of("ALL", "MAIN", "PAGE");

    private final SitePopupMapper sitePopupMapper;
    private final SiteManagementMapper siteManagementMapper;
    private final PageManagementService pageManagementService;

    public SitePopupService(SitePopupMapper sitePopupMapper,
                            SiteManagementMapper siteManagementMapper,
                            PageManagementService pageManagementService) {
        this.sitePopupMapper = sitePopupMapper;
        this.siteManagementMapper = siteManagementMapper;
        this.pageManagementService = pageManagementService;
    }

    public List<SitePopup> getPopups(String siteId, String status, String popupType) {
        String timezone = getSiteTimezone(siteId);
        return getPopups(siteId, status, popupType, LocalDateTime.now(ZoneId.of(timezone)));
    }

    public List<SitePopup> getPopups(String siteId, String status, String popupType, LocalDateTime now) {
        String normalizedStatus = normalizeFilter(status, STATUSES, "올바른 노출 상태를 선택해 주세요.");
        String normalizedType = normalizeFilter(popupType, POPUP_TYPES, "올바른 팝업 유형을 선택해 주세요.");
        String timezone = getSiteTimezone(siteId);
        List<SitePopup> popups = sitePopupMapper.selectPopups(siteId, normalizedStatus, normalizedType, now);
        popups.forEach(popup -> popup.setTimezone(timezone));
        return popups;
    }

    public List<SitePopup> getActivePopupsForPage(String siteId, String currentLocation, Long pageId) {
        return getPopups(siteId, "VISIBLE", "").stream()
                .filter(popup -> "ALL".equals(popup.getDisplayLocation())
                        || ("MAIN".equals(currentLocation) && "MAIN".equals(popup.getDisplayLocation()))
                        || ("PAGE".equals(currentLocation)
                        && "PAGE".equals(popup.getDisplayLocation())
                        && pageId != null
                        && pageId.equals(popup.getPageId())))
                .toList();
    }

    public SitePopup getPopup(String siteId, Long popupId) {
        SitePopup popup = sitePopupMapper.selectPopup(siteId, popupId);
        if (popup == null) {
            throw new IllegalArgumentException("팝업을 찾을 수 없습니다.");
        }
        popup.setTimezone(getSiteTimezone(siteId));
        return popup;
    }

    public SitePopup newPopup(String siteId) {
        SitePopup popup = new SitePopup();
        popup.setSiteId(siteId);
        popup.setTimezone(getSiteTimezone(siteId));
        popup.setImageUrl("");
        popup.setContent("");
        popup.setPopupType("LAYER");
        popup.setDisplayLocation("ALL");
        popup.setWidth(480);
        popup.setHeight(600);
        popup.setDisplayPc(true);
        popup.setDisplayMobile(true);
        popup.setVisible(true);
        popup.setShowCloseButton(true);
        return popup;
    }

    @Transactional
    public void savePopup(String siteId, SitePopup form) {
        SitePopup popup = normalizeAndValidate(siteId, form);
        popup.setSiteId(siteId);

        if (form.getPopupId() == null) {
            if (sitePopupMapper.insertPopup(siteId, popup) != 1) {
                throw new IllegalStateException("팝업을 등록하지 못했습니다.");
            }
            return;
        }

        getPopup(siteId, form.getPopupId());
        popup.setPopupId(form.getPopupId());
        if (sitePopupMapper.updatePopup(siteId, popup) != 1) {
            throw new IllegalStateException("팝업 정보를 저장하지 못했습니다.");
        }
    }

    @Transactional
    public void changeVisibility(String siteId, Long popupId, boolean visible) {
        getPopup(siteId, popupId);
        if (sitePopupMapper.updatePopupVisibility(siteId, popupId, visible) != 1) {
            throw new IllegalStateException("팝업 노출 상태를 변경하지 못했습니다.");
        }
    }

    @Transactional
    public void deletePopup(String siteId, Long popupId) {
        getPopup(siteId, popupId);
        if (sitePopupMapper.deletePopup(siteId, popupId) != 1) {
            throw new IllegalStateException("팝업을 삭제하지 못했습니다.");
        }
    }

    private SitePopup normalizeAndValidate(String siteId, SitePopup form) {
        String title = trim(form.getTitle());
        String popupType = trim(form.getPopupType());
        String displayLocation = trim(form.getDisplayLocation());
        if (title.isEmpty() || title.length() > 200) {
            throw new IllegalArgumentException("팝업명은 1자 이상 200자 이하로 입력해 주세요.");
        }
        if (!POPUP_TYPES.contains(popupType) || popupType.isEmpty()) {
            throw new IllegalArgumentException("올바른 팝업 유형을 선택해 주세요.");
        }
        if (!DISPLAY_LOCATIONS.contains(displayLocation)) {
            throw new IllegalArgumentException("올바른 노출 위치를 선택해 주세요.");
        }
        Long pageId = form.getPageId();
        if ("PAGE".equals(displayLocation)) {
            if (pageId == null || pageManagementService.findById(siteId, pageId).isEmpty()) {
                throw new IllegalArgumentException("팝업을 노출할 페이지를 선택해 주세요.");
            }
        } else {
            pageId = null;
        }
        if (form.getStartAt() != null && form.getEndAt() != null
                && form.getStartAt().isAfter(form.getEndAt())) {
            throw new IllegalArgumentException("노출 종료 일시는 시작 일시보다 빠를 수 없습니다.");
        }
        if (form.getWidth() == null || form.getWidth() < 200 || form.getWidth() > 2000
                || form.getHeight() == null || form.getHeight() < 200 || form.getHeight() > 2000) {
            throw new IllegalArgumentException("팝업 너비와 높이는 200 이상 2000 이하로 입력해 주세요.");
        }

        SitePopup popup = new SitePopup();
        popup.setTitle(title);
        popup.setImageUrl(normalizeImageUrl(form.getImageUrl()));
        popup.setContent(limit(trim(form.getContent()), 10000, "팝업 내용은 10000자 이하로 입력해 주세요."));
        popup.setPopupType(popupType);
        popup.setDisplayLocation(displayLocation);
        popup.setPageId(pageId);
        popup.setWidth(form.getWidth());
        popup.setHeight(form.getHeight());
        popup.setStartAt(form.getStartAt());
        popup.setEndAt(form.getEndAt());
        popup.setDisplayPc(form.isDisplayPc());
        popup.setDisplayMobile(form.isDisplayMobile());
        popup.setVisible(form.isVisible());
        popup.setDismissToday(form.isDismissToday());
        popup.setShowCloseButton(form.isShowCloseButton());
        popup.setTimezone(getSiteTimezone(siteId));
        return popup;
    }

    private String normalizeImageUrl(String value) {
        String imageUrl = trim(value);
        if (imageUrl.isEmpty()) {
            return "";
        }
        if (imageUrl.length() > 2000) {
            throw new IllegalArgumentException("이미지 URL은 2000자 이하로 입력해 주세요.");
        }
        if (imageUrl.startsWith("/") && !imageUrl.startsWith("//") && !imageUrl.contains("\\")
                && imageUrl.chars().noneMatch(Character::isISOControl)) {
            return imageUrl;
        }
        try {
            URI uri = URI.create(imageUrl);
            if (uri.isAbsolute()
                    && ("http".equalsIgnoreCase(uri.getScheme()) || "https".equalsIgnoreCase(uri.getScheme()))
                    && uri.getHost() != null
                    && uri.getUserInfo() == null
                    && imageUrl.chars().noneMatch(Character::isISOControl)) {
                return uri.toASCIIString();
            }
        } catch (IllegalArgumentException ignored) {
        }
        throw new IllegalArgumentException("이미지 URL은 http 또는 https 주소나 사이트 내부 경로를 입력해 주세요.");
    }

    private String normalizeFilter(String value, Set<String> allowedValues, String errorMessage) {
        String normalized = value == null ? "" : value.trim().toUpperCase(Locale.ROOT);
        if (!allowedValues.contains(normalized)) {
            throw new IllegalArgumentException(errorMessage);
        }
        return normalized;
    }

    private String limit(String value, int maxLength, String errorMessage) {
        if (value.length() > maxLength) {
            throw new IllegalArgumentException(errorMessage);
        }
        return value;
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private String getSiteTimezone(String siteId) {
        CmsSite site = siteManagementMapper.selectSite(siteId);
        if (site == null || site.getTimezone() == null || site.getTimezone().isBlank()) {
            throw new IllegalStateException("사이트 시간대 설정을 확인할 수 없습니다: " + siteId);
        }
        return site.getTimezone();
    }
}
