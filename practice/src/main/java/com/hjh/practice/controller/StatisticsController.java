package com.hjh.practice.controller;

import com.hjh.practice.dto.site.CmsSite;
import com.hjh.practice.dto.category.CmsCategory;
import com.hjh.practice.dto.tag.CmsTag;
import com.hjh.practice.dto.statistics.ContentStatisticsReport;
import com.hjh.practice.dto.statistics.VisitorDailyStat;
import com.hjh.practice.service.category.CategoryService;
import com.hjh.practice.service.site.SiteManagementService;
import com.hjh.practice.service.statistics.ContentStatisticsService;
import com.hjh.practice.service.statistics.VisitorStatisticsService;
import com.hjh.practice.service.tag.TagService;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;

@Controller
public class StatisticsController {

    private static final String CONTENT_DAYS_SESSION_KEY = "contentStatisticsDays";
    private static final String CONTENT_TYPE_SESSION_KEY = "contentStatisticsType";
    private static final String CONTENT_CATEGORY_SESSION_KEY = "contentStatisticsCategory";
    private static final String CONTENT_TAG_SESSION_KEY = "contentStatisticsTag";
    private static final String CONTENT_PAGE_SESSION_KEY = "contentStatisticsPage";
    private static final String CONTENT_SORT_SESSION_KEY = "contentStatisticsSort";
    private static final String CONTENT_SORT_DIRECTION_SESSION_KEY = "contentStatisticsSortDirection";

    private final VisitorStatisticsService visitorStatisticsService;
    private final ContentStatisticsService contentStatisticsService;
    private final SiteManagementService siteManagementService;
    private final CategoryService categoryService;
    private final TagService tagService;

    public StatisticsController(VisitorStatisticsService visitorStatisticsService,
                                ContentStatisticsService contentStatisticsService,
                                SiteManagementService siteManagementService,
                                CategoryService categoryService,
                                TagService tagService) {
        this.visitorStatisticsService = visitorStatisticsService;
        this.contentStatisticsService = contentStatisticsService;
        this.siteManagementService = siteManagementService;
        this.categoryService = categoryService;
        this.tagService = tagService;
    }

    @GetMapping("/statistics/visitors")
    public String visitorStatistics(Model model, HttpSession session) {
        String siteId = resolveSiteId(session);
        List<VisitorDailyStat> monthlyStats = visitorStatisticsService.getDailyStats(siteId, 30);
        List<VisitorDailyStat> weeklyStats = monthlyStats.subList(monthlyStats.size() - 7, monthlyStats.size());

        model.addAttribute("dailyVisitorLabels", labels(weeklyStats));
        model.addAttribute("dailyVisitorValues", visitorCounts(weeklyStats));
        model.addAttribute("monthlyVisitorLabels", labels(monthlyStats));
        model.addAttribute("monthlyVisitorValues", visitorCounts(monthlyStats));
        model.addAttribute("weekDateRange", dateRange(weeklyStats));
        model.addAttribute("monthDateRange", dateRange(monthlyStats));
        model.addAttribute("weekSummary", visitorStatisticsService.getSummary(siteId, 7));
        model.addAttribute("monthSummary", visitorStatisticsService.getSummary(siteId, 30));
        model.addAttribute("weekReferrerStats", visitorStatisticsService.getReferrerStats(siteId, 7));
        model.addAttribute("monthReferrerStats", visitorStatisticsService.getReferrerStats(siteId, 30));
        model.addAttribute("weekDeviceStats", visitorStatisticsService.getDeviceStats(siteId, 7));
        model.addAttribute("monthDeviceStats", visitorStatisticsService.getDeviceStats(siteId, 30));
        model.addAttribute("weekHourlyStats", visitorStatisticsService.getHourlyStats(siteId, 7));
        model.addAttribute("monthHourlyStats", visitorStatisticsService.getHourlyStats(siteId, 30));
        model.addAttribute("weekPopularPages", visitorStatisticsService.getPopularPages(siteId, 7));
        model.addAttribute("monthPopularPages", visitorStatisticsService.getPopularPages(siteId, 30));
        return "visitor-statistics";
    }

