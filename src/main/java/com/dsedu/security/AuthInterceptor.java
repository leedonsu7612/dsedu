package com.dsedu.security;

import com.dsedu.domain.MenuVO;
import com.dsedu.domain.UserVO;
import com.dsedu.mapper.MenuMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.util.Collections;
import java.util.List;

@Component
@RequiredArgsConstructor
public class AuthInterceptor implements HandlerInterceptor {

    private final MenuMapper menuMapper;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = (contextPath != null && !contextPath.isEmpty() && uri.startsWith(contextPath))
                ? uri.substring(contextPath.length())
                : uri;

        HttpSession session = request.getSession(false);
        UserVO loginUser = (session != null) ? (UserVO) session.getAttribute("LOGIN_USER") : null;

        if (loginUser == null) {
            if (isApiRequest(request, path)) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"success\":false,\"message\":\"로그인이 필요합니다.\"}");
                return false;
            }
            String loginUrl = ((contextPath != null) ? contextPath : "") + "/auth/login";
            response.sendRedirect(loginUrl);
            return false;
        }

        if (path.startsWith("/admin") && !"ADMIN".equalsIgnoreCase(loginUser.getRoleCd())) {
            if (isApiRequest(request, path)) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"success\":false,\"message\":\"관리자 권한이 필요합니다.\"}");
            } else {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자 권한이 필요합니다.");
            }
            return false;
        }

        List<MenuVO> allowedMenus = menuMapper.selectMenusByRole(loginUser.getRoleCd());
        request.setAttribute("ALLOWED_MENUS", allowedMenus != null ? allowedMenus : Collections.emptyList());
        return true;
    }

    private boolean isApiRequest(HttpServletRequest request, String path) {
        if (path.contains("/api/")) {
            return true;
        }
        String requestedWith = request.getHeader("X-Requested-With");
        if ("XMLHttpRequest".equalsIgnoreCase(requestedWith)) {
            return true;
        }
        String accept = request.getHeader("Accept");
        return accept != null && accept.contains("application/json") && !accept.contains("text/html");
    }
}