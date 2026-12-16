package com.dsedu.controller;

import com.dsedu.mapper.OrgDeptMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@Controller
@RequiredArgsConstructor
public class AdminOrgController {

    private final OrgDeptMapper orgDeptMapper;

    @GetMapping("/admin/org")
    public String orgManagePage() {
        return "admin/orgManage";
    }

    @GetMapping("/admin/api/org/tree")
    @ResponseBody
    public Map<String, Object> getOrgTree(
            @RequestParam(value = "keyword", required = false) String keyword,
            @RequestParam(value = "useYn", required = false) String useYn) {
        List list = orgDeptMapper.selectOrgDeptList(keyword, useYn);
        return Map.of("success", true, "list", list);
    }

    @PostMapping("/admin/api/org/save")
    @ResponseBody
    public Map<String, Object> saveOrgDept(@RequestBody Map<String, Object> body) {
        Object deptSeq = body.get("deptSeq");
        if (deptSeq == null || String.valueOf(deptSeq).isBlank()) {
            orgDeptMapper.insertOrgDept(body);
        } else {
            orgDeptMapper.updateOrgDept(body);
        }
        return Map.of("success", true, "message", "조직 정보가 저장되었습니다.");
    }
}
