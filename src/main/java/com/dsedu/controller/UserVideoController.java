package com.dsedu.controller;

import com.dsedu.mapper.VideoMapper;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpRange;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.MediaTypeFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.io.File;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.lang.reflect.Method;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Controller
@RequiredArgsConstructor
public class UserVideoController {

    private static final long STREAM_CHUNK_SIZE = 1024L * 1024L; // 1MB

    private final VideoMapper videoMapper;

    @Value("${dsedu.upload.video-dir}")
    private String videoDir;

    @GetMapping("/user/videos")
    public String userVideoListPage(
            @RequestParam(value = "vidType", required = false) String vidType,
            @RequestParam(value = "keyword", required = false) String keyword,
            Model model) {
        model.addAttribute("vidType", vidType == null ? "" : vidType.trim());
        model.addAttribute("keyword", keyword == null ? "" : keyword.trim());
        return "user/userVideoList";
    }

    @GetMapping("/user/videos/{vidSeq}")
    public String userVideoWatchPage(
            @PathVariable("vidSeq") Long vidSeq,
            HttpSession session,
            Model model) {
        Map<String, Object> detail = videoMapper.selectVideoDetail(vidSeq);
        if (detail == null || !"Y".equalsIgnoreCase(String.valueOf(detail.get("useYn")))) {
            model.addAttribute("videoDetail", Collections.emptyMap());
            model.addAttribute("progressInfo", Collections.emptyMap());
            model.addAttribute("notFound", true);
        } else {
            model.addAttribute("videoDetail", detail);
            model.addAttribute("notFound", false);

            String userId = extractUserId(session.getAttribute("LOGIN_USER"));
            if (!userId.isEmpty()) {
                Map<String, Object> progress = videoMapper.selectVideoProgress(userId, vidSeq);
                model.addAttribute("progressInfo", progress != null ? progress : Collections.emptyMap());
            } else {
                model.addAttribute("progressInfo", Collections.emptyMap());
            }
        }
        return "user/userVideoWatch";
    }

