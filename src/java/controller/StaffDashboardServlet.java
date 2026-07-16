package controller;

import dao.OrderDAO;
import dao.RestaurantTableDAO;
import dao.AssistanceRequestDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;
import model.Orders;
import model.RestaurantTable;

/**
 * StaffDashboardServlet - the Staff home dashboard.
 *
 * URL: /staff/dashboard
 *
 * Shows every restaurant table with its current status and, where one exists,
 * the active order on that table (Pending..Served). Also surfaces the number of
 * pending customer assistance requests. Protected by AuthFilter (Staff role).
 */
@WebServlet(name = "StaffDashboardServlet", urlPatterns = {"/staff/dashboard"})
public class StaffDashboardServlet extends StaffBaseServlet {

    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final AssistanceRequestDAO requestDAO = new AssistanceRequestDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // table_id -> its active order (only tables that currently have one)
        Map<Integer, Orders> activeByTable = new LinkedHashMap<>();
        for (RestaurantTable table : tableDAO.getAllTables()) {
            Orders active = orderDAO.getActiveOrderByTable(table.getTableId());
            if (active != null) {
                activeByTable.put(table.getTableId(), active);
            }
        }

        request.setAttribute("tables", tableDAO.getAllTables());
        request.setAttribute("activeByTable", activeByTable);
        request.setAttribute("pendingCount", requestDAO.getPendingRequests().size());

        request.getRequestDispatcher("/WEB-INF/views/staff/dashboard.jsp")
                .forward(request, response);
    }
}
