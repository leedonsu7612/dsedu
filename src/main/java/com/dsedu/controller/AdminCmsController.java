package com.dsedu.controller;

import com.dsedu.mapper.CmsMenuMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequiredArgsConstructor
public class AdminCmsController {

    private final CmsMenuMapper cmsMenuMapper;

    @GetMapping("/admin/cms")
    public String cmsManagePage() {
        return "admin/cmsManage";
    }

    @GetMapping("/api/cms/menus")
    @ResponseBody
    public Map<String, Object> activeMenus(@RequestParam(value = "menuArea", required = false) String menuArea) {
        List menus = cmsMenuMapper.selectActiveCmsMenus(trimToNull(menuArea));
        return Map.of("success", true, "menus", menus != null ? menus : Collections.emptyList());
    }

    @PostMapping("/admin/api/cms/list")
    @ResponseBody
    public Map<String, Object> listMenus(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> body = (reqBody != null) ? reqBody : Collections.emptyMap();
        int page = Math.max(1, parseIntOrDefault(body.get("page"), 1));
        int rows = Math.max(1, Math.min(100, parseIntOrDefault(body.get("rows"), 30)));

        Map<String, Object> param = new HashMap<>();
        param.put("menuArea", trimToNull(body.get("menuArea")));
        param.put("useYn", trimToNull(body.get("useYn")));
        param.put("keyword", trimToNull(body.get("keyword")));
        param.put("offset", (page - 1) * rows);
        param.put("limit", rows);

        int totalCount = cmsMenuMapper.selectCmsMenuCount(param);
        List list = cmsMenuMapper.selectCmsMenuList(param);
        int totalPages = (totalCount == 0) ? 0 : (int) Math.ceil((double) totalCount / rows);

        Map<String, Object> res = new HashMap<>();
        res.put("success", true);
        res.put("page", page);
        res.put("total", totalPages);
        res.put("records", totalCount);
        res.put("rows", list != null ? list : Collections.emptyList());
        return res;
    }

    @GetMapping("/admin/api/cms/{menuSeq}")
    @ResponseBody
    public Map<String, Object> getMenuDetail(@PathVariable("menuSeq") Long menuSeq) {
        Map<String, Object> detail = cmsMenuMapper.selectCmsMenuDetail(menuSeq);
        if (detail == null) {
            return Map.of("success", false, "message", "메뉴 정보를 찾을 수 없습니다.");
        }
        return Map.of("success", true, "data", detail);
    }

    @PostMapping("/admin/api/cms/save")
    @ResponseBody
    public Map<String, Object> saveMenu(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> body = (reqBody != null) ? reqBody : Collections.emptyMap();

        String menuCd = trimToNull(body.get("menuCd"));
        String menuNm = trimToNull(body.get("menuNm"));
        String menuUrl = trimToNull(body.get("menuUrl"));

        if (menuCd == null || menuNm == null || menuUrl == null) {
            return Map.of("success", false, "message", "메뉴 코드, 메뉴명, URL을 모두 입력해 주세요.");
        }
        if (!isSafeUrl(menuUrl)) {
            return Map.of("success", false, "message", "URL은 /로 시작하거나 http(s):// 형식이어야 합니다.");
        }

        String menuArea = normalizeMenuArea(trimToNull(body.get("menuArea")));
        String targetYn = "Y".equalsIgnoreCase(trimToNull(body.get("targetYn"))) ? "Y" : "N";
        String useYn = "N".equalsIgnoreCase(trimToNull(body.get("useYn"))) ? "N" : "Y";
        int sortNo = Math.max(1, parseIntOrDefault(body.get("sortNo"), 1));

        Map<String, Object> param = new HashMap<>();
        param.put("menuCd", menuCd.toUpperCase());
        param.put("menuNm", menuNm);
        param.put("menuUrl", menuUrl);
        param.put("menuArea", menuArea);
        param.put("targetYn", targetYn);
        param.put("sortNo", sortNo);
        param.put("useYn", useYn);

        Long menuSeq = parseLongOrNull(body.get("menuSeq"));
        if (menuSeq != null && menuSeq > 0) {
            param.put("menuSeq", menuSeq);
            cmsMenuMapper.updateCmsMenu(param);
            return Map.of("success", true, "message", "CMS 메뉴가 수정되었습니다.", "menuSeq", menuSeq);
        } else {
            cmsMenuMapper.insertCmsMenu(param);
            return Map.of("success", true, "message", "새 CMS 메뉴가 등록되었습니다.");
        }
    }

    @PostMapping("/admin/api/cms/{menuSeq}/useYn")
    @ResponseBody
    public Map<String, Object> toggleMenuUseYn(
            @PathVariable("menuSeq") Long menuSeq,
            @RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> body = (reqBody != null) ? reqBody : Collections.emptyMap();
        String useYn = "N".equalsIgnoreCase(trimToNull(body.get("useYn"))) ? "N" : "Y";

        Map<String, Object> param = new HashMap<>();
        param.put("menuSeq", menuSeq);
        param.put("useYn", useYn);

        int updated = cmsMenuMapper.updateCmsMenuUseYn(param);
        if (updated == 0) {
            return Map.of("success", false, "message", "대상 메뉴를 찾을 수 없습니다.");
        }
        return Map.of("success", true, "message", "사용 여부가 변경되었습니다.");
    }

    private String normalizeMenuArea(String area) {
        if ("SIDE".equalsIgnoreCase(area)) return "SIDE";
        if ("QUICK".equalsIgnoreCase(area)) return "QUICK";
        return "TOP";
    }

    private boolean isSafeUrl(String url) {
        return url.startsWith("/") || url.startsWith("https://") || url.startsWith("http://");
    }

    private String trimToNull(Object val) {
        if (val == null) return null;
        String s = String.valueOf(val).trim();
        return s.isEmpty() ? null : s;
    }

    private int parseIntOrDefault(Object val, int def) {
        if (val == null) return def;
        try {
            return Integer.parseInt(String.valueOf(val).trim());
        } catch (Exception e) {
            return def;
        }
    }

    private Long parseLongOrNull(Object val) {
        if (val == null) return null;
        String s = String.valueOf(val).trim();
        if (s.isEmpty()) return null;
        try {
            return Long.parseLong(s);
        } catch (Exception e) {
            return null;
        }
    }
}
