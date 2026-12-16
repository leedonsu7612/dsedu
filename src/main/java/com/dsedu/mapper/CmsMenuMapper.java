package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface CmsMenuMapper {

    List selectActiveCmsMenus(@Param("menuArea") String menuArea);

    int selectCmsMenuCount(Map<String, Object> param);

    List selectCmsMenuList(Map<String, Object> param);

    Map<String, Object> selectCmsMenuDetail(@Param("menuSeq") Long menuSeq);

    int insertCmsMenu(Map<String, Object> param);

    int updateCmsMenu(Map<String, Object> param);

    int updateCmsMenuUseYn(Map<String, Object> param);
}
