package com.dsedu.controller;

import com.dsedu.mapper.MealPlanMapper;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class MealPlanController {

    private final MealPlanMapper mealPlanMapper;

    @GetMapping("/mealPlanMng")
    public String mealPlanMngPage() {
        return "admin/mealPlanMng";
    }

    @PostMapping("/api/meals/list")
    @ResponseBody
    public Map<String, Object> selectMealPlanList(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> param = (reqBody != null) ? new HashMap<>(reqBody) : new HashMap<>();

        int page = parseIntOrDefault(param.get("page"), 1);
        int rows = parseIntOrDefault(param.get("rows"), 20);
        if (page < 1) page = 1;
        if (rows < 1) rows = 20;

        param.put("offset", (page - 1) * rows);
        param.put("limit", rows);

        Map<String, Object> result = new HashMap<>();
        try {
            int records = mealPlanMapper.selectMealPlanCount(param);
            List list = mealPlanMapper.selectMealPlanPaged(param);
            if (list == null) list = Collections.emptyList();

            int totalPages = (records == 0) ? 0 : (int) Math.ceil((double) records / rows);

            result.put("success", true);
            result.put("page", page);
            result.put("total", totalPages);
            result.put("records", records);
            result.put("rows", list);
        } catch (Exception e) {
            result.put("success", false);
            result.put("page", 1);
            result.put("total", 0);
            result.put("records", 0);
            result.put("rows", Collections.emptyList());
            result.put("message", "식단 목록 조회 중 오류가 발생했습니다.");
        }
        return result;
    }

    @PostMapping("/api/meals/save")
    @ResponseBody
    public Map<String, Object> saveMealPlan(@RequestBody Map<String, Object> payload, HttpSession session) {
        if (payload == null) {
            return Map.of("success", false, "message", "저장할 데이터가 없습니다.");
        }

        Map<String, Object> param = new HashMap<>(payload);
        String mealDt = param.get("mealDt") != null ? String.valueOf(param.get("mealDt")).trim() : "";
        String mealTitle = param.get("mealTitle") != null ? String.valueOf(param.get("mealTitle")).trim() : "";
        String menuItems = param.get("menuItems") != null ? String.valueOf(param.get("menuItems")).trim() : "";

        if (mealDt.isEmpty() || mealTitle.isEmpty() || menuItems.isEmpty()) {
            return Map.of("success", false, "message", "식단일자, 식단명, 메뉴 구성은 필수 입력 항목입니다.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        param.put("regId", actorId);
        param.put("updId", actorId);
        param.putIfAbsent("mealType", "LUNCH");
        param.putIfAbsent("useYn", "Y");

        Object seq = param.get("mealSeq");
        boolean isUpdate = seq != null && !String.valueOf(seq).trim().isEmpty();

        try {
            if (isUpdate) {
                mealPlanMapper.updateMealPlan(param);
            } else {
                mealPlanMapper.insertMealPlan(param);
            }
            return Map.of("success", true, "message", "식단이 저장되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "식단 저장 중 오류가 발생했습니다.");
        }
    }

    @PostMapping("/api/meals/delete")
    @ResponseBody
    public Map<String, Object> deleteMealPlan(@RequestBody Map<String, Object> payload) {
        if (payload == null || !(payload.get("mealSeqList") instanceof List<?> rawList) || rawList.isEmpty()) {
            return Map.of("success", false, "message", "삭제할 식단을 선택하세요.");
        }

        List<Long> seqList = new ArrayList<>();
        for (Object item : rawList) {
            if (item != null) {
                try {
                    seqList.add(Long.parseLong(String.valueOf(item).trim()));
                } catch (NumberFormatException ignored) {
                }
            }
        }

        if (seqList.isEmpty()) {
            return Map.of("success", false, "message", "유효한 식단 번호가 없습니다.");
        }

        try {
            int deleted = mealPlanMapper.deleteMealPlans(seqList);
            return Map.of("success", deleted > 0, "message", deleted + "건의 식단이 삭제되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "식단 삭제 중 오류가 발생했습니다.");
        }
    }

    private int parseIntOrDefault(Object val, int defaultVal) {
        if (val == null) return defaultVal;
        try {
            return Integer.parseInt(String.valueOf(val).trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private String extractUserId(Object loginUser) {
        if (loginUser == null) return "";
        if (loginUser instanceof Map<?, ?> m && m.get("userId") != null) {
            return String.valueOf(m.get("userId")).trim();
        }
        try {
            var getter = loginUser.getClass().getMethod("getUserId");
            Object val = getter.invoke(loginUser);
            return val != null ? String.valueOf(val).trim() : "";
        } catch (Exception ignored) {
            return "";
        }
    }

    @GetMapping("/mealPlanForm")
    public String mealPlanFormPage(
            @RequestParam(value = "mealSeq", required = false) Long mealSeq,
            Model model) {
        model.addAttribute("mealSeq", mealSeq);
        if (mealSeq != null) {
            Map<String, Object> detail = mealPlanMapper.selectMealPlanDetail(mealSeq);
            model.addAttribute("mealDetail", detail != null ? detail : Collections.emptyMap());
        } else {
            model.addAttribute("mealDetail", Collections.emptyMap());
        }
        return "admin/mealPlanForm";
    }


    @GetMapping("/api/meals/excel/download")
    public void downloadMealExcel(
            @RequestParam(value = "startDt", required = false) String startDt,
            @RequestParam(value = "endDt", required = false) String endDt,
            @RequestParam(value = "mealType", required = false) String mealType,
            @RequestParam(value = "keyword", required = false) String keyword,
            @RequestParam(value = "useYn", required = false) String useYn,
            HttpServletResponse response) throws IOException {

        Map<String, Object> param = new HashMap<>();
        param.put("startDt", strVal(startDt));
        param.put("endDt", strVal(endDt));
        param.put("mealType", strVal(mealType));
        param.put("keyword", strVal(keyword));
        param.put("useYn", strVal(useYn));

        List<?> list = mealPlanMapper.selectMealPlanAll(param);
        if (list == null) list = Collections.emptyList();

        String[] headers = {"식단일자", "식사구분", "식단명", "메뉴구성", "열량(kcal)", "알레르기/비고", "사용여부"};

        try (Workbook wb = new XSSFWorkbook()) {
            Sheet sheet = wb.createSheet("식단표");

            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
            }

            int rowIdx = 1;
            for (Object obj : list) {
                if (!(obj instanceof Map<?, ?> row)) {
                    continue;
                }

                Row dataRow = sheet.createRow(rowIdx++);
                dataRow.createCell(0).setCellValue(strVal(row.get("mealDt")));
                dataRow.createCell(1).setCellValue(normalizeMealTypeCode(strVal(row.get("mealType"))));
                dataRow.createCell(2).setCellValue(strVal(row.get("mealTitle")));
                dataRow.createCell(3).setCellValue(strVal(row.get("menuItems")));

                Object kcalObj = row.get("kcal");
                if (kcalObj != null && !String.valueOf(kcalObj).trim().isEmpty()) {
                    try {
                        dataRow.createCell(4).setCellValue(Double.parseDouble(String.valueOf(kcalObj).trim()));
                    } catch (NumberFormatException e) {
                        dataRow.createCell(4).setCellValue(strVal(kcalObj));
                    }
                } else {
                    dataRow.createCell(4).setCellValue("");
                }

                dataRow.createCell(5).setCellValue(strVal(row.get("allergyInfo")));
                dataRow.createCell(6).setCellValue(strVal(row.get("useYn")).isEmpty() ? "Y" : strVal(row.get("useYn")));
            }

            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            String encodedName = URLEncoder.encode("식단표_목록.xlsx", StandardCharsets.UTF_8).replace("+", "%20");
            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader("Content-Disposition", "attachment; filename=\"meal_plan.xlsx\"; filename*=UTF-8''" + encodedName);
            wb.write(response.getOutputStream());
            response.flushBuffer();
        }
    }

    @PostMapping("/api/meals/excel/upload")
    @ResponseBody
    public Map<String, Object> uploadMealExcel(
            @RequestParam("file") MultipartFile file,
            HttpSession session) {

        if (file == null || file.isEmpty()) {
            return Map.of("success", false, "message", "업로드할 엑셀(.xlsx) 파일을 선택하세요.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        int insertedCount = 0;
        int skippedCount = 0;

        try (InputStream is = file.getInputStream(); Workbook wb = new XSSFWorkbook(is)) {
            Sheet sheet = wb.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();

            for (int r = 1; r <= lastRow; r++) {
                Row row = sheet.getRow(r);
                if (row == null) continue;

                String mealDt = getCellString(row.getCell(0));
                String mealTypeRaw = getCellString(row.getCell(1));
                String mealTitle = getCellString(row.getCell(2));
                String menuItems = getCellString(row.getCell(3));
                String kcalStr = getCellString(row.getCell(4));
                String allergyInfo = getCellString(row.getCell(5));
                String useYnRaw = getCellString(row.getCell(6));

                if (mealDt.isEmpty() || mealTitle.isEmpty() || menuItems.isEmpty()) {
                    skippedCount++;
                    continue;
                }

                String mealType = normalizeMealTypeCode(mealTypeRaw);
                if (mealType.isEmpty()) mealType = "LUNCH";

                String useYn = ("N".equalsIgnoreCase(useYnRaw)) ? "N" : "Y";
                Integer kcal = null;
                if (!kcalStr.isEmpty()) {
                    try {
                        kcal = (int) Math.round(Double.parseDouble(kcalStr));
                    } catch (NumberFormatException ignored) {
                    }
                }

                Map<String, Object> param = new HashMap<>();
                param.put("mealDt", mealDt);
                param.put("mealType", mealType);
                param.put("mealTitle", mealTitle);
                param.put("menuItems", menuItems);
                param.put("kcal", kcal);
                param.put("allergyInfo", allergyInfo);
                param.put("useYn", useYn);
                param.put("regId", actorId);

                mealPlanMapper.insertMealPlan(param);
                insertedCount++;
            }

            return Map.of(
                    "success", true,
                    "insertedCount", insertedCount,
                    "skippedCount", skippedCount,
                    "message", insertedCount + "건 등록 완료" + (skippedCount > 0 ? " (누락 " + skippedCount + "건 제외)" : "")
            );
        } catch (Exception e) {
            return Map.of("success", false, "message", "엑셀 업로드 처리 중 오류가 발생했습니다.");
        }
    }

    private String normalizeMealTypeCode(String raw) {
        String v = strVal(raw).toUpperCase(Locale.ROOT);
        return switch (v) {
            case "BREAKFAST", "조식" -> "BREAKFAST";
            case "LUNCH", "중식" -> "LUNCH";
            case "DINNER", "석식" -> "DINNER";
            case "SNACK", "간식" -> "SNACK";
            default -> v;
        };
    }

    private String getCellString(Cell cell) {
        if (cell == null) return "";
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue().trim();
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    yield cell.getLocalDateTimeCellValue().toLocalDate().toString();
                }
                double d = cell.getNumericCellValue();
                yield (d == Math.rint(d)) ? String.valueOf((long) d) : String.valueOf(d);
            }
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case FORMULA -> {
                try {
                    yield cell.getStringCellValue().trim();
                } catch (IllegalStateException e) {
                    double d = cell.getNumericCellValue();
                    yield (d == Math.rint(d)) ? String.valueOf((long) d) : String.valueOf(d);
                }
            }
            default -> "";
        };
    }

    private String strVal(Object val) {
        return val == null ? "" : String.valueOf(val).trim();
    }



}