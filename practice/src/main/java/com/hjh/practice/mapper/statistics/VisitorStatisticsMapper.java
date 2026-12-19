package com.hjh.practice.mapper.statistics;

import com.hjh.practice.dto.statistics.VisitorDailyStat;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.OffsetDateTime;
import java.util.List;

@Mapper
public interface VisitorStatisticsMapper {

    int insertVisit(@Param("siteId") String siteId,
                    @Param("visitorKey") String visitorKey,
                    @Param("pagePath") String pagePath);

    List<VisitorDailyStat> selectDailyStats(@Param("siteId") String siteId,
                                            @Param("startAt") OffsetDateTime startAt,
                                            @Param("endAt") OffsetDateTime endAt,
                                            @Param("timeZone") String timeZone);
}
