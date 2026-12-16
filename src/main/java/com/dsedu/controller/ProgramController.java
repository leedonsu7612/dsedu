package com.dsedu.controller;

import com.dsedu.mapper.ProgramMapper;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletResponse;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

import org.apache.poi.ss.usermodel.DateUtil;
import org.springframework.web.multipart.MultipartFile;

import java.io.InputStream;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class ProgramController {

    private final ProgramMapper programMapper;

    @GetMapping("/programMng")
    public String programMngPage() {
        return "admin/programMng";
    }

    @GetMapping("/programForm")
    public String programFormPage(
            @RequestParam(value = "progSeq", required = false) Long progSeq,
            Model model) {
        model.addAttribute("progSeq", progSeq);
        if (progSeq != null) {
            Map<String, Object> detail = programMapper.selectProgramDetail(progSeq);
            model.addAttribute("programDetail", detail != null ? detail : Collections.emptyMap());
        } else {
            model.addAttribute("programDetail", Collections.emptyMap());
        }
        return "admin/programForm";
    }

    @GetMapping("/api/programs/{progSeq}")
    @ResponseBody
    public Map<String, Object> selectProgramDetail(@PathVariable("progSeq") Long progSeq) {
        Map<String, Object> detail = programMapper.selectProgramDetail(progSeq);
        if (detail == null) {
            return Map.of("success", false, "message", "해당 프로그램 데이터가 없습니다.");
        }
        return Map.of("success", true, "data", detail);
    }

    @PostMapping("/api/programs/list")
    @ResponseBody
    public Map<String, Object> selectProgramList(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> param = (reqBody != null) ? new HashMap<>(reqBody) : new HashMap<>();

        int page = parseIntOrDefault(param.get("page"), 1);
        int rows = parseIntOrDefault(param.get("rows"), 20);
        if (page < 1) {
            page = 1;
        }
        if (rows < 1) {
            rows = 20;
        }

        param.put("offset", (page - 1) * rows);
        param.put("limit", rows);

        Map<String, Object> result = new HashMap<>();
        try {
            int records = programMapper.selectProgramCount(param);
            List list = programMapper.selectProgramPaged(param);
            if (list == null) {
                list = Collections.emptyList();
            }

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
            result.put("message", "프로그램 목록 조회 중 오류가 발생했습니다.");
        }
        return result;
    }

    @PostMapping("/api/programs/save")
    @ResponseBody
    public Map<String, Object> saveProgram(@RequestBody Map<String, Object> payload, HttpSession session) {
        if (payload == null) {
            return Map.of("success", false, "message", "저장할 데이터가 없습니다.");
        }

        Map<String, Object> param = new HashMap<>(payload);
        String progCd = strVal(param.get("progCd"));
        String progNm = strVal(param.get("progNm"));

        if (progCd.isEmpty() || progNm.isEmpty()) {
            return Map.of("success", false, "message", "프로그램 코드와 프로그램명은 필수 입력 항목입니다.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        param.put("progCd", progCd);
        param.put("progNm", progNm);
        param.put("regId", actorId);
        param.put("updId", actorId);
        param.putIfAbsent("progType", "ONLINE");
        param.putIfAbsent("useYn", "Y");

        Object seq = param.get("progSeq");
        boolean isUpdate = seq != null && !String.valueOf(seq).trim().isEmpty();

        try {
            if (isUpdate) {
                programMapper.updateProgram(param);
            } else {
                programMapper.insertProgram(param);
            }
            return Map.of("success", true, "message", "프로그램이 저장되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "프로그램 저장 중 오류가 발생했습니다.");
        }
    }

    @PostMapping("/api/programs/delete")
    @ResponseBody
    public Map<String, Object> deletePrograms(@RequestBody Map<String, Object> payload) {
        if (payload == null || !(payload.get("progSeqList") instanceof List<?> rawList) || rawList.isEmpty()) {
            return Map.of("success", false, "message", "삭제할 프로그램을 선택하세요.");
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
            return Map.of("success", false, "message", "유효한 프로그램 번호가 없습니다.");
        }

        try {
            int deleted = programMapper.deletePrograms(seqList);
            return Map.of("success", deleted > 0, "message", deleted + "건의 프로그램이 삭제되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "프로그램 삭제 중 오류가 발생했습니다.");
        }
    }

    private String strVal(Object val) {
        return val == null ? "" : String.valueOf(val).trim();
    }

    private int parseIntOrDefault(Object val, int defaultVal) {
        if (val == null) {
            return defaultVal;
        }
        try {
            return Integer.parseInt(String.valueOf(val).trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private String extractUserId(Object loginUser) {
        if (loginUser == null) {
            return "";
        }
        if (loginUser instanceof Map<?, ?> m && m.get("userId") != null) {
            return String.valueOf(m.get("userId")).trim();
        }
        try {
            Method getter = loginUser.getClass().getMethod("getUserId");
            Object val = getter.invoke(loginUser);
            return val != null ? String.valueOf(val).trim() : "";
        } catch (Exception ignored) {
            return "";
        }
    }

    @GetMapping("/api/programs/excel/download")
    public void downloadProgramExcel(
            @RequestParam(value = "startDt", required = false) String startDt,
            @RequestParam(value = "endDt", required = false) String endDt,
            @RequestParam(value = "progType", required = false) String progType,
            @RequestParam(value = "keyword", required = false) String keyword,
            @RequestParam(value = "useYn", required = false) String useYn,
            HttpServletResponse response) throws IOException {

        Map<String, Object> param = new HashMap<>();
        param.put("startDt", strVal(startDt));
        param.put("endDt", strVal(endDt));
        param.put("progType", strVal(progType));
        param.put("keyword", strVal(keyword));
        param.put("useYn", strVal(useYn));

        List<?> list = programMapper.selectProgramAll(param);
        if (list == null) {
            list = Collections.emptyList();
        }

        String[] headers = {
                "프로그램코드", "프로그램명", "운영구분", "시작일", "종료일",
                "강사/담당자", "모집정원", "사용여부", "프로그램 개요", "등록일시"
        };

        try (Workbook wb = new XSSFWorkbook()) {
            Sheet sheet = wb.createSheet("프로그램목록");

            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
            }

            int rowIdx = 1;
 //           for (Map<String, Object> row : list) {
            for (Object obj : list) {
                if (!(obj instanceof Map<?, ?> row)) {
                    continue;
                }

                Row dataRow = sheet.createRow(rowIdx++);
                dataRow.createCell(0).setCellValue(strVal(row.get("progCd")));
                dataRow.createCell(1).setCellValue(strVal(row.get("progNm")));
                dataRow.createCell(2).setCellValue(formatProgTypeLabel(strVal(row.get("progType"))));
                dataRow.createCell(3).setCellValue(strVal(row.get("startDt")));
                dataRow.createCell(4).setCellValue(strVal(row.get("endDt")));
                dataRow.createCell(5).setCellValue(strVal(row.get("instructor")));

                Object maxCntObj = row.get("maxCnt");
                if (maxCntObj != null && !strVal(maxCntObj).isEmpty()) {
                    try {
                        dataRow.createCell(6).setCellValue(Double.parseDouble(strVal(maxCntObj)));
                    } catch (NumberFormatException e) {
                        dataRow.createCell(6).setCellValue(strVal(maxCntObj));
                    }
                } else {
                    dataRow.createCell(6).setCellValue("");
                }

                String useYnVal = strVal(row.get("useYn"));
                dataRow.createCell(7).setCellValue(useYnVal.isEmpty() ? "Y" : useYnVal);
                dataRow.createCell(8).setCellValue(strVal(row.get("progDesc")));
                dataRow.createCell(9).setCellValue(strVal(row.get("regDt")));
            }

            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            String encodedName = URLEncoder.encode("프로그램_목록.xlsx", StandardCharsets.UTF_8).replace("+", "%20");
            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader(
                    "Content-Disposition",
                    "attachment; filename=\"program_list.xlsx\"; filename*=UTF-8''" + encodedName
            );
            wb.write(response.getOutputStream());
            response.flushBuffer();
        }
    }

    private String formatProgTypeLabel(String raw) {
        String code = strVal(raw).toUpperCase(Locale.ROOT);
        return switch (code) {
            case "ONLINE" -> "온라인";
            case "OFFLINE" -> "오프라인";
            case "HYBRID" -> "혼합(온/오프)";
            default -> strVal(raw);
        };
    }

    @PostMapping("/api/programs/excel/upload")
    @ResponseBody
    public Map<String, Object> uploadProgramExcel(
            @RequestParam("file") MultipartFile file,
            HttpSession session) {

        if (file == null || file.isEmpty()) {
            return Map.of("success", false, "message", "업로드할 엑셀(.xlsx) 파일을 선택하세요.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        int insertedCount = 0;
        int updatedCount = 0;
        int skippedCount = 0;
        List<String> errorMessages = new ArrayList<>();

        try (InputStream is = file.getInputStream(); Workbook wb = new XSSFWorkbook(is)) {
            Sheet sheet = wb.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();

            for (int r = 1; r <= lastRow; r++) {
                Row row = sheet.getRow(r);
                if (row == null) {
                    continue;
                }

                String progCd = getCellString(row.getCell(0));
                String progNm = getCellString(row.getCell(1));
                String progTypeRaw = getCellString(row.getCell(2));
                String startDt = normalizeDateStr(getCellString(row.getCell(3)));
                String endDt = normalizeDateStr(getCellString(row.getCell(4)));
                String instructor = getCellString(row.getCell(5));
                String maxCntStr = getCellString(row.getCell(6));
                String useYnRaw = getCellString(row.getCell(7));
                String progDesc = getCellString(row.getCell(8));

                // 완전 빈 행은 건너뜀
                if (progCd.isEmpty() && progNm.isEmpty() && progTypeRaw.isEmpty() && instructor.isEmpty()) {
                    continue;
                }

                if (progCd.isEmpty() || progNm.isEmpty()) {
                    skippedCount++;
                    errorMessages.add((r + 1) + "행: 프로그램코드 또는 프로그램명이 누락되었습니다.");
                    continue;
                }

                if (!startDt.isEmpty() && !endDt.isEmpty() && startDt.compareTo(endDt) > 0) {
                    skippedCount++;
                    errorMessages.add((r + 1) + "행: 종료일이 시작일보다 빠릅니다.");
                    continue;
                }

                String progType = normalizeProgTypeCode(progTypeRaw);
                if (progType.isEmpty()) {
                    progType = "ONLINE";
                }

                String useYn = "N".equalsIgnoreCase(useYnRaw) ? "N" : "Y";

                Integer maxCnt = null;
                if (!maxCntStr.isEmpty()) {
                    try {
                        maxCnt = (int) Math.round(Double.parseDouble(maxCntStr));
                    } catch (NumberFormatException e) {
                        skippedCount++;
                        errorMessages.add((r + 1) + "행: 모집정원 숫자 형식이 올바르지 않습니다 (" + maxCntStr + ").");
                        continue;
                    }
                }

                Map<String, Object> param = new HashMap<>();
                param.put("progCd", progCd);
                param.put("progNm", progNm);
                param.put("progType", progType);
                param.put("startDt", startDt.isEmpty() ? null : startDt);
                param.put("endDt", endDt.isEmpty() ? null : endDt);
                param.put("instructor", instructor);
                param.put("maxCnt", maxCnt);
                param.put("useYn", useYn);
                param.put("progDesc", progDesc);
                param.put("regId", actorId);
                param.put("updId", actorId);

                try {
                    Map<String, Object> existing = programMapper.selectProgramByCd(progCd);
                    if (existing != null && existing.get("progSeq") != null) {
                        param.put("progSeq", existing.get("progSeq"));
                        programMapper.updateProgram(param);
                        updatedCount++;
                    } else {
                        programMapper.insertProgram(param);
                        insertedCount++;
                    }
                } catch (Exception rowEx) {
                    skippedCount++;
                    errorMessages.add((r + 1) + "행: DB 처리 중 오류가 발생했습니다.");
                }
            }

            String summary = "등록 " + insertedCount + "건, 수정 " + updatedCount + "건"
                    + (skippedCount > 0 ? ", 제외 " + skippedCount + "건" : "");

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("insertedCount", insertedCount);
            result.put("updatedCount", updatedCount);
            result.put("skippedCount", skippedCount);
            result.put("errors", errorMessages);
            result.put("message", summary);
            return result;
        } catch (Exception e) {
            return Map.of("success", false, "message", "엑셀 업로드 처리 중 오류가 발생했습니다.");
        }
    }

    private String normalizeProgTypeCode(String raw) {
        String v = strVal(raw).toUpperCase(Locale.ROOT);
        return switch (v) {
            case "ONLINE", "온라인" -> "ONLINE";
            case "OFFLINE", "오프라인" -> "OFFLINE";
            case "HYBRID", "혼합", "혼합(온/오프)", "혼합(온·오프)" -> "HYBRID";
            default -> v;
        };
    }

    private String normalizeDateStr(String raw) {
        String v = strVal(raw);
        if (v.length() >= 10 && v.charAt(4) == '.' && v.charAt(7) == '.') {
            return v.substring(0, 10).replace('.', '-');
        }
        return v;
    }

    private String getCellString(Cell cell) {
        if (cell == null) {
            return "";
        }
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
}
