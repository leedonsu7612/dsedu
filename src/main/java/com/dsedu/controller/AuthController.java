package com.dsedu.controller;

import com.dsedu.domain.UserVO;
import com.dsedu.mapper.UserMapper;
import com.dsedu.security.Aes256Util;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.client.RestTemplate;

import java.security.SecureRandom;
import java.util.Map;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

@Slf4j
@Controller
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private static final long AUTH_CODE_TTL_MS = 3 * 60 * 1000L;
    private static final int MAX_AUTH_FAIL_CNT = 5;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();


    private final UserMapper userMapper;
    private final Aes256Util aes256Util;

    @Value("${oauth.kakao.client-id}")
    private String kakaoClientId;

    @Value("${oauth.kakao.redirect-uri}")
    private String kakaoRedirectUri;

    @GetMapping("/login")
    public String loginPage() {
        return "auth/login";
    }

    @PostMapping("/loginProc")
    @ResponseBody
    public Map<String, Object> loginProc(@RequestParam String userId,
                                         @RequestParam String userPw,
                                         HttpSession session) {
        UserVO user = userMapper.selectUserById(userId);
        if (user == null || !"Y".equals(user.getUseYn())) {
            return Map.of("success", false, "message", "존재하지 않거나 비활성화된 계정입니다.");
        }

        String decryptedPw = aes256Util.decrypt(user.getUserPw());
        if (!userPw.equals(decryptedPw)) {
            return Map.of("success", false, "message", "비밀번호가 일치하지 않습니다.");
        }

        user.setEmail(aes256Util.decrypt(user.getEmailEnc()));
        session.setAttribute("LOGIN_USER", user);

        String targetUrl = "ADMIN".equals(user.getRoleCd()) ? "/admin/dashboard" : "/user/main";
        return Map.of("success", true, "redirectUrl", targetUrl);
    }

    /** 0단계: 14세 미만 / 14세 이상 연령 확인 화면 이동 */
    @GetMapping("/ageCheck")
    public String ageCheckPage() {
        return "auth/ageCheck";
    }

    /** 연령 확인 처리 -> 휴대폰 본인인증(/auth/phoneAuth) 이동 */
    @PostMapping("/ageCheckProc")
    @ResponseBody
    public Map<String, Object> ageCheckProc(@RequestParam String ageGroup,
                                            @RequestParam(required = false) String guardianName,
                                            @RequestParam(required = false) String guardianPhone,
                                            @RequestParam(defaultValue = "false") boolean guardianAgree,
                                            HttpSession session) {
        if ("UNDER_14".equals(ageGroup)) {
            if (!guardianAgree) {
                return Map.of("success", false, "message", "14세 미만 회원은 법정대리인 동의가 필수입니다.");
            }
            if (guardianName == null || guardianName.trim().isEmpty()
                    || guardianPhone == null || guardianPhone.trim().isEmpty()) {
                return Map.of("success", false, "message", "법정대리인 성명과 연락처를 입력해 주세요.");
            }
            session.setAttribute("AGE_GROUP", "UNDER_14");
            session.setAttribute("GUARDIAN_NAME", guardianName.trim());
            session.setAttribute("GUARDIAN_PHONE", guardianPhone.trim());
            session.setAttribute("AGE_VERIFIED", true);
            session.setAttribute("PHONE_VERIFIED", false);
            session.setAttribute("TERMS_AGREED", false);
            return Map.of("success", true, "redirectUrl", "/auth/phoneAuth");
        }

        if ("OVER_14".equals(ageGroup)) {
            session.setAttribute("AGE_GROUP", "OVER_14");
            session.removeAttribute("GUARDIAN_NAME");
            session.removeAttribute("GUARDIAN_PHONE");
            session.setAttribute("AGE_VERIFIED", true);
            session.setAttribute("PHONE_VERIFIED", false);
            session.setAttribute("TERMS_AGREED", false);
            return Map.of("success", true, "redirectUrl", "/auth/phoneAuth");
        }

        return Map.of("success", false, "message", "14세 미만 또는 14세 이상을 선택해 주세요.");
    }

    /** 1단계: 휴대폰 본인인증 화면 이동 */
    @GetMapping("/phoneAuth")
    public String phoneAuthPage(HttpSession session) {
        Boolean ageVerified = (Boolean) session.getAttribute("AGE_VERIFIED");
        if (ageVerified == null || !ageVerified) {
            return "redirect:/auth/ageCheck";
        }
        return "auth/phoneAuth";
    }

    /** 휴대폰 인증번호 발송 */
    @PostMapping("/phoneAuth/send")
    @ResponseBody
    public Map<String, Object> sendAuthCode(@RequestParam String carrier,
                                            @RequestParam String userNm,
                                            @RequestParam String phone,
                                            HttpSession session) {
        String cleanPhone = phone == null ? "" : phone.replaceAll("[^0-9]", "");
        if (carrier == null || carrier.isBlank()) {
            return Map.of("success", false, "message", "통신사를 선택해 주세요.");
        }
        if (userNm == null || userNm.trim().isEmpty()) {
            return Map.of("success", false, "message", "성명을 입력해 주세요.");
        }
        if (!cleanPhone.matches("^01[016789]\\d{7,8}$")) {
            return Map.of("success", false, "message", "올바른 휴대폰 번호를 입력해 주세요.");
        }

        String code = String.format("%06d", SECURE_RANDOM.nextInt(1_000_000));
        long expireAt = System.currentTimeMillis() + AUTH_CODE_TTL_MS;

        session.setAttribute("PHONE_AUTH_CODE", code);
        session.setAttribute("PHONE_AUTH_EXPIRE", expireAt);
        session.setAttribute("PHONE_AUTH_FAIL_CNT", 0);
        session.setAttribute("PHONE_AUTH_TARGET", phone.trim());
        session.setAttribute("PHONE_AUTH_CARRIER", carrier);
        session.setAttribute("PHONE_AUTH_NAME", userNm.trim());
        session.setAttribute("PHONE_VERIFIED", false);

        log.info("[DSEDU 휴대폰 본인인증] 대상: {} ({}) / 인증번호: {}", phone.trim(), carrier, code);

        return Map.of(
                "success", true,
                "message", "인증번호가 발송되었습니다. (유효시간 3분)",
                "devCode", code
        );
    }

    /** 휴대폰 인증번호 확인 */
    @PostMapping("/phoneAuth/verify")
    @ResponseBody
    public Map<String, Object> verifyAuthCode(@RequestParam String authCode,
                                              HttpSession session) {
        String savedCode = (String) session.getAttribute("PHONE_AUTH_CODE");
        Long expireAt = (Long) session.getAttribute("PHONE_AUTH_EXPIRE");
        Integer failCnt = (Integer) session.getAttribute("PHONE_AUTH_FAIL_CNT");
        if (failCnt == null) {
            failCnt = 0;
        }

        if (savedCode == null || expireAt == null) {
            return Map.of("success", false, "message", "먼저 인증번호를 발송해 주세요.");
        }
        if (System.currentTimeMillis() > expireAt) {
            session.removeAttribute("PHONE_AUTH_CODE");
            return Map.of("success", false, "message", "인증번호 유효시간(3분)이 만료되었습니다. 재발송해 주세요.");
        }
        if (failCnt >= MAX_AUTH_FAIL_CNT) {
            return Map.of("success", false, "message", "인증 시도 횟수를 초과했습니다. 인증번호를 재발송해 주세요.");
        }
        if (!savedCode.equals(authCode == null ? "" : authCode.trim())) {
            session.setAttribute("PHONE_AUTH_FAIL_CNT", failCnt + 1);
            return Map.of("success", false, "message", "인증번호가 일치하지 않습니다. (" + (failCnt + 1) + "/" + MAX_AUTH_FAIL_CNT + "회)");
        }

        session.setAttribute("PHONE_VERIFIED", true);
        session.removeAttribute("PHONE_AUTH_CODE");
        return Map.of("success", true, "redirectUrl", "/auth/terms");
    }

    /** 2단계: 약관 및 개인정보 수집·이용 동의 화면 이동 */
    @GetMapping("/terms")
    public String termsPage(HttpSession session) {
        Boolean ageVerified = (Boolean) session.getAttribute("AGE_VERIFIED");
        if (ageVerified == null || !ageVerified) {
            return "redirect:/auth/ageCheck";
        }
        Boolean phoneVerified = (Boolean) session.getAttribute("PHONE_VERIFIED");
        if (phoneVerified == null || !phoneVerified) {
            return "redirect:/auth/phoneAuth";
        }
        return "auth/terms";
    }

    /** 약관 동의 확인 처리 */
    @PostMapping("/termsProc")
    @ResponseBody
    public Map<String, Object> termsProc(@RequestParam boolean agreeService,
                                         @RequestParam boolean agreePrivacy,
                                         @RequestParam(defaultValue = "false") boolean agreeMarketing,
                                         HttpSession session) {
        if (!agreeService || !agreePrivacy) {
            return Map.of("success", false, "message", "필수 약관(이용약관 및 개인정보 수집·이용)에 모두 동의해야 합니다.");
        }
        session.setAttribute("TERMS_AGREED", true);
        session.setAttribute("MARKETING_AGREED", agreeMarketing ? "Y" : "N");
        return Map.of("success", true, "redirectUrl", "/auth/register");
    }

    /** 3단계: 회원가입 입력 폼 이동 */
    @GetMapping("/register")
    public String registerPage(HttpSession session, Model model) {
        Boolean ageVerified = (Boolean) session.getAttribute("AGE_VERIFIED");
        if (ageVerified == null || !ageVerified) {
            return "redirect:/auth/ageCheck";
        }
        Boolean phoneVerified = (Boolean) session.getAttribute("PHONE_VERIFIED");
        if (phoneVerified == null || !phoneVerified) {
            return "redirect:/auth/phoneAuth";
        }
        Boolean termsAgreed = (Boolean) session.getAttribute("TERMS_AGREED");
        if (termsAgreed == null || !termsAgreed) {
            return "redirect:/auth/terms";
        }

        model.addAttribute("verifiedName", session.getAttribute("PHONE_AUTH_NAME"));
        model.addAttribute("verifiedPhone", session.getAttribute("PHONE_AUTH_TARGET"));
        return "auth/register";
    }

    /** 아이디 중복 확인 */
    @GetMapping("/checkId")
    @ResponseBody
    public Map<String, Object> checkUserId(@RequestParam String userId) {
        if (userId == null || userId.trim().isEmpty()) {
            return Map.of("available", false, "message", "아이디를 입력하세요.");
        }
        boolean exists = (userMapper.selectUserById(userId.trim()) != null);
        if (exists) {
            return Map.of("available", false, "message", "이미 사용 중인 아이디입니다.");
        }
        return Map.of("available", true, "message", "사용 가능한 아이디입니다.");
    }

    /** 회원가입 처리 (비밀번호, 이메일, 연락처, 상세주소 AES-256 암호화 저장) */
    @PostMapping("/registerProc")
    @ResponseBody
    public Map<String, Object> registerProc(@RequestBody UserVO userVO, HttpSession session) {
        if (userVO.getUserId() == null || userVO.getUserId().trim().isEmpty()) {
            return Map.of("success", false, "message", "아이디를 입력하세요.");
        }
        if (userVO.getUserPw() == null || userVO.getUserPw().length() < 4) {
            return Map.of("success", false, "message", "비밀번호는 4자 이상 입력하세요.");
        }
        if (userVO.getUserNm() == null || userVO.getUserNm().trim().isEmpty()) {
            return Map.of("success", false, "message", "성명을 입력하세요.");
        }
        if (userMapper.selectUserById(userVO.getUserId().trim()) != null) {
            return Map.of("success", false, "message", "이미 가입된 아이디입니다.");
        }

        userVO.setUserId(userVO.getUserId().trim());
        userVO.setUserNm(userVO.getUserNm().trim());
        userVO.setUserPw(aes256Util.encrypt(userVO.getUserPw()));
        userVO.setEmailEnc(aes256Util.encrypt(userVO.getEmail()));
        userVO.setPhoneEnc(aes256Util.encrypt(userVO.getPhone()));
        userVO.setAddrDtlEnc(aes256Util.encrypt(userVO.getAddrDtl()));
        userVO.setRoleCd("USER");
        userVO.setSnsType("LOCAL");
        userVO.setUseYn("Y");

        userMapper.insertUser(userVO);

        session.removeAttribute("AGE_VERIFIED");
        session.removeAttribute("PHONE_VERIFIED");
        session.removeAttribute("TERMS_AGREED");
        session.removeAttribute("PHONE_AUTH_TARGET");
        session.removeAttribute("PHONE_AUTH_CARRIER");
        session.removeAttribute("PHONE_AUTH_NAME");

        return Map.of("success", true, "message", "회원가입이 완료되었습니다. 로그인해 주세요.");
    }

    @GetMapping("/kakao")
    public String kakaoLogin() {
        String url = "https://kauth.kakao.com/oauth/authorize?response_type=code"
                + "&client_id=" + kakaoClientId
                + "&redirect_uri=" + kakaoRedirectUri;
        return "redirect:" + url;
    }

    @GetMapping("/kakao/callback")
    public String kakaoCallback(@RequestParam String code, HttpSession session) {
        try {
            RestTemplate rt = new RestTemplate();
            ObjectMapper objectMapper = new ObjectMapper();
            TypeReference<Map<String, Object>> mapTypeRef = new TypeReference() {};

            HttpHeaders tokenHeaders = new HttpHeaders();
            tokenHeaders.setContentType(MediaType.APPLICATION_FORM_URLENCODED);

            MultiValueMap<String, String> params = new LinkedMultiValueMap<>();
            params.add("grant_type", "authorization_code");
            params.add("client_id", kakaoClientId);
            params.add("redirect_uri", kakaoRedirectUri);
            params.add("code", code);

            ResponseEntity<String> tokenRes = rt.postForEntity(
                    "https://kauth.kakao.com/oauth/token",
                    new HttpEntity<>(params, tokenHeaders),
                    String.class
            );

            Map<String, Object> tokenBody = objectMapper.readValue(tokenRes.getBody(), mapTypeRef);
            Object accessTokenObj = tokenBody != null ? tokenBody.get("access_token") : null;
            if (accessTokenObj == null) {
                log.warn("카카오 토큰 발급 실패: {}", tokenBody);
                return "redirect:/auth/login";
            }
            String accessToken = String.valueOf(accessTokenObj);

            HttpHeaders infoHeaders = new HttpHeaders();
            infoHeaders.setBearerAuth(accessToken);

            ResponseEntity<String> userRes = rt.exchange(
                    "https://kapi.kakao.com/v2/user/me",
                    HttpMethod.GET,
                    new HttpEntity<>(infoHeaders),
                    String.class
            );

            Map<String, Object> body = objectMapper.readValue(userRes.getBody(), mapTypeRef);
            Object idObj = body != null ? body.get("id") : null;
            if (idObj == null) {
                log.warn("카카오 사용자 정보 조회 실패: {}", body);
                return "redirect:/auth/login";
            }

            String snsId = String.valueOf(idObj);
            String nickname = extractNickname(body);

            String userId = "KAKAO_" + snsId;
            UserVO user = userMapper.selectUserById(userId);
            if (user == null) {
                user = new UserVO();
                user.setUserId(userId);
                user.setUserNm(nickname);
                user.setRoleCd("USER");
                user.setSnsType("KAKAO");
                user.setSnsId(snsId);
                user.setUseYn("Y");
                userMapper.insertUser(user);
            }

            session.setAttribute("LOGIN_USER", user);
            return "redirect:" + ("ADMIN".equals(user.getRoleCd()) ? "/admin/dashboard" : "/user/main");
        } catch (Exception e) {
            log.error("카카오 로그인 처리 중 오류 발생", e);
            return "redirect:/auth/login";
        }
    }

    private String extractNickname(Map<String, Object> body) {
        Object propObj = body.get("properties");
        if (propObj instanceof Map<?, ?> propMap) {
            Object nickObj = propMap.get("nickname");
            if (nickObj != null && !String.valueOf(nickObj).isBlank()) {
                return String.valueOf(nickObj);
            }
        }

        Object accountObj = body.get("kakao_account");
        if (accountObj instanceof Map<?, ?> accountMap) {
            Object profileObj = accountMap.get("profile");
            if (profileObj instanceof Map<?, ?> profileMap) {
                Object nickObj = profileMap.get("nickname");
                if (nickObj != null && !String.valueOf(nickObj).isBlank()) {
                    return String.valueOf(nickObj);
                }
            }
        }
        return "카카오학습자";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/auth/login";
    }

    @org.springframework.beans.factory.annotation.Value("${pass.auth.callback-url:http://localhost:8080/auth/pass/callback}")
    private String passCallbackUrl;

    /** PASS 본인인증 요청 (거래번호 발급 및 인증 창/모의 PASS 진행 정보 반환) */
    @PostMapping("/pass/request")
    @ResponseBody
    public Map<String, Object> requestPassAuth(@RequestParam String carrier,
                                               @RequestParam String userNm,
                                               @RequestParam String phone,
                                               HttpSession session) {
        Boolean ageVerified = (Boolean) session.getAttribute("AGE_VERIFIED");
        if (ageVerified == null || !ageVerified) {
            return Map.of("success", false, "message", "연령 확인을 먼저 진행해 주세요.");
        }

        String cleanPhone = phone == null ? "" : phone.replaceAll("[^0-9]", "");
        if (carrier == null || carrier.isBlank()) {
            return Map.of("success", false, "message", "통신사를 선택해 주세요.");
        }
        if (userNm == null || userNm.trim().isEmpty()) {
            return Map.of("success", false, "message", "성명을 입력해 주세요.");
        }
        if (!cleanPhone.matches("^01[016789]\\d{7,8}$")) {
            return Map.of("success", false, "message", "올바른 휴대폰 번호를 입력해 주세요.");
        }

        // PASS 인증 거래번호 생성 및 세션 저장 (콜백 위변조 방지용)
        String txId = "PASS_" + java.util.UUID.randomUUID().toString().replace("-", "");
        long expireAt = System.currentTimeMillis() + AUTH_CODE_TTL_MS;

        session.setAttribute("PASS_TX_ID", txId);
        session.setAttribute("PASS_TX_EXPIRE", expireAt);
        session.setAttribute("PASS_CARRIER", carrier);
        session.setAttribute("PASS_REQ_NAME", userNm.trim());
        session.setAttribute("PASS_REQ_PHONE", phone.trim());
        session.setAttribute("PHONE_VERIFIED", false);

        log.info("[DSEDU PASS 인증요청] txId={}, carrier={}, name={}, phone={}", txId, carrier, userNm.trim(), phone.trim());

        // 실제 연동 시 PG/본인확인기관 인증창 호출 URL과 암호화 요청 데이터를 내려줍니다.
        return Map.of(
                "success", true,
                "txId", txId,
                "callbackUrl", passCallbackUrl,
                "message", "PASS 인증 요청이 생성되었습니다. PASS 앱에서 인증을 승인해 주세요."
        );
    }

    /** PASS 인증 완료 처리 (기관 콜백 또는 인증 완료 확인 호출) */
    @PostMapping("/pass/complete")
    @ResponseBody
    public Map<String, Object> completePassAuth(@RequestParam String txId,
                                                @RequestParam(required = false) String authResultCode,
                                                HttpSession session) {
        String savedTxId = (String) session.getAttribute("PASS_TX_ID");
        Long expireAt = (Long) session.getAttribute("PASS_TX_EXPIRE");
        String reqName = (String) session.getAttribute("PASS_REQ_NAME");
        String reqPhone = (String) session.getAttribute("PASS_REQ_PHONE");

        if (savedTxId == null || !savedTxId.equals(txId)) {
            return Map.of("success", false, "message", "유효하지 않은 PASS 인증 거래번호입니다.");
        }
        if (expireAt == null || System.currentTimeMillis() > expireAt) {
            session.removeAttribute("PASS_TX_ID");
            return Map.of("success", false, "message", "PASS 인증 유효시간(3분)이 만료되었습니다. 다시 요청해 주세요.");
        }

        // 실제 연동 시 본인확인기관 응답 코드 및 서명/복호화 결과 검증으로 대체
        boolean approved = (authResultCode == null || authResultCode.isBlank() || "0000".equals(authResultCode) || "SUCCESS".equalsIgnoreCase(authResultCode));
        if (!approved) {
            return Map.of("success", false, "message", "PASS 본인인증이 완료되지 않았습니다.");
        }

        session.setAttribute("PHONE_VERIFIED", true);
        session.setAttribute("PHONE_AUTH_NAME", reqName);
        session.setAttribute("PHONE_AUTH_TARGET", reqPhone);
        session.removeAttribute("PASS_TX_ID");
        session.removeAttribute("PASS_TX_EXPIRE");

        return Map.of("success", true, "redirectUrl", "/auth/terms");
    }

    /** 외부 PG/본인확인기관 리다이렉트 콜백 수신용 엔드포인트 */
    @GetMapping("/pass/callback")
    public String passCallback(@RequestParam(required = false) String txId,
                               @RequestParam(required = false) String resultCode,
                               HttpSession session,
                               Model model) {
        String savedTxId = (String) session.getAttribute("PASS_TX_ID");
        if (txId != null && txId.equals(savedTxId) && ("0000".equals(resultCode) || "SUCCESS".equalsIgnoreCase(resultCode))) {
            session.setAttribute("PHONE_VERIFIED", true);
            session.setAttribute("PHONE_AUTH_NAME", session.getAttribute("PASS_REQ_NAME"));
            session.setAttribute("PHONE_AUTH_TARGET", session.getAttribute("PASS_REQ_PHONE"));
            session.removeAttribute("PASS_TX_ID");
            session.removeAttribute("PASS_TX_EXPIRE");
            return "redirect:/auth/terms";
        }
        model.addAttribute("passError", "PASS 인증 결과를 확인할 수 없습니다. 다시 시도해 주세요.");
        return "auth/phoneAuth";
    }
}