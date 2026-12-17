package com.hjh.practice.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Controller
public class StatisticsController {

    @GetMapping("/statistics/visitors")
    public String visitorStatistics(Model model) {
        model.addAttribute("todayVisitors", 1284);
        model.addAttribute("todayPageViews", 3428);
        model.addAttribute("todayAverageStay", "03:42");
        model.addAttribute("todayBounceRate", "31.8");

        model.addAttribute("dailyVisitorLabels",
                List.of("12/11", "12/12", "12/13", "12/14", "12/15", "12/16", "12/17"));
        model.addAttribute("dailyVisitorValues",
                List.of(824, 1058, 916, 1184, 1096, 1362, 1284));

        model.addAttribute("trafficSources", trafficSources());
        model.addAttribute("deviceStats", deviceStats());
        model.addAttribute("popularPages", popularPages());
        model.addAttribute("hourlyStats", hourlyStats());
        return "visitor-statistics";
    }

    private List<Map<String, Object>> trafficSources() {
        List<Map<String, Object>> items = new ArrayList<>();
        items.add(statItem("검색 엔진", "검색 유입", 42.6, "#2271b1"));
        items.add(statItem("직접 방문", "주소 또는 즐겨찾기", 28.4, "#00a32a"));
        items.add(statItem("외부 링크", "SNS 및 타 사이트", 18.2, "#dba617"));
        items.add(statItem("기타", "내부/알 수 없는 유입", 10.8, "#8c8f94"));
        return items;
    }

    private List<Map<String, Object>> deviceStats() {
        List<Map<String, Object>> items = new ArrayList<>();
        items.add(statItem("모바일", "전화 · 태블릿", 58.4, "#2271b1"));
        items.add(statItem("데스크톱", "PC 브라우저", 36.1, "#00a32a"));
        items.add(statItem("태블릿", "터치 기기", 5.5, "#dba617"));
        return items;
    }

    private List<Map<String, Object>> popularPages() {
        List<Map<String, Object>> items = new ArrayList<>();
        items.add(pageStat("/", "홈", 984, "28.7"));
        items.add(pageStat("/notice", "공지사항", 742, "21.6"));
        items.add(pageStat("/posts/1", "CMS 소개", 518, "15.1"));
        items.add(pageStat("/posts/2", "이용 안내", 394, "11.5"));
        items.add(pageStat("/contact", "문의하기", 286, "8.3"));
        return items;
    }

    private List<Map<String, Object>> hourlyStats() {
        List<Map<String, Object>> items = new ArrayList<>();
        int[] values = {8, 5, 4, 3, 4, 7, 11, 18, 26, 38, 46, 52,
                49, 58, 64, 71, 68, 76, 69, 61, 54, 43, 31, 17};
        for (int hour = 0; hour < values.length; hour++) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("hour", String.format("%02d", hour));
            item.put("value", values[hour]);
            items.add(item);
        }
        return items;
    }

    private Map<String, Object> statItem(String name, String desc, double percent, String color) {
        Map<String, Object> item = new LinkedHashMap<>();
        item.put("name", name);
        item.put("desc", desc);
        item.put("percent", percent);
        item.put("color", color);
        return item;
    }

    private Map<String, Object> pageStat(String path, String title, int views, String percent) {
        Map<String, Object> item = new LinkedHashMap<>();
        item.put("path", path);
        item.put("title", title);
        item.put("views", views);
        item.put("percent", percent);
        return item;
    }
}
