package com.hjh.practice.mapper.site;

import com.hjh.practice.dto.site.SitePopup;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;
import java.util.List;

@Mapper
public interface SitePopupMapper {

    List<SitePopup> selectPopups(@Param("siteId") String siteId,
                                 @Param("status") String status,
                                 @Param("popupType") String popupType,
                                 @Param("now") LocalDateTime now);

    SitePopup selectPopup(@Param("siteId") String siteId, @Param("popupId") Long popupId);

    int insertPopup(@Param("siteId") String siteId, @Param("popup") SitePopup popup);

    int updatePopup(@Param("siteId") String siteId, @Param("popup") SitePopup popup);

    int updatePopupVisibility(@Param("siteId") String siteId,
                              @Param("popupId") Long popupId,
                              @Param("visible") boolean visible);

    int deletePopup(@Param("siteId") String siteId, @Param("popupId") Long popupId);
}
