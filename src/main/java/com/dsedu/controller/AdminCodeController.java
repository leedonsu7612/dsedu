package com.dsedu.controller;
import com.dsedu.domain.CodeGrpVO;

import com.dsedu.mapper.CodeMapper;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/admin/api/code")
public class AdminCodeController {

    private final CodeMapper codeMapper;

    public AdminCodeController(CodeMapper codeMapper) {
        this.codeMapper = codeMapper;
    }


    @GetMapping("/codeMng")
    public String codeMng() {
        return "admin/codeMng";
    }

    @GetMapping("/api/code/groups")
    @ResponseBody
    public List<CodeGrpVO> getCodeGroups() {
        return codeMapper.selectCodeGroups();
    }

    @GetMapping("/details")
    public ResponseEntity<List> selectCodeDetails(
            @RequestParam(value = "grpCd", required = false) String grpCd) {
        String targetGrpCd = grpCd != null ? grpCd.trim().toUpperCase() : "";
        if (targetGrpCd.isEmpty()) {
            return ResponseEntity.ok(Collections.emptyList());
        }
        List list = codeMapper.selectCodeDetails(targetGrpCd);
        return ResponseEntity.ok(list != null ? list : Collections.emptyList());
    }

    @PostMapping("/details/save")
    public ResponseEntity saveCodeDetail(@RequestBody Map<String, Object> param) {
        Map<String, Object> result = new HashMap<>();

        String grpCd = param.get("grpCd") != null ? String.valueOf(param.get("grpCd")).trim().toUpperCase() : "";
        String dtlCd = param.get("dtlCd") != null ? String.valueOf(param.get("dtlCd")).trim().toUpperCase() : "";
        String dtlNm = param.get("dtlNm") != null ? String.valueOf(param.get("dtlNm")).trim() : "";
        String useYn = param.get("useYn") != null ? String.valueOf(param.get("useYn")).trim().toUpperCase() : "Y";

        int sortOrdr = 1;
        if (param.get("sortOrdr") != null && !String.valueOf(param.get("sortOrdr")).trim().isEmpty()) {
            try {
                sortOrdr = Integer.parseInt(String.valueOf(param.get("sortOrdr")).trim());
            } catch (NumberFormatException ignored) {
                sortOrdr = 1;
            }
        }

        if (grpCd.isEmpty()) {
            result.put("success", false);
            result.put("message", "먼저 좌측에서 코드 그룹을 선택하세요.");
            return ResponseEntity.badRequest().body(result);
        }
        if (dtlCd.isEmpty()) {
            result.put("success", false);
            result.put("message", "상세코드를 입력하세요.");
            return ResponseEntity.badRequest().body(result);
        }
        if (dtlNm.isEmpty()) {
            result.put("success", false);
            result.put("message", "상세코드명을 입력하세요.");
            return ResponseEntity.badRequest().body(result);
        }
        if (!"Y".equals(useYn) && !"N".equals(useYn)) {
            useYn = "Y";
        }

        Map<String, Object> saveParam = new HashMap<>();
        saveParam.put("grpCd", grpCd);
        saveParam.put("dtlCd", dtlCd);
        saveParam.put("dtlNm", dtlNm);
        saveParam.put("sortOrdr", sortOrdr);
        saveParam.put("useYn", useYn);

        try {
            codeMapper.mergeCodeDetail(saveParam);
            result.put("success", true);
            result.put("message", "상세코드가 저장되었습니다.");
            result.put("grpCd", grpCd);
            result.put("dtlCd", dtlCd);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "상세코드 저장 중 오류가 발생했습니다: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(result);
        }
    }

