package com.dsedu.mapper;

import com.dsedu.domain.MenuVO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface MenuMapper {

    /** 전체 메뉴 목록 조회 */
    List selectMenuList(@Param("menuType") String menuType);

    /** 권한별 허용 메뉴 목록 조회 */
    List selectAllowedMenusByRole(@Param("roleCd") String roleCd);

    /** 메뉴 등록 */
    int insertMenu(Map<String, Object> param);

    /** 메뉴 수정 */
    int updateMenu(Map<String, Object> param);

    /** 메뉴 삭제 */
    int deleteMenu(@Param("menuId") String menuId);

    /** 권한별 메뉴 권한 저장(병합) */
    int mergeRoleMenu(Map<String, Object> param);

    List<MenuVO> selectMenuWithAuth(@Param("roleCd") String roleCd);

    int mergeMenu(MenuVO menuVO);

    int mergeRoleMenu(MenuVO menuVO);

    List<MenuVO> selectMenusByRole(@Param("roleCd") String roleCd);

    int deleteRoleMenuAuth(Map<String, Object> param);
    int deleteMenu(Map<String, Object> param);

}
