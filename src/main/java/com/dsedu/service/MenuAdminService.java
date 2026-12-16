package com.dsedu.service;

import com.dsedu.mapper.InstructorMapper;
import com.dsedu.mapper.MenuMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class MenuAdminService {
    private MenuMapper menuMapper;
    // Service 계층 예시
    @Transactional
    public int deleteMenu(String menuId, String roleCd) {
        String targetMenuId = menuId == null ? "" : menuId.trim();
        System.out.println("targetMenuId :::::{} " + targetMenuId);
        if (targetMenuId.isEmpty()) {
            return 0;
        }
        String targetRoleCd = (roleCd == null || roleCd.trim().isEmpty()) ? "ADMIN" : roleCd.trim();
        System.out.println("targetRoleCd :::::{} " + targetRoleCd);
        Map<String, Object> param = new HashMap<>();
        param.put("menuId", targetMenuId);
        param.put("roleCd", targetRoleCd);
        System.out.println("param :::::{} " + param);
        return   menuMapper.deleteRoleMenuAuth(param);
//        return menuMapper.deleteMenuMaster(param);
    }

}
