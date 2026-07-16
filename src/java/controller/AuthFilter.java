package controller;

import constant.SessionConst;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * AuthFilter - role-based access control for the authenticated areas.
 *
 * Guards:
 *   /admin/*  -> requires a logged-in user whose role is Admin
 *   /staff/*  -> requires a logged-in user whose role is Staff
 *
 * The public customer ordering flow and the /login, /logout endpoints are NOT
 * matched by this filter, so they remain accessible without a session.
 *
 * Behaviour:
 *   - Not logged in            -> redirect to /login
 *   - Logged in but wrong role -> 403 Forbidden
 *   - Logged in with the role  -> request continues down the chain
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {"/admin/*", "/staff/*"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        boolean loggedIn = session != null
                && session.getAttribute(SessionConst.ACCOUNT) != null;

        if (!loggedIn) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String role = (String) session.getAttribute(SessionConst.ROLE);
        String path = request.getServletPath(); // e.g. /admin/home

        boolean allowed =
                (path.startsWith("/admin/") && SessionConst.ROLE_ADMIN.equals(role))
             || (path.startsWith("/staff/") && SessionConst.ROLE_STAFF.equals(role));

        if (!allowed) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "You do not have permission to access this area.");
            return;
        }

        chain.doFilter(req, res);
    }
}