    @GetMapping("/statistics/content")
    public String contentStatistics(Model model, HttpSession session) {
        String siteId = resolveSiteId(session);
        int days = session.getAttribute(CONTENT_DAYS_SESSION_KEY) instanceof Integer selectedDays
                ? selectedDays : 30;
        String contentType = session.getAttribute(CONTENT_TYPE_SESSION_KEY) instanceof String selectedType
                ? selectedType : "ALL";
        Long categoryId = session.getAttribute(CONTENT_CATEGORY_SESSION_KEY) instanceof Long selectedCategoryId
                ? selectedCategoryId : null;
        Long tagId = session.getAttribute(CONTENT_TAG_SESSION_KEY) instanceof Long selectedTagId
                ? selectedTagId : null;
        int page = session.getAttribute(CONTENT_PAGE_SESSION_KEY) instanceof Integer selectedPage
                ? selectedPage : 1;
        String sortBy = session.getAttribute(CONTENT_SORT_SESSION_KEY) instanceof String selectedSort
                ? selectedSort : "views";
        String sortDirection = session.getAttribute(CONTENT_SORT_DIRECTION_SESSION_KEY) instanceof String selectedDirection
                ? selectedDirection : "desc";
        List<CmsCategory> categories = categoryService.findCategories();
        List<CmsTag> tags = tagService.findTags();
        if (categoryId != null && !categoryService.existsById(categoryId)) {
            session.removeAttribute(CONTENT_CATEGORY_SESSION_KEY);
            categoryId = null;
            model.addAttribute("contentFilterNotice", "삭제된 카테고리 필터를 해제했습니다.");
        }
        if (tagId != null && !tagService.existsById(tagId)) {
            session.removeAttribute(CONTENT_TAG_SESSION_KEY);
            tagId = null;
            model.addAttribute("contentFilterNotice", "삭제된 태그 필터를 해제했습니다.");
        }
        if ((categoryId != null || tagId != null) && "PAGE".equals(contentType)) {
            contentType = "POST";
            session.setAttribute(CONTENT_TYPE_SESSION_KEY, contentType);
        }
        ContentStatisticsReport report = contentStatisticsService.getReport(
                siteId, days, contentType, categoryId, tagId, page, sortBy, sortDirection);
        model.addAttribute("contentReport", report);
        model.addAttribute("selectedContentDays", days);
        model.addAttribute("selectedContentType", contentType);
        model.addAttribute("selectedContentCategoryId", categoryId);
        model.addAttribute("selectedContentTagId", tagId);
        model.addAttribute("popularPageSize", 10);
        model.addAttribute("contentCategories", categories);
        model.addAttribute("contentTags", tags);
        return "content-statistics";
    }

