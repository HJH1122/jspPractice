package com.hjh.practice.mapper.site;

import com.hjh.practice.dto.site.SitePopup;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface SitePopupMapper {

    List<SitePopup> selectPopups(@Param("siteId") String siteId);
}
