package com.dsedu.controller;

import com.dsedu.mapper.VideoMapper;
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

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.OutputStream;
import java.io.RandomAccessFile;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class VideoController {

    private final VideoMapper videoMapper;

    @Value("${dsedu.upload.video-dir:C:/dsedu/uploads/video}")
    private String videoUploadDir;

    @GetMapping("/videoMng")
    public String videoMngPage() {
        return "admin/videoMng";
    }

    @GetMapping("/videoForm")
    public String videoFormPage(
            @RequestParam(value = "vidSeq", required = false) Long vidSeq,
            Model model) {
        model.addAttribute("vidSeq", vidSeq);
        if (vidSeq != null) {
            Map<String, Object> detail = videoMapper.selectVideoDetail(vidSeq);
            model.addAttribute("videoDetail", detail != null ? detail : Collections.emptyMap());
        } else {
            model.addAttribute("videoDetail", Collections.emptyMap());
        }
        return "admin/videoForm";
    }

    @GetMapping("/api/videos/{vidSeq}")
    @ResponseBody
    public Map<String, Object> selectVideoDetail(@PathVariable("vidSeq") Long vidSeq) {
        Map<String, Object> detail = videoMapper.selectVideoDetail(vidSeq);
        if (detail == null) {
            return Map.of("success", false, "message", "해당 동영상 데이터가 없습니다.");
        }
        return Map.of("success", true, "data", detail);
    }

    @PostMapping("/api/videos/list")
    @ResponseBody
    public Map<String, Object> selectVideoList(@RequestBody(required = false) Map<String, Object> reqBody) {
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
            int records = videoMapper.selectVideoCount(param);
            List list = videoMapper.selectVideoPaged(param);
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
            result.put("message", "동영상 목록 조회 중 오류가 발생했습니다.");
        }
        return result;
    }

    @PostMapping("/api/videos/save")
    @ResponseBody
    public Map<String, Object> saveVideo(@RequestBody Map<String, Object> payload, HttpSession session) {
        if (payload == null) {
            return Map.of("success", false, "message", "저장할 데이터가 없습니다.");
        }

        Map<String, Object> param = new HashMap<>(payload);
        String vidCd = strVal(param.get("vidCd"));
        String vidTitle = strVal(param.get("vidTitle"));
        String videoUrl = strVal(param.get("videoUrl"));

        if (vidCd.isEmpty() || vidTitle.isEmpty()) {
            return Map.of("success", false, "message", "동영상 코드와 제목은 필수 입력 항목입니다.");
        }
        if (videoUrl.isEmpty()) {
            return Map.of("success", false, "message", "동영상 URL 또는 경로는 필수 입력 항목입니다.");
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));
        int durationSec = Math.max(0, parseIntOrDefault(param.get("durationSec"), 0));
        int sortOrd = Math.max(1, parseIntOrDefault(param.get("sortOrd"), 1));

        param.put("vidCd", vidCd);
        param.put("vidTitle", vidTitle);
        param.put("videoUrl", videoUrl);
        param.put("thumbUrl", strVal(param.get("thumbUrl")));
        param.put("durationSec", durationSec);
        param.put("sortOrd", sortOrd);
        param.put("regId", actorId);
        param.put("updId", actorId);
        param.putIfAbsent("vidType", "LECTURE");
        param.putIfAbsent("useYn", "Y");

        Object seq = param.get("vidSeq");
        boolean isUpdate = seq != null && !String.valueOf(seq).trim().isEmpty();

        try {
            if (isUpdate) {
                videoMapper.updateVideo(param);
            } else {
                videoMapper.insertVideo(param);
            }
            return Map.of("success", true, "message", "동영상이 저장되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "동영상 저장 중 오류가 발생했습니다.");
        }
    }

    @PostMapping("/api/videos/delete")
    @ResponseBody
    public Map<String, Object> deleteVideos(@RequestBody Map<String, Object> payload) {
        if (payload == null || !(payload.get("vidSeqList") instanceof List<?> rawList) || rawList.isEmpty()) {
            return Map.of("success", false, "message", "삭제할 동영상을 선택하세요.");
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
            return Map.of("success", false, "message", "유효한 동영상 번호가 없습니다.");
        }

        try {
            int deleted = videoMapper.deleteVideos(seqList);
            return Map.of("success", deleted > 0, "message", deleted + "건의 동영상이 삭제되었습니다.");
        } catch (Exception e) {
            return Map.of("success", false, "message", "동영상 삭제 중 오류가 발생했습니다.");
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


    @PostMapping("/api/videos/upload")
    @ResponseBody
    public Map<String, Object> uploadMp4File(@RequestParam("file") MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return Map.of("success", false, "message", "업로드할 MP4 파일을 선택하세요.");
        }

        String orgFileNm = Paths.get(strVal(file.getOriginalFilename())).getFileName().toString().toLowerCase();
        String contentType = strVal(file.getContentType()).toLowerCase();
        boolean isMp4 = orgFileNm.endsWith(".mp4") || "video/mp4".equals(contentType);
        if (!isMp4) {
            return Map.of("success", false, "message", "MP4(.mp4) 형식의 동영상 파일만 업로드할 수 있습니다.");
        }

        try {
            Path baseDir = Paths.get(videoUploadDir).toAbsolutePath().normalize();
            Files.createDirectories(baseDir);

            String storedFileNm = UUID.randomUUID().toString().replace("-", "") + ".mp4";
            Path targetPath = baseDir.resolve(storedFileNm).normalize();
            if (!targetPath.startsWith(baseDir)) {
                return Map.of("success", false, "message", "잘못된 저장 경로입니다.");
            }

            file.transferTo(targetPath.toFile());

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("storedFileNm", storedFileNm);
            result.put("fileSize", file.getSize());
            result.put("message", "MP4 파일이 업로드되었습니다.");
            return result;
        } catch (Exception e) {
            return Map.of("success", false, "message", "MP4 파일 업로드 중 오류가 발생했습니다.");
        }
    }

    @GetMapping("/api/videos/{vidSeq}/stream")
    public void streamVideo(
            @PathVariable("vidSeq") Long vidSeq,
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        Map<String, Object> detail = videoMapper.selectVideoDetail(vidSeq);
        if (detail == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "동영상 정보를 찾을 수 없습니다.");
            return;
        }

        String videoUrl = strVal(detail.get("videoUrl"));
        if (videoUrl.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "재생할 동영상 경로가 없습니다.");
            return;
        }

        // 외부 URL이 등록된 경우 해당 URL로 리다이렉트
        if (videoUrl.startsWith("http://") || videoUrl.startsWith("https://")) {
            response.sendRedirect(videoUrl);
            return;
        }

        Path videoPath = resolveLocalVideoPath(videoUrl);
        if (videoPath == null || !Files.exists(videoPath) || !Files.isRegularFile(videoPath)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "서버에 동영상 파일이 존재하지 않습니다.");
            return;
        }

        long fileLength = Files.size(videoPath);
        if (fileLength <= 0) {
            response.sendError(HttpServletResponse.SC_NO_CONTENT);
            return;
        }

        long start = 0;
        long end = fileLength - 1;
        boolean hasRange = false;

        String rangeHeader = request.getHeader("Range");
        if (rangeHeader != null && rangeHeader.startsWith("bytes=")) {
            hasRange = true;
            String rangeSpec = rangeHeader.substring("bytes=".length()).trim();
            String[] parts = rangeSpec.split("-", 2);

            try {
                if (!parts[0].isEmpty()) {
                    start = Long.parseLong(parts[0].trim());
                }
                if (parts.length > 1 && !parts[1].isEmpty()) {
                    end = Long.parseLong(parts[1].trim());
                }
                if (parts[0].isEmpty() && parts.length > 1 && !parts[1].isEmpty()) {
                    // suffix-byte-range: bytes=-500
                    long suffixLen = Long.parseLong(parts[1].trim());
                    start = Math.max(0, fileLength - suffixLen);
                    end = fileLength - 1;
                }
            } catch (NumberFormatException e) {
                response.setHeader("Content-Range", "bytes */" + fileLength);
                response.sendError(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
                return;
            }

            if (start < 0 || start > end || end >= fileLength) {
                response.setHeader("Content-Range", "bytes */" + fileLength);
                response.sendError(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
                return;
            }
        }

        long contentLength = end - start + 1;
        response.setHeader("Accept-Ranges", "bytes");
        response.setContentType("video/mp4");

        if (hasRange) {
            response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
            response.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + fileLength);
        } else {
            response.setStatus(HttpServletResponse.SC_OK);
        }
        response.setContentLengthLong(contentLength);

        try (RandomAccessFile raf = new RandomAccessFile(videoPath.toFile(), "r");
             OutputStream out = response.getOutputStream()) {
            raf.seek(start);
            byte[] buffer = new byte[65536];
            long remaining = contentLength;

            while (remaining > 0) {
                int toRead = (int) Math.min(buffer.length, remaining);
                int bytesRead = raf.read(buffer, 0, toRead);
                if (bytesRead == -1) {
                    break;
                }
                out.write(buffer, 0, bytesRead);
                remaining -= bytesRead;
            }
            out.flush();
        } catch (IOException e) {
            // 클라이언트 재생 중단(브라우저 seek/정지) 시 발생하는 소켓 종료는 무시
        }
    }

    private Path resolveLocalVideoPath(String rawPath) {
        Path baseDir = Paths.get(videoUploadDir).toAbsolutePath().normalize();
        String cleaned = rawPath.replace('\\', '/');
        int lastSlash = cleaned.lastIndexOf('/');
        String fileName = (lastSlash >= 0) ? cleaned.substring(lastSlash + 1) : cleaned;
        if (fileName.isEmpty()) {
            return null;
        }
        Path candidate = baseDir.resolve(fileName).normalize();
        return candidate.startsWith(baseDir) ? candidate : null;
    }

}
