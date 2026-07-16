package controller;

import constant.SessionConst;
import dao.OrderDetailDAO;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.math.BigDecimal;
import model.Account;
import model.OrderDetail;

/**
 * AdminBaseServlet - shared helpers for the Admin module servlets.
 *
 * Access to /admin/* is already enforced by {@link AuthFilter} (Admin role), so
 * these servlets can assume a logged-in admin Account is present in the session.
 * Not mapped to any URL itself.
 */
public abstract class AdminBaseServlet extends HttpServlet {

    /** @return the logged-in admin {@link Account}, or {@code null} if absent. */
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

    /** Trim a request parameter, returning {@code null} unchanged. */
    protected String trim(String s) {
        return (s == null) ? null : s.trim();
    }

    /**
     * Compute the total for one order by summing quantity * unit_price over its
     * lines. Reuses {@link OrderDetailDAO#getOrderDetails(int)} instead of a
     * stored total (the schema keeps no totals) so it matches how the Staff and
     * Customer modules already compute money.
     *
     * @param orderId   the order to total
     * @param detailDAO an OrderDetailDAO to read the lines with
     * @return the order total (never null; {@code BigDecimal.ZERO} if no lines)
     */
    protected BigDecimal orderTotal(int orderId, OrderDetailDAO detailDAO) {
        BigDecimal total = BigDecimal.ZERO;
        for (OrderDetail d : detailDAO.getOrderDetails(orderId)) {
            total = total.add(d.getUnitPrice().multiply(BigDecimal.valueOf(d.getQuantity())));
        }
        return total;
    }
}