    @GetMapping("/user/api/videos/stream")
    public ResponseEntity<?> streamVideo(
            @RequestParam("file") String fileName,
            @RequestHeader HttpHeaders headers) {
        Path resolvedFile = resolveSafeVideoPath(fileName);
        if (resolvedFile == null) {
            return ResponseEntity.badRequest().body("잘못된 동영상 파일명입니다.");
        }

        File videoFile = resolvedFile.toFile();
        if (!videoFile.exists() || !videoFile.isFile() || !videoFile.canRead()) {
            log.warn("사용자 스트림 대상 파일 없음: {}", resolvedFile.toAbsolutePath());
            return ResponseEntity.notFound().build();
        }

        long fileLength = videoFile.length();
        if (fileLength <= 0) {
            return ResponseEntity.notFound().build();
        }

        MediaType mediaType = MediaTypeFactory.getMediaType(resolvedFile.getFileName().toString())
                .orElse(MediaType.valueOf("video/mp4"));

        List<HttpRange> ranges = headers.getRange();
        long start = 0;
        long end = Math.min(STREAM_CHUNK_SIZE - 1, fileLength - 1);

        if (!ranges.isEmpty()) {
            HttpRange range = ranges.get(0);
            start = range.getRangeStart(fileLength);
            long rangeEnd = range.getRangeEnd(fileLength);

            if (start < 0 || start >= fileLength || rangeEnd < start) {
                return ResponseEntity.status(HttpStatus.REQUESTED_RANGE_NOT_SATISFIABLE)
                        .header(HttpHeaders.CONTENT_RANGE, "bytes */" + fileLength)
                        .build();
            }
            end = Math.min(rangeEnd, start + STREAM_CHUNK_SIZE - 1);
        }

        int readLength = (int) (end - start + 1);
        byte[] buffer = new byte[readLength];

        try (RandomAccessFile raf = new RandomAccessFile(videoFile, "r")) {
            raf.seek(start);
            int totalRead = 0;
            while (totalRead < readLength) {
                int n = raf.read(buffer, totalRead, readLength - totalRead);
                if (n == -1) {
                    break;
                }
                totalRead += n;
            }
            if (totalRead < readLength) {
                buffer = Arrays.copyOf(buffer, totalRead);
                end = start + totalRead - 1;
            }
        } catch (IOException e) {
            log.error("동영상 구간 읽기 실패: {}", resolvedFile, e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }

        return ResponseEntity.status(HttpStatus.PARTIAL_CONTENT)
                .contentType(mediaType)
                .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                .header(HttpHeaders.CONTENT_RANGE, "bytes " + start + "-" + end + "/" + fileLength)
                .contentLength(buffer.length)
                .body(new ByteArrayResource(buffer));
    }

    @PostMapping("/user/api/videos/list")
    @ResponseBody
    public Map<String, Object> selectUserVideoList(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> param = (reqBody != null) ? new HashMap<>(reqBody) : new HashMap<>();

        int page = parseIntOrDefault(param.get("page"), 1);
        int rows = parseIntOrDefault(param.get("rows"), 9);
        if (page < 1) {
            page = 1;
        }
        if (rows < 1) {
            rows = 9;
        }

        param.put("offset", (page - 1) * rows);
        param.put("limit", rows);

        Map<String, Object> result = new HashMap<>();
        try {
            int records = videoMapper.selectActiveVideoCount(param);
            List list = videoMapper.selectActiveVideoPaged(param);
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

    @GetMapping("/user/api/videos/{vidSeq}/progress")
    @ResponseBody
    public Map<String, Object> getVideoProgress(
            @PathVariable("vidSeq") Long vidSeq,
            HttpSession session) {
        String userId = extractUserId(session.getAttribute("LOGIN_USER"));
        if (userId.isEmpty()) {
            return Map.of("success", false, "message", "로그인이 필요합니다.");
        }
        Map<String, Object> progress = videoMapper.selectVideoProgress(userId, vidSeq);
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("progress", progress != null ? progress : Map.of(
                "lastPosSec", 0,
                "durationSec", 0,
                "progressRate", 0,
                "completedYn", "N"
        ));
        return result;
    }

    @PostMapping("/user/api/videos/{vidSeq}/progress")
    @ResponseBody
    public Map<String, Object> saveVideoProgress(
            @PathVariable("vidSeq") Long vidSeq,
            @RequestBody(required = false) Map<String, Object> payload,
            HttpSession session) {
        String userId = extractUserId(session.getAttribute("LOGIN_USER"));
        if (userId.isEmpty()) {
            return Map.of("success", false, "message", "로그인이 필요합니다.");
        }

        Map<String, Object> detail = videoMapper.selectVideoDetail(vidSeq);
        if (detail == null) {
            return Map.of("success", false, "message", "동영상 정보를 찾을 수 없습니다.");
        }

        Map<String, Object> body = (payload != null) ? payload : Collections.emptyMap();
        int lastPosSec = Math.max(0, parseIntOrDefault(body.get("lastPosSec"), 0));
        int durationSec = Math.max(0, parseIntOrDefault(body.get("durationSec"), 0));
        if (durationSec <= 0) {
            durationSec = Math.max(0, parseIntOrDefault(detail.get("durationSec"), 0));
        }

        int progressRate = 0;
        if (durationSec > 0) {
            progressRate = (int) Math.min(100, Math.round((lastPosSec * 100.0) / durationSec));
        }
        boolean clientCompleted = "Y".equalsIgnoreCase(String.valueOf(body.get("completedYn")));
        String completedYn = (clientCompleted || progressRate >= 90) ? "Y" : "N";
        if ("Y".equals(completedYn) && progressRate < 100 && clientCompleted) {
            progressRate = 100;
        }

        Map<String, Object> param = new HashMap<>();
        param.put("userId", userId);
        param.put("vidSeq", vidSeq);
        param.put("lastPosSec", lastPosSec);
        param.put("durationSec", durationSec);
        param.put("progressRate", progressRate);
        param.put("completedYn", completedYn);

        try {
            videoMapper.upsertVideoProgress(param);
            Map<String, Object> updated = videoMapper.selectVideoProgress(userId, vidSeq);
            Map<String, Object> res = new HashMap<>();
            res.put("success", true);
            res.put("progress", updated != null ? updated : param);
            res.put("message", "시청 진도가 저장되었습니다.");
            return res;
        } catch (Exception e) {
            return Map.of("success", false, "message", "시청 진도 저장 중 오류가 발생했습니다.");
        }
    }

    private Path resolveSafeVideoPath(String fileName) {
        if (fileName == null || fileName.isBlank()) {
            return null;
        }
        String cleanName = Paths.get(fileName).getFileName().toString();
        if (!cleanName.equals(fileName) || cleanName.contains("..")) {
            return null;
        }

        Path baseDir = Paths.get(videoDir).toAbsolutePath().normalize();
        Path targetPath = baseDir.resolve(cleanName).normalize();
        if (!targetPath.startsWith(baseDir)) {
            return null;
        }
        return targetPath;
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
}