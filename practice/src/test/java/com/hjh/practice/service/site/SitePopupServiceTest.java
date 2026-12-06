package com.hjh.practice.service.site;

import com.hjh.practice.dto.site.SitePopup;
import com.hjh.practice.dto.page.CmsPage;
import com.hjh.practice.mapper.site.SitePopupMapper;
import com.hjh.practice.service.page.PageManagementService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class SitePopupServiceTest {

    private SitePopupMapper mapper;
    private PageManagementService pageManagementService;
    private SitePopupService service;

    @BeforeEach
    void setUp() {
        mapper = mock(SitePopupMapper.class);
        pageManagementService = mock(PageManagementService.class);
        service = new SitePopupService(mapper, pageManagementService);
    }

    @Test
    void savePopupPersistsNormalizedSiteScopedPopup() {
        SitePopup form = validPopup();
        form.setTitle("  Promotion  ");
        form.setImageUrl(" /uploads/popup.png ");
        when(mapper.insertPopup(eq("site-a"), any(SitePopup.class))).thenReturn(1);

        service.savePopup("site-a", form);

        verify(mapper).insertPopup(eq("site-a"), org.mockito.ArgumentMatchers.argThat(popup ->
                "Promotion".equals(popup.getTitle())
                        && "/uploads/popup.png".equals(popup.getImageUrl())
                        && "site-a".equals(popup.getSiteId())));
    }

    @Test
    void savePopupRejectsUnsafeImageUrlBeforePersistence() {
        SitePopup form = validPopup();
        form.setImageUrl("javascript:alert(1)");

        assertThrows(IllegalArgumentException.class, () -> service.savePopup("site-a", form));

        verify(mapper, never()).insertPopup(eq("site-a"), any(SitePopup.class));
    }

    @Test
    void savePopupRejectsEndBeforeStart() {
        SitePopup form = validPopup();
        form.setStartAt(LocalDateTime.of(2026, 12, 3, 10, 0));
        form.setEndAt(LocalDateTime.of(2026, 12, 3, 9, 59));

        assertThrows(IllegalArgumentException.class, () -> service.savePopup("site-a", form));

        verify(mapper, never()).insertPopup(eq("site-a"), any(SitePopup.class));
    }

    @Test
    void pageTargetMustBelongToTheManagedSite() {
        SitePopup form = validPopup();
        form.setDisplayLocation("PAGE");
        form.setPageId(12L);
        when(pageManagementService.findById("site-a", 12L)).thenReturn(Optional.empty());

        assertThrows(IllegalArgumentException.class, () -> service.savePopup("site-a", form));

        verify(mapper, never()).insertPopup(eq("site-a"), any(SitePopup.class));
    }

    @Test
    void savePopupPersistsSelectedPageForPageLocation() {
        SitePopup form = validPopup();
        form.setDisplayLocation("PAGE");
        form.setPageId(12L);
        when(pageManagementService.findById("site-a", 12L)).thenReturn(Optional.of(new CmsPage()));
        when(mapper.insertPopup(eq("site-a"), any(SitePopup.class))).thenReturn(1);

        service.savePopup("site-a", form);

        verify(mapper).insertPopup(eq("site-a"), org.mockito.ArgumentMatchers.argThat(popup ->
                "PAGE".equals(popup.getDisplayLocation())
                        && Long.valueOf(12L).equals(popup.getPageId())));
    }

    @Test
    void savePopupUpdatesOnlyThePopupBelongingToTheSite() {
        SitePopup form = validPopup();
        form.setPopupId(9L);
        when(mapper.selectPopup("site-a", 9L)).thenReturn(validPopup());
        when(mapper.updatePopup(eq("site-a"), any(SitePopup.class))).thenReturn(1);

        service.savePopup("site-a", form);

        verify(mapper).selectPopup("site-a", 9L);
        verify(mapper).updatePopup(eq("site-a"), org.mockito.ArgumentMatchers.argThat(popup ->
                Long.valueOf(9L).equals(popup.getPopupId())
                        && "site-a".equals(popup.getSiteId())));
    }

    @Test
    void filtersAreValidatedAndPassedToTheSiteScopedQuery() {
        when(mapper.selectPopups(eq("site-a"), eq("SCHEDULED"), eq("MODAL"), any(LocalDateTime.class)))
                .thenReturn(List.of());

        service.getPopups("site-a", "scheduled", "modal");

        verify(mapper).selectPopups(eq("site-a"), eq("SCHEDULED"), eq("MODAL"), any(LocalDateTime.class));
        assertThrows(IllegalArgumentException.class, () -> service.getPopups("site-a", "unknown", ""));
    }

    @Test
    void activePopupsAreScopedToTheCurrentVisitorPage() {
        SitePopup allPages = validPopup();
        allPages.setDisplayLocation("ALL");
        SitePopup targetedPage = validPopup();
        targetedPage.setDisplayLocation("PAGE");
        targetedPage.setPageId(12L);
        SitePopup anotherPage = validPopup();
        anotherPage.setDisplayLocation("PAGE");
        anotherPage.setPageId(13L);
        SitePopup mainPage = validPopup();
        mainPage.setDisplayLocation("MAIN");
        when(mapper.selectPopups(eq("site-a"), eq("VISIBLE"), eq(""), any(LocalDateTime.class)))
                .thenReturn(List.of(allPages, targetedPage, anotherPage, mainPage));

        List<SitePopup> selected = service.getActivePopupsForPage("site-a", "PAGE", 12L);

        assertEquals(List.of(allPages, targetedPage), selected);
    }

    private SitePopup validPopup() {
        SitePopup popup = new SitePopup();
        popup.setTitle("Promotion");
        popup.setImageUrl("/uploads/popup.png");
        popup.setPopupType("LAYER");
        popup.setDisplayLocation("ALL");
        popup.setWidth(480);
        popup.setHeight(600);
        popup.setDisplayPc(true);
        popup.setDisplayMobile(true);
        popup.setVisible(true);
        return popup;
    }
}
