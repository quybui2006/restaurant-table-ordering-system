package controller;

import constant.SessionConst;
import dao.AccountDAO;
import dao.RoleDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.Account;
import model.Role;

/**
 * LoginServlet - handles Staff/Admin authentication.
 *
 * GET  /login : shows the login form (login.jsp).
 * POST /login : validates the submitted username/password. On success it stores
 *               the {@link Account} and its role name in the session and
 *               redirects to the role-specific home page. On failure it
 *               re-displays the form with an error message.
 *
 * NOTE (demo project): passwords are compared as PLAINTEXT against the
 * password_hash column, per the agreed project scope. In a real system the
 * input would be hashed before comparison.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final AccountDAO accountDAO = new AccountDAO();
    private final RoleDAO roleDAO = new RoleDAO();

    /** Show the login form. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Already logged in? Send them to their home page instead of the form.
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute(SessionConst.ACCOUNT) != null) {
            redirectByRole(request, response, (String) session.getAttribute(SessionConst.ROLE));
            return;
        }
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    /** Process a login attempt. */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = trim(request.getParameter("username"));
        String password = request.getParameter("password");

        if (username == null || username.isEmpty() || password == null || password.isEmpty()) {
            fail(request, response, "Please enter both username and password.", username);
            return;
        }

        // Plaintext comparison (demo): the raw password is matched directly
        // against the password_hash column.
        Account account = accountDAO.login(username, password);

        if (account == null) {
            fail(request, response, "Invalid username or password.", username);
            return;
        }
        if (!account.isActive()) {
            fail(request, response, "This account has been disabled.", username);
            return;
        }

        // Resolve the role name so filters/JSPs can authorise by role.
        Role role = roleDAO.getRoleById(account.getRoleId());
        String roleName = (role != null) ? role.getRoleName() : null;

        // Prevent session fixation: discard any pre-login session and issue a
        // brand-new one (new session id) at the moment privileges are granted.
        HttpSession oldSession = request.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        HttpSession session = request.getSession(true);
        session.setAttribute(SessionConst.ACCOUNT, account);
        session.setAttribute(SessionConst.ROLE, roleName);

        redirectByRole(request, response, roleName);
    }

    /** Redirect a logged-in user to the correct landing page for their role. */
    private void redirectByRole(HttpServletRequest request, HttpServletResponse response,
            String roleName) throws IOException {
        String ctx = request.getContextPath();
        if (SessionConst.ROLE_ADMIN.equals(roleName)) {
            response.sendRedirect(ctx + "/admin/home");
        } else if (SessionConst.ROLE_STAFF.equals(roleName)) {
            response.sendRedirect(ctx + "/staff/home");
        } else {
            // Unknown role: clear session and show the form again.
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect(ctx + "/login");
        }
    }

    /** Re-show the login form with an error message and the entered username. */
    private void fail(HttpServletRequest request, HttpServletResponse response,
            String message, String username) throws ServletException, IOException {
        request.setAttribute("error", message);
        request.setAttribute("username", username);
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    private static String trim(String s) {
        return (s == null) ? null : s.trim();
    }
}
