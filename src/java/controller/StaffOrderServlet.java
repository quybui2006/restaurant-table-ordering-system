package controller;

import dao.AccountDAO;
import dao.FoodItemDAO;
import dao.InvoiceDAO;
import dao.OrderDAO;
import dao.OrderDetailDAO;
import dao.RestaurantTableDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import model.Account;
import model.FoodItem;
import model.Invoice;
import model.OrderDetail;
import model.Orders;
import model.RestaurantTable;
import util.OrderStatusFlow;
import viewmodel.OrderLineView;

/**
 * StaffOrderServlet - view and manage a single order.
 *
 * URL: /staff/order?id={orderId}
 *   GET  : show order details, line items, total, the next allowed status, and
 *          (when the order is Completed) the invoice section.
 *   POST action=status  (newStatus)      : advance status, validated by
 *                                           {@link OrderStatusFlow}.
 *   POST action=invoice (paymentMethod)  : generate the invoice for a Completed
 *                                           order (records the logged-in staff).
 *   POST action=free                     : mark the table Available after the
 *                                           order has been invoiced (paid).
 *
 * The whole close-out (advance to Completed -> generate invoice -> free table)
 * is driven from this one page keyed by order_id, so it stays reachable even
 * though a Completed order is no longer an "active" order for its table.
 * Protected by AuthFilter (Staff role).
 */
@WebServlet(name = "StaffOrderServlet", urlPatterns = {"/staff/order"})
public class StaffOrderServlet extends StaffBaseServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();
    private final FoodItemDAO foodDAO = new FoodItemDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();
    private final AccountDAO accountDAO = new AccountDAO();

    private static final List<String> PAYMENT_METHODS =
            Arrays.asList("Cash", "Card", "EWallet");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int orderId = parseInt(request.getParameter("id"), -1);
        Orders order = (orderId > 0) ? orderDAO.getOrderById(orderId) : null;

        if (order == null) {
            request.setAttribute("error", "Order not found.");
            request.getRequestDispatcher("/WEB-INF/views/staff/order.jsp")
                    .forward(request, response);
            return;
        }

        RestaurantTable table = tableDAO.getTableById(order.getTableId());

        // Build display lines + total.
        List<OrderLineView> lines = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;
        for (OrderDetail detail : orderDetailDAO.getOrderDetails(orderId)) {
            FoodItem food = foodDAO.getFoodById(detail.getFoodId());
            String name = (food != null) ? food.getFoodName() : ("#" + detail.getFoodId());
            OrderLineView line = new OrderLineView(name, detail.getUnitPrice(), detail.getQuantity());
            lines.add(line);
            total = total.add(line.getLineTotal());
        }

        Invoice invoice = findInvoiceByOrder(orderId);
        if (invoice != null) {
            Account staff = accountDAO.getAccountById(invoice.getAccountId());
            request.setAttribute("invoice", invoice);
            request.setAttribute("invoiceStaffName", staff != null ? staff.getFullName() : "");
        }

        request.setAttribute("order", order);
        request.setAttribute("table", table);
        request.setAttribute("lines", lines);
        request.setAttribute("total", total);
        request.setAttribute("nextStatus", OrderStatusFlow.next(order.getStatus()));
        request.setAttribute("paymentMethods", PAYMENT_METHODS);

        request.getRequestDispatcher("/WEB-INF/views/staff/order.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int orderId = parseInt(request.getParameter("id"), -1);
        Orders order = (orderId > 0) ? orderDAO.getOrderById(orderId) : null;
        if (order == null) {
            response.sendRedirect(request.getContextPath() + "/staff/dashboard");
            return;
        }

        String action = request.getParameter("action");
        String ctx = request.getContextPath();

        if ("status".equals(action)) {
            String target = request.getParameter("newStatus");
            if (OrderStatusFlow.canAdvance(order.getStatus(), target)) {
                orderDAO.updateOrderStatus(orderId, target);
                response.sendRedirect(ctx + "/staff/order?id=" + orderId);
            } else {
                response.sendRedirect(ctx + "/staff/order?id=" + orderId + "&err=badstatus");
            }

        } else if ("invoice".equals(action)) {
            String method = request.getParameter("paymentMethod");
            boolean okState = "Completed".equals(order.getStatus());
            boolean okMethod = PAYMENT_METHODS.contains(method);
            boolean notYet = findInvoiceByOrder(orderId) == null;

            if (okState && okMethod && notYet) {
                Account staff = getAccount(request);
                Invoice inv = new Invoice();
                inv.setOrderId(orderId);
                inv.setAccountId(staff.getAccountId());
                inv.setPaymentMethod(method);
                invoiceDAO.createInvoice(inv);
                response.sendRedirect(ctx + "/staff/order?id=" + orderId);
            } else {
                response.sendRedirect(ctx + "/staff/order?id=" + orderId + "&err=invoice");
            }

        } else if ("free".equals(action)) {
            // Only free the table once the order has been invoiced (paid).
            if (findInvoiceByOrder(orderId) != null) {
                tableDAO.updateTableStatus(order.getTableId(), "Available");
                response.sendRedirect(ctx + "/staff/dashboard");
            } else {
                response.sendRedirect(ctx + "/staff/order?id=" + orderId + "&err=free");
            }

        } else {
            response.sendRedirect(ctx + "/staff/order?id=" + orderId);
        }
    }

    /**
     * Find the invoice for an order, if any. Reuses {@link InvoiceDAO#getInvoices()}
     * (there is no by-order finder) and matches on order_id, which is unique per
     * the Invoice table's UNIQUE(order_id) constraint.
     */
    private Invoice findInvoiceByOrder(int orderId) {
        for (Invoice inv : invoiceDAO.getInvoices()) {
            if (inv.getOrderId() == orderId) {
                return inv;
            }
        }
        return null;
    }
}
