package com.hjh.practice.mapper.statistics;

import com.hjh.practice.dto.statistics.ContentDailyStat;
import com.hjh.practice.dto.statistics.ContentStatisticsSummary;
import com.hjh.practice.dto.statistics.PopularContentStat;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.OffsetDateTime;
import java.util.List;

@Mapper
public interface ContentStatisticsMapper {

    ContentStatisticsSummary selectSummary(@Param("siteId") String siteId,
                                           @Param("startAt") OffsetDateTime startAt,
                                           @Param("endAt") OffsetDateTime endAt,
                                           @Param("contentType") String contentType,
                                           @Param("categoryId") Long categoryId,
                                           @Param("tagId") Long tagId);

    List<ContentDailyStat> selectDailyStats(@Param("siteId") String siteId,
                                            @Param("startAt") OffsetDateTime startAt,
                                            @Param("endAt") OffsetDateTime endAt,
                                            @Param("timeZone") String timeZone,
                                            @Param("contentType") String contentType,
                                            @Param("categoryId") Long categoryId,
                                            @Param("tagId") Long tagId);

    List<PopularContentStat> selectPopularContents(@Param("siteId") String siteId,
                                                   @Param("startAt") OffsetDateTime startAt,
                                                   @Param("endAt") OffsetDateTime endAt,
                                                   @Param("contentType") String contentType,
                                                   @Param("categoryId") Long categoryId,
                                                   @Param("tagId") Long tagId,
                                                   @Param("sortBy") String sortBy,
                                                   @Param("sortDirection") String sortDirection,
                                                   @Param("limit") int limit,
                                                   @Param("offset") long offset);

    long countPopularContents(@Param("siteId") String siteId,
                              @Param("startAt") OffsetDateTime startAt,
                              @Param("endAt") OffsetDateTime endAt,
                              @Param("contentType") String contentType,
                              @Param("categoryId") Long categoryId,
                              @Param("tagId") Long tagId);

    List<PopularContentStat> selectPopularContentsForExport(@Param("siteId") String siteId,
                                                            @Param("startAt") OffsetDateTime startAt,
                                                            @Param("endAt") OffsetDateTime endAt,
                                                            @Param("contentType") String contentType,
                                                            @Param("categoryId") Long categoryId,
                                                            @Param("tagId") Long tagId,
                                                            @Param("sortBy") String sortBy,
                                                            @Param("sortDirection") String sortDirection);
}
