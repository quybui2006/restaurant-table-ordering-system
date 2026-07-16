package controller;

import dao.AccountDAO;
import dao.CategoryDAO;
import dao.FoodItemDAO;
import dao.InvoiceDAO;
import dao.OrderDAO;
import dao.OrderDetailDAO;
import dao.RestaurantTableDAO;
import dao.RoleDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Calendar;
import java.util.Date;
import model.Account;
import model.Invoice;
import model.Orders;
import model.Role;

/**
 * AdminDashboardServlet - the Admin overview dashboard.
 *
 * URL: /admin/dashboard
 *
 * Shows headline counts (tables, food items, categories, staff accounts,
 * invoices), total paid revenue, and today's / pending order counts. Every
 * number is derived from the existing DAOs; no totals are stored in the schema,
 * so revenue is summed from OrderDetail per invoiced order. Protected by
 * AuthFilter (Admin role).
 */
@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends AdminBaseServlet {

    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();
    private final FoodItemDAO foodDAO = new FoodItemDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final AccountDAO accountDAO = new AccountDAO();
    private final RoleDAO roleDAO = new RoleDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Simple entity counts (reuse existing list DAOs).
        request.setAttribute("totalTables", tableDAO.getAllTables().size());
        request.setAttribute("totalFoods", foodDAO.getAllFoodItems().size());
        request.setAttribute("totalCategories", categoryDAO.getAllCategories().size());
        request.setAttribute("totalInvoices", invoiceDAO.getInvoices().size());

        // Staff accounts = accounts whose role is "Staff".
        request.setAttribute("totalStaff", countStaffAccounts());

        // Total paid revenue: sum each invoiced order's total (no stored totals).
        BigDecimal revenue = BigDecimal.ZERO;
        for (Invoice inv : invoiceDAO.getInvoices()) {
            revenue = revenue.add(orderTotal(inv.getOrderId(), orderDetailDAO));
        }
        request.setAttribute("totalRevenue", revenue);

        // Today's orders and pending orders, filtered in Java from all orders.
        int todayOrders = 0;
        int pendingOrders = 0;
        for (Orders o : orderDAO.getAllOrders()) {
            if (isToday(o.getCreatedAt())) {
                todayOrders++;
            }
            if ("Pending".equals(o.getStatus())) {
                pendingOrders++;
            }
        }
        request.setAttribute("todayOrders", todayOrders);
        request.setAttribute("pendingOrders", pendingOrders);

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp")
                .forward(request, response);
    }

    /** Count accounts that belong to the Staff role. */
    private int countStaffAccounts() {
        int staffRoleId = -1;
        for (Role r : roleDAO.getAllRoles()) {
            if ("Staff".equals(r.getRoleName())) {
                staffRoleId = r.getRoleId();
                break;
            }
        }
        int count = 0;
        for (Account a : accountDAO.getAllAccounts()) {
            if (a.getRoleId() == staffRoleId) {
                count++;
            }
        }
        return count;
    }

    /** True if the given timestamp falls on the current calendar date. */
    private boolean isToday(Date when) {
        if (when == null) {
            return false;
        }
        Calendar c1 = Calendar.getInstance();
        Calendar c2 = Calendar.getInstance();
        c2.setTime(when);
        return c1.get(Calendar.YEAR) == c2.get(Calendar.YEAR)
                && c1.get(Calendar.DAY_OF_YEAR) == c2.get(Calendar.DAY_OF_YEAR);
    }
}
