package controller;

import cart.Cart;
import constant.CustomerConst;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.RestaurantTable;

/**
 * CustomerBaseServlet - shared helpers for the public Customer Ordering
 * servlets. It is NOT mapped to any URL itself; concrete customer servlets
 * extend it to reuse the table-context and cart handling.
 *
 * The customer flow requires a table context in the session, established when
 * the QR code is scanned ({@link TableEntryServlet}). Any customer page reached
 * without that context is bounced to a "please scan the QR code" page.
 */
public abstract class CustomerBaseServlet extends HttpServlet {

    /** @return the table stored in the session, or {@code null} if none. */
    protected RestaurantTable getTable(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        return (RestaurantTable) session.getAttribute(CustomerConst.TABLE);
    }

    /**
     * Ensure a table context exists. If it does not, forward to the "no table"
     * page and return {@code null} so the caller can stop processing.
     *
     * @return the current {@link RestaurantTable}, or {@code null} if none
     *         (in which case a response has already been produced)
     */
    protected RestaurantTable requireTable(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        RestaurantTable table = getTable(request);
        if (table == null) {
            request.getRequestDispatcher("/WEB-INF/views/customer/noTable.jsp")
                    .forward(request, response);
        }
        return table;
    }

    /** Get the session cart, creating and storing an empty one if needed. */
    protected Cart getCart(HttpServletRequest request) {
        HttpSession session = request.getSession(true);
        Cart cart = (Cart) session.getAttribute(CustomerConst.CART);
        if (cart == null) {
            cart = new Cart();
            session.setAttribute(CustomerConst.CART, cart);
        }
        return cart;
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