    @PostMapping("/statistics/content/filter")
    public String updateContentStatisticsFilter(@RequestParam int days,
                                                @RequestParam String contentType,
                                                @RequestParam(required = false) Long categoryId,
                                                @RequestParam(required = false) Long tagId,
                                                HttpSession session) {
        if (days != 7 && days != 30 && days != 90) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "지원하지 않는 조회 기간입니다.");
        }
        if (!"ALL".equals(contentType) && !"PAGE".equals(contentType) && !"POST".equals(contentType)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "지원하지 않는 콘텐츠 유형입니다.");
        }
        if ((categoryId != null && categoryId < 1) || (tagId != null && tagId < 1)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "카테고리 또는 태그 선택값이 올바르지 않습니다.");
        }
        if (categoryId != null && !categoryService.existsById(categoryId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "선택한 카테고리를 찾을 수 없습니다.");
        }
        if (tagId != null && !tagService.existsById(tagId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "선택한 태그를 찾을 수 없습니다.");
        }
        if (categoryId != null || tagId != null) {
            contentType = "POST";
        }

        session.setAttribute(CONTENT_DAYS_SESSION_KEY, days);
        session.setAttribute(CONTENT_TYPE_SESSION_KEY, contentType);
        storeOptionalFilter(session, CONTENT_CATEGORY_SESSION_KEY, categoryId);
        storeOptionalFilter(session, CONTENT_TAG_SESSION_KEY, tagId);
        session.setAttribute(CONTENT_PAGE_SESSION_KEY, 1);
        return "redirect:/statistics/content";
    }

    @PostMapping("/statistics/content/table")
    public String updatePopularContentTable(@RequestParam int page,
                                            @RequestParam String sortBy,
                                            @RequestParam String sortDirection,
                                            HttpSession session) {
        if (page < 1 || page > 100_000) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "페이지 번호가 올바르지 않습니다.");
        }
        if (!List.of("views", "title", "type", "publishedAt").contains(sortBy)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "지원하지 않는 정렬 기준입니다.");
        }
        if (!"asc".equals(sortDirection) && !"desc".equals(sortDirection)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "지원하지 않는 정렬 방향입니다.");
        }
        session.setAttribute(CONTENT_PAGE_SESSION_KEY, page);
        session.setAttribute(CONTENT_SORT_SESSION_KEY, sortBy);
        session.setAttribute(CONTENT_SORT_DIRECTION_SESSION_KEY, sortDirection);
        return "redirect:/statistics/content";
    }

    @PostMapping("/statistics/content/export")
    public void exportPopularContents(HttpSession session, HttpServletResponse response) throws IOException {
        String siteId = resolveSiteId(session);
        int days = session.getAttribute(CONTENT_DAYS_SESSION_KEY) instanceof Integer selectedDays
                ? selectedDays : 30;
        String contentType = session.getAttribute(CONTENT_TYPE_SESSION_KEY) instanceof String selectedType
                ? selectedType : "ALL";
        Long categoryId = session.getAttribute(CONTENT_CATEGORY_SESSION_KEY) instanceof Long selectedCategoryId
                ? selectedCategoryId : null;
        Long tagId = session.getAttribute(CONTENT_TAG_SESSION_KEY) instanceof Long selectedTagId
                ? selectedTagId : null;
        String sortBy = session.getAttribute(CONTENT_SORT_SESSION_KEY) instanceof String selectedSort
                ? selectedSort : "views";
        String sortDirection = session.getAttribute(CONTENT_SORT_DIRECTION_SESSION_KEY) instanceof String selectedDirection
                ? selectedDirection : "desc";

        if (categoryId != null && !categoryService.existsById(categoryId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "선택한 카테고리를 찾을 수 없습니다.");
        }
        if (tagId != null && !tagService.existsById(tagId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "선택한 태그를 찾을 수 없습니다.");
        }
        List<com.hjh.practice.dto.statistics.PopularContentStat> contents =
                contentStatisticsService.getPopularContentsForExport(
                        siteId, days, contentType, categoryId, tagId, sortBy, sortDirection);

        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"popular-content.csv\"");
        StringBuilder csv = new StringBuilder("\uFEFF순위,콘텐츠 제목,유형,조회수,발행일\r\n");
        for (int index = 0; index < contents.size(); index++) {
            var content = contents.get(index);
            csv.append(index + 1).append(',')
                    .append(csvCell(content.getTitle())).append(',')
                    .append(csvCell("PAGE".equals(content.getContentType()) ? "페이지" : "게시글")).append(',')
                    .append(content.getPageViews()).append(',')
                    .append(csvCell(content.getPublishedAt())).append("\r\n");
        }
        response.getOutputStream().write(csv.toString().getBytes(StandardCharsets.UTF_8));
    }

    private String csvCell(String value) {
        String safeValue = value == null ? "" : value;
        String formulaCheck = safeValue.stripLeading();
        if (!formulaCheck.isEmpty() && "=+-@".indexOf(formulaCheck.charAt(0)) >= 0) {
            safeValue = "'" + safeValue;
        }
        return "\"" + safeValue.replace("\"", "\"\"") + "\"";
    }

    private void storeOptionalFilter(HttpSession session, String key, Long value) {
        if (value == null) {
            session.removeAttribute(key);
        } else {
            session.setAttribute(key, value);
        }
    }

    private String resolveSiteId(HttpSession session) {
        List<CmsSite> sites = siteManagementService.getSites();
        Object selectedSiteId = session.getAttribute("selectedSiteId");
        if (selectedSiteId instanceof String siteId
                && sites.stream().anyMatch(site -> site.getSiteId().equals(siteId))) {
            return siteId;
        }

        String defaultSiteId = sites.stream()
                .filter(CmsSite::isDefaultSite)
                .map(CmsSite::getSiteId)
                .findFirst()
                .orElseThrow(() -> new IllegalStateException("기본 사이트를 찾을 수 없습니다."));
        session.setAttribute("selectedSiteId", defaultSiteId);
        return defaultSiteId;
    }

    private List<String> labels(List<VisitorDailyStat> stats) {
        return stats.stream().map(VisitorDailyStat::getLabel).toList();
    }

    private List<Long> visitorCounts(List<VisitorDailyStat> stats) {
        return stats.stream().map(VisitorDailyStat::getVisitors).toList();
    }

    private String dateRange(List<VisitorDailyStat> stats) {
        return stats.get(0).getDate() + " ~ " + stats.get(stats.size() - 1).getDate();
    }

}
