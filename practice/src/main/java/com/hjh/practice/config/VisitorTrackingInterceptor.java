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
    public static final String VISITOR_KEY_ATTRIBUTE = VisitorTrackingInterceptor.class.getName() + ".visitorKey";
    private static final String EVENT_TOKEN_ATTRIBUTE = VisitorTrackingInterceptor.class.getName() + ".eventToken";
    private static final String REQUEST_EVENT_TOKEN_ATTRIBUTE = "visitorEventToken";

    private final VisitorStatisticsService visitorStatisticsService;

    public VisitorTrackingInterceptor(VisitorStatisticsService visitorStatisticsService) {
        this.visitorStatisticsService = visitorStatisticsService;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (!(handler instanceof HandlerMethod handlerMethod)
                || !handlerMethod.hasMethodAnnotation(TrackVisitor.class)) {
            return true;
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

        UUID eventToken = UUID.randomUUID();
        request.setAttribute(REQUEST_EVENT_TOKEN_ATTRIBUTE, eventToken.toString());
        request.setAttribute(VISITOR_KEY_ATTRIBUTE, visitorKey);
        request.setAttribute(EVENT_TOKEN_ATTRIBUTE, eventToken);
        return true;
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

        Object visitorKeyAttribute = request.getAttribute(VISITOR_KEY_ATTRIBUTE);
        Object eventTokenAttribute = request.getAttribute(EVENT_TOKEN_ATTRIBUTE);
        if (!(visitorKeyAttribute instanceof String visitorKey)
                || !(eventTokenAttribute instanceof UUID eventToken)) {
            return;
        }

        String pagePath = request.getRequestURI().substring(request.getContextPath().length());
        String postId = request.getParameter("id");
        if (pagePath.endsWith("/posts/detail") && postId != null && postId.matches("\\d+")) {
            pagePath += "?id=" + postId;
        }
        try {
            visitorStatisticsService.recordVisit(eventToken, siteId, visitorKey, pagePath,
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