    @PostMapping("/groups/save")
    public ResponseEntity saveCodeGroup(@RequestBody Map<String, Object> param) {
        Map<String, Object> result = new HashMap<>();

        String grpCd = param.get("grpCd") != null ? String.valueOf(param.get("grpCd")).trim().toUpperCase() : "";
        String grpNm = param.get("grpNm") != null ? String.valueOf(param.get("grpNm")).trim() : "";
        String useYn = param.get("useYn") != null ? String.valueOf(param.get("useYn")).trim().toUpperCase() : "Y";

        if (grpCd.isEmpty()) {
            result.put("success", false);
            result.put("message", "그룹코드를 입력하세요.");
            return ResponseEntity.badRequest().body(result);
        }
        if (grpNm.isEmpty()) {
            result.put("success", false);
            result.put("message", "그룹명을 입력하세요.");
            return ResponseEntity.badRequest().body(result);
        }
        if (!"Y".equals(useYn) && !"N".equals(useYn)) {
            useYn = "Y";
        }

        Map<String, Object> saveParam = new HashMap<>();
        saveParam.put("grpCd", grpCd);
        saveParam.put("grpNm", grpNm);
        saveParam.put("useYn", useYn);

        try {
            codeMapper.mergeCodeGroup(saveParam);
            result.put("success", true);
            result.put("message", "코드 그룹이 저장되었습니다.");
            result.put("grpCd", grpCd);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "코드 그룹 저장 중 오류가 발생했습니다: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(result);
        }
    }

    @PostMapping("/groups/delete")
    public ResponseEntity deleteCodeGroup(@RequestBody Map<String, Object> param) {
        Map<String, Object> result = new HashMap<>();

        String grpCd = param.get("grpCd") != null
                ? String.valueOf(param.get("grpCd")).trim().toUpperCase()
                : "";

        if (grpCd.isEmpty()) {
            result.put("success", false);
            result.put("message", "삭제할 그룹코드를 선택하세요.");
            return ResponseEntity.badRequest().body(result);
        }

        try {
            int dtlCount = codeMapper.countCodeDetailsByGrpCd(grpCd);
            if (dtlCount > 0) {
                result.put("success", false);
                result.put("message", "하위 상세코드(" + dtlCount + "건)가 존재하여 코드 그룹을 삭제할 수 없습니다. 상세코드를 먼저 삭제하세요.");
                return ResponseEntity.badRequest().body(result);
            }

            int deleted = codeMapper.deleteCodeGroup(grpCd);
            if (deleted > 0) {
                result.put("success", true);
                result.put("message", "코드 그룹이 삭제되었습니다.");
                result.put("grpCd", grpCd);
                return ResponseEntity.ok(result);
            }

            result.put("success", false);
            result.put("message", "삭제할 코드 그룹 데이터를 찾지 못했습니다.");
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(result);
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "코드 그룹 삭제 중 오류가 발생했습니다: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(result);
        }
    }

    @PostMapping("/details/delete")
    public ResponseEntity deleteCodeDetail(@RequestBody Map<String, Object> param) {
        Map<String, Object> result = new HashMap<>();

        String grpCd = param.get("grpCd") != null
                ? String.valueOf(param.get("grpCd")).trim().toUpperCase()
                : "";
        String dtlCd = param.get("dtlCd") != null
                ? String.valueOf(param.get("dtlCd")).trim().toUpperCase()
                : "";

        if (grpCd.isEmpty() || dtlCd.isEmpty()) {
            result.put("success", false);
            result.put("message", "삭제할 그룹코드와 상세코드를 선택하세요.");
            return ResponseEntity.badRequest().body(result);
        }

        Map<String, Object> delParam = new HashMap<>();
        delParam.put("grpCd", grpCd);
        delParam.put("dtlCd", dtlCd);

        try {
            int deleted = codeMapper.deleteCodeDetail(delParam);
            if (deleted > 0) {
                result.put("success", true);
                result.put("message", "상세코드가 삭제되었습니다.");
                result.put("grpCd", grpCd);
                result.put("dtlCd", dtlCd);
                return ResponseEntity.ok(result);
            }

            result.put("success", false);
            result.put("message", "삭제할 상세코드 데이터를 찾지 못했습니다.");
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(result);
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "상세코드 삭제 중 오류가 발생했습니다: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(result);
        }
    }
}