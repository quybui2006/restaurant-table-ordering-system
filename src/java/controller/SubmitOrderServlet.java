package controller;

import cart.Cart;
import cart.CartItem;
import dao.OrderDAO;
import dao.OrderDetailDAO;
import dao.RestaurantTableDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import model.OrderDetail;
import model.Orders;
import model.RestaurantTable;

/**
 * SubmitOrderServlet - turns the session cart into a database order.
 *
 * URL: /order/submit (POST)
 *
 * Behaviour:
 *   - If the table has no active order, a new order is created (status Pending)
 *     and the table is marked Occupied.
 *   - If an active order already exists (the customer is adding more food), the
 *     cart lines are merged into it: existing foods have their quantity
 *     increased, new foods are inserted. This respects the database's
 *     UNIQUE(order_id, food_id) constraint and the "one active order per table"
 *     rule.
 *   - unit_price is captured from the cart (the price at the time it was added).
 *   - The cart is cleared and the customer is sent to the order status page.
 *
 * Requires a table context in session. Public endpoint (no login).
 */
@WebServlet(name = "SubmitOrderServlet", urlPatterns = {"/order/submit"})
public class SubmitOrderServlet extends CustomerBaseServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();
    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        RestaurantTable table = getTable(request);
        if (table == null) {
            response.sendRedirect(request.getContextPath() + "/menu");
            return;
        }

        Cart cart = getCart(request);
        if (cart.isEmpty()) {
            // Nothing to submit: send them back to the cart.
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        // Find or create the active order for this table.
        Orders active = orderDAO.getActiveOrderByTable(table.getTableId());
        int orderId;
        if (active == null) {
            Orders order = new Orders();
            order.setTableId(table.getTableId());
            order.setStatus("Pending");
            orderId = orderDAO.createOrder(order);
            if (orderId <= 0) {
                request.setAttribute("error", "Could not submit your order. Please try again.");
                request.getRequestDispatcher("/WEB-INF/views/customer/cart.jsp")
                        .forward(request, response);
                return;
            }
            // Reflect occupancy in the database and in this session's copy.
            tableDAO.updateTableStatus(table.getTableId(), "Occupied");
            table.setStatus("Occupied");
        } else {
            orderId = active.getOrderId();
        }

        // Map existing lines by food_id so we can merge quantities.
        Map<Integer, OrderDetail> existing = new HashMap<>();
        for (OrderDetail d : orderDetailDAO.getOrderDetails(orderId)) {
            existing.put(d.getFoodId(), d);
        }

        for (CartItem item : cart.getItems()) {
            OrderDetail already = existing.get(item.getFoodId());
            if (already != null) {
                orderDetailDAO.updateQuantity(already.getOrderDetailId(),
                        already.getQuantity() + item.getQuantity());
            } else {
                OrderDetail line = new OrderDetail(
                        0, orderId, item.getFoodId(), item.getQuantity(), item.getUnitPrice());
                orderDetailDAO.addFoodToOrder(line);
            }
        }

        cart.clear();
        response.sendRedirect(request.getContextPath() + "/order/status");
    }

    /** A stray GET (e.g. refresh) just goes to the status page. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/order/status");
    }
}
