package com.hjh.practice.config;

import com.hjh.practice.annotation.TrackVisitor;
import com.hjh.practice.service.statistics.VisitorStatisticsService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerMapping;
import org.springframework.web.servlet.HandlerInterceptor;

import java.util.Map;
import java.util.UUID;

@Component
public class VisitorTrackingInterceptor implements HandlerInterceptor {

    private static final Logger logger = LoggerFactory.getLogger(VisitorTrackingInterceptor.class);
    private static final String VISITOR_KEY_ATTRIBUTE = VisitorTrackingInterceptor.class.getName() + ".visitorKey";

    private final VisitorStatisticsService visitorStatisticsService;

    public VisitorTrackingInterceptor(VisitorStatisticsService visitorStatisticsService) {
        this.visitorStatisticsService = visitorStatisticsService;
    }

    @Override
    public void afterCompletion(HttpServletRequest request,
                                HttpServletResponse response,
                                Object handler,
                                Exception exception) {
        if (!(handler instanceof HandlerMethod handlerMethod)
                || !handlerMethod.hasMethodAnnotation(TrackVisitor.class)
                || exception != null
                || response.getStatus() >= HttpServletResponse.SC_BAD_REQUEST) {
            return;
        }

        Object pathVariables = request.getAttribute(HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE);
        if (!(pathVariables instanceof Map<?, ?> variables)
                || !(variables.get("siteId") instanceof String siteId)) {
            logger.error("Visitor tracking skipped because the site identifier is missing for {}",
                    request.getRequestURI());
            return;
        }

        HttpSession session = request.getSession(true);
        Object storedVisitorKey = session.getAttribute(VISITOR_KEY_ATTRIBUTE);
        String visitorKey;
        if (storedVisitorKey instanceof String key) {
            visitorKey = key;
        } else {
            visitorKey = UUID.randomUUID().toString();
            session.setAttribute(VISITOR_KEY_ATTRIBUTE, visitorKey);
        }

        String pagePath = request.getRequestURI().substring(request.getContextPath().length());
        try {
            visitorStatisticsService.recordVisit(siteId, visitorKey, pagePath,
                    request.getHeader("Referer"),
                    request.getServerName(),
                    request.getHeader("User-Agent"),
                    request.getHeader("Sec-CH-UA-Mobile"),
                    request.getHeader("Sec-CH-UA-Platform"));
        } catch (DataAccessException dataAccessException) {
            logger.error("Unable to record visitor event for site {} and path {}", siteId, pagePath, dataAccessException);
        }
    }
}
