package com.hjh.practice.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;

@Controller
public class StatisticsController {

    @GetMapping("/statistics/visitors")
    public String visitorStatistics(Model model) {
        model.addAttribute("dailyVisitorLabels",
                List.of("12/11", "12/12", "12/13", "12/14", "12/15", "12/16", "12/17"));
        model.addAttribute("dailyVisitorValues",
                List.of(824, 1058, 916, 1184, 1096, 1362, 1284));

        model.addAttribute("monthlyVisitorLabels",
                List.of("11/18", "11/20", "11/22", "11/24", "11/26", "11/28", "11/30",
                        "12/02", "12/04", "12/06", "12/08", "12/10", "12/12", "12/14", "12/17"));
        model.addAttribute("monthlyVisitorValues",
                List.of(748, 912, 846, 1024, 968, 1152, 1088, 1216, 1096, 1274,
                        1168, 1342, 1058, 1184, 1284));
        return "visitor-statistics";
    }
}
