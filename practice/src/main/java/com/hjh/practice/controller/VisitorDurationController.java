package com.hjh.practice.controller;

import com.hjh.practice.config.VisitorTrackingInterceptor;
import com.hjh.practice.service.statistics.VisitorStatisticsService;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.UUID;

@Controller
public class VisitorDurationController {

    private final VisitorStatisticsService visitorStatisticsService;

    public VisitorDurationController(VisitorStatisticsService visitorStatisticsService) {
        this.visitorStatisticsService = visitorStatisticsService;
    }

    @PostMapping("/site/visitor-events/duration")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void recordDuration(@RequestParam UUID eventToken,
                               @RequestParam int durationSeconds,
                               HttpSession session) {
        Object visitorKey = session.getAttribute(VisitorTrackingInterceptor.VISITOR_KEY_ATTRIBUTE);
        if (!(visitorKey instanceof String key)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN);
        }

        try {
            visitorStatisticsService.recordVisitDuration(eventToken, key, durationSeconds);
        } catch (IllegalArgumentException exception) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, exception.getMessage(), exception);
        }
    }
}
