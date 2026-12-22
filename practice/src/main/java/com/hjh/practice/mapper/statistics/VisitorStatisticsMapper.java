package com.hjh.practice.mapper.statistics;

import com.hjh.practice.dto.statistics.VisitorDailyStat;
import com.hjh.practice.dto.statistics.VisitorBreakdownStat;
import com.hjh.practice.dto.statistics.VisitorSummaryStat;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.OffsetDateTime;
import java.util.UUID;
import java.util.List;

@Mapper
public interface VisitorStatisticsMapper {

    int insertVisit(@Param("eventToken") UUID eventToken,
                    @Param("siteId") String siteId,
                    @Param("visitorKey") String visitorKey,
                    @Param("pagePath") String pagePath,
                    @Param("referrerType") String referrerType,
                    @Param("deviceType") String deviceType);

    int updateVisitDuration(@Param("eventToken") UUID eventToken,
                            @Param("visitorKey") String visitorKey,
                            @Param("durationSeconds") int durationSeconds);

    List<VisitorDailyStat> selectDailyStats(@Param("siteId") String siteId,
                                            @Param("startAt") OffsetDateTime startAt,
                                            @Param("endAt") OffsetDateTime endAt,
                                            @Param("timeZone") String timeZone);

    VisitorSummaryStat selectSummary(@Param("siteId") String siteId,
                                     @Param("startAt") OffsetDateTime startAt,
                                     @Param("endAt") OffsetDateTime endAt);

    List<VisitorBreakdownStat> selectReferrerStats(@Param("siteId") String siteId,
                                                   @Param("startAt") OffsetDateTime startAt,
                                                   @Param("endAt") OffsetDateTime endAt);

    List<VisitorBreakdownStat> selectDeviceStats(@Param("siteId") String siteId,
                                                 @Param("startAt") OffsetDateTime startAt,
                                                 @Param("endAt") OffsetDateTime endAt);

    List<VisitorBreakdownStat> selectHourlyStats(@Param("siteId") String siteId,
                                                 @Param("startAt") OffsetDateTime startAt,
                                                 @Param("endAt") OffsetDateTime endAt,
                                                 @Param("timeZone") String timeZone);

    List<VisitorBreakdownStat> selectPopularPages(@Param("siteId") String siteId,
                                                  @Param("startAt") OffsetDateTime startAt,
                                                  @Param("endAt") OffsetDateTime endAt);
}
