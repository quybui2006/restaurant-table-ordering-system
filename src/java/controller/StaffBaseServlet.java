package controller;

import constant.SessionConst;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import model.Account;

/**
 * StaffBaseServlet - shared helpers for the Staff module servlets.
 *
 * Access to /staff/* is already enforced by {@link AuthFilter} (Staff role), so
 * these servlets can assume a logged-in staff Account is present in the session.
 * Not mapped to any URL itself.
 */
public abstract class StaffBaseServlet extends HttpServlet {

    /** @return the logged-in staff {@link Account}, or {@code null} if absent. */
    protected Account getAccount(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        return (Account) session.getAttribute(SessionConst.ACCOUNT);
    }

    /** Parse an int request parameter, returning {@code def} on any problem. */
    protected int parseInt(String value, int def) {
        if (value == null) {
            return def;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }
}
