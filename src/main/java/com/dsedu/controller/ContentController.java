package com.dsedu.controller;

import com.dsedu.mapper.ContentMapper;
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
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.multipart.MultipartFile;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class ContentController {

    private final ContentMapper contentMapper;

    @GetMapping("/contentMng")
    public String contentMngPage() {
        return "admin/contentMng";
    }

    @Value("${dsedu.upload.content-dir:C:/dsedu/uploads/content}")
    private String contentUploadDir;

    @GetMapping("/contentForm")
    public String contentFormPage(
            @RequestParam(value = "cntSeq", required = false) Long cntSeq,
            Model model) {
        model.addAttribute("cntSeq", cntSeq);
        if (cntSeq != null) {
            Map<String, Object> detail = contentMapper.selectContentDetail(cntSeq);
            model.addAttribute("contentDetail", detail != null ? detail : Collections.emptyMap());
        } else {
            model.addAttribute("contentDetail", Collections.emptyMap());
        }
        return "admin/contentForm";
    }

    @GetMapping("/api/contents/{cntSeq}")
    @ResponseBody
    public Map<String, Object> selectContentDetail(@PathVariable("cntSeq") Long cntSeq) {
        Map<String, Object> detail = contentMapper.selectContentDetail(cntSeq);
        if (detail == null) {
            return Map.of("success", false, "message", "해당 콘텐츠 데이터가 없습니다.");
        }
        return Map.of("success", true, "data", detail);
    }

    @PostMapping("/api/contents/list")
    @ResponseBody
    public Map<String, Object> selectContentList(@RequestBody(required = false) Map<String, Object> reqBody) {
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
            int records = contentMapper.selectContentCount(param);
            List list = contentMapper.selectContentPaged(param);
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
            result.put("message", "콘텐츠 목록 조회 중 오류가 발생했습니다.");
        }
        return result;
    }

    @PostMapping("/api/contents/save")
    @ResponseBody
    public Map<String, Object> saveContent(@RequestBody Map<String, Object> payload, HttpSession session) {
        if (payload == null) {
            return Map.of("success", false, "message", "저장할 데이터가 없습니다.");
        }

        Map<String, Object> param = new HashMap<>(payload);
        String cntCd = strVal(param.get("cntCd"));
        String cntTitle = strVal(param.get("cntTitle"));

        if (cntCd.isEmpty() || cntTitle.isEmpty()) {
            return Map.of("success", false, "message", "콘텐츠 코드와 제목은 필수 입력 항목입니다.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        int sortOrd = parseIntOrDefault(param.get("sortOrd"), 1);

        param.put("cntCd", cntCd);
        param.put("cntTitle", cntTitle);
        param.put("sortOrd", sortOrd);
        param.put("regId", actorId);
        param.put("updId", actorId);
        param.putIfAbsent("cntType", "NOTICE");
        param.putIfAbsent("useYn", "Y");

        Object seq = param.get("cntSeq");
        boolean isUpdate = seq != null && !String.valueOf(seq).trim().isEmpty();

        try {
            if (isUpdate) {
                contentMapper.updateContent(param);
            } else {
                contentMapper.insertContent(param);
            }
            return Map.of("success", true, "message", "콘텐츠가 저장되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "콘텐츠 저장 중 오류가 발생했습니다.");
        }
    }

    @PostMapping("/api/contents/delete")
    @ResponseBody
    public Map<String, Object> deleteContents(@RequestBody Map<String, Object> payload) {
        if (payload == null || !(payload.get("cntSeqList") instanceof List<?> rawList) || rawList.isEmpty()) {
            return Map.of("success", false, "message", "삭제할 콘텐츠를 선택하세요.");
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
            return Map.of("success", false, "message", "유효한 콘텐츠 번호가 없습니다.");
        }

        try {
            int deleted = contentMapper.deleteContents(seqList);
            return Map.of("success", deleted > 0, "message", deleted + "건의 콘텐츠가 삭제되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "콘텐츠 삭제 중 오류가 발생했습니다.");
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

    @GetMapping("/api/contents/{cntSeq}/files")
    @ResponseBody
    public Map<String, Object> listContentFiles(@PathVariable("cntSeq") Long cntSeq) {
        List files = contentMapper.selectContentFiles(cntSeq);
        return Map.of("success", true, "files", files != null ? files : Collections.emptyList());
    }
    @PostMapping("/api/contents/{cntSeq}/files")
    @ResponseBody
    public Map<String, Object> uploadContentFiles(
            @PathVariable("cntSeq") Long cntSeq,
            @RequestParam("files") MultipartFile[] files,
            HttpSession session) {

        Map<String, Object> content = contentMapper.selectContentDetail(cntSeq);
        if (content == null) {
            return Map.of("success", false, "message", "대상 콘텐츠가 존재하지 않습니다. 먼저 콘텐츠를 저장하세요.");
        }
        if (files == null || files.length == 0) {
            return Map.of("success", false, "message", "업로드할 파일을 선택하세요.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        int savedCount = 0;

        try {
            Path baseDir = Paths.get(contentUploadDir, String.valueOf(cntSeq)).toAbsolutePath().normalize();
            Files.createDirectories(baseDir);

            for (MultipartFile mf : files) {
                if (mf == null || mf.isEmpty()) {
                    continue;
                }
                String orgFileNm = Paths.get(strVal(mf.getOriginalFilename())).getFileName().toString();
                if (orgFileNm.isEmpty()) {
                    orgFileNm = "attachment";
                }

                String ext = "";
                int dotIdx = orgFileNm.lastIndexOf('.');
                if (dotIdx > -1) {
                    ext = orgFileNm.substring(dotIdx);
                }

                String storedFileNm = UUID.randomUUID().toString().replace("-", "") + ext;
                Path targetPath = baseDir.resolve(storedFileNm).normalize();
                if (!targetPath.startsWith(baseDir)) {
                    return Map.of("success", false, "message", "잘못된 파일 경로입니다.");
                }

                mf.transferTo(targetPath.toFile());

                Map<String, Object> fileParam = new HashMap<>();
                fileParam.put("cntSeq", cntSeq);
                fileParam.put("orgFileNm", orgFileNm);
                fileParam.put("storedFileNm", storedFileNm);
                fileParam.put("filePath", targetPath.toString());
                fileParam.put("fileSize", mf.getSize());
                fileParam.put("contentType", strVal(mf.getContentType()));
                fileParam.put("regId", actorId);

                contentMapper.insertContentFile(fileParam);
                savedCount++;
            }

            List updatedFiles = contentMapper.selectContentFiles(cntSeq);
            return Map.of(
                    "success", savedCount > 0,
                    "savedCount", savedCount,
                    "files", updatedFiles != null ? updatedFiles : Collections.emptyList(),
                    "message", savedCount + "개의 첨부파일이 등록되었습니다."
            );
        } catch (Exception e) {
            return Map.of("success", false, "message", "첨부파일 업로드 중 오류가 발생했습니다.");
        }
    }

    @GetMapping("/api/contents/files/{fileSeq}/download")
    public void downloadContentFile(
            @PathVariable("fileSeq") Long fileSeq,
            HttpServletResponse response) throws IOException {

        Map<String, Object> fileInfo = contentMapper.selectContentFileBySeq(fileSeq);
        if (fileInfo == null || "Y".equalsIgnoreCase(strVal(fileInfo.get("delYn")))) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "첨부파일을 찾을 수 없습니다.");
            return;
        }

        String orgFileNm = strVal(fileInfo.get("orgFileNm"));
        String fullPathStr = strVal(fileInfo.get("filePath"));
        Path filePath = Paths.get(fullPathStr).toAbsolutePath().normalize();

        Path baseDir = Paths.get(contentUploadDir).toAbsolutePath().normalize();
        if (!filePath.startsWith(baseDir) || !Files.exists(filePath)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "서버에 파일이 존재하지 않습니다.");
            return;
        }

        String contentType = strVal(fileInfo.get("contentType"));
        if (contentType.isEmpty()) {
            contentType = "application/octet-stream";
        }

        String encodedName = URLEncoder.encode(orgFileNm.isEmpty() ? "download" : orgFileNm, StandardCharsets.UTF_8)
                .replace("+", "%20");

        response.setContentType(contentType);
        response.setContentLengthLong(Files.size(filePath));
        response.setHeader(
                "Content-Disposition",
                "attachment; filename=\"file\"; filename*=UTF-8''" + encodedName
        );

        try (InputStream in = new FileInputStream(filePath.toFile());
             OutputStream out = response.getOutputStream()) {
            byte[] buf = new byte[8192];
            int len;
            while ((len = in.read(buf)) != -1) {
                out.write(buf, 0, len);
            }
            out.flush();
        }
    }
    @PostMapping("/api/contents/files/{fileSeq}/delete")
    @ResponseBody
    public Map<String, Object> deleteContentFile(@PathVariable("fileSeq") Long fileSeq) {
        Map<String, Object> fileInfo = contentMapper.selectContentFileBySeq(fileSeq);
        if (fileInfo == null) {
            return Map.of("success", false, "message", "삭제할 첨부파일이 없습니다.");
        }

        try {
            contentMapper.softDeleteContentFile(fileSeq);

            String fullPathStr = strVal(fileInfo.get("filePath"));
            if (!fullPathStr.isEmpty()) {
                Path filePath = Paths.get(fullPathStr).toAbsolutePath().normalize();
                Path baseDir = Paths.get(contentUploadDir).toAbsolutePath().normalize();
                if (filePath.startsWith(baseDir)) {
                    Files.deleteIfExists(filePath);
                }
            }
            return Map.of("success", true, "message", "첨부파일이 삭제되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "첨부파일 삭제 중 오류가 발생했습니다.");
        }
    }

}