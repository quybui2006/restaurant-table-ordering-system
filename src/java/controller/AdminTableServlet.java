package controller;

import dao.OrderDAO;
import dao.RestaurantTableDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Arrays;
import java.util.List;
import model.RestaurantTable;

/**
 * AdminTableServlet - Restaurant table management (list / add / edit / delete),
 * covering capacity and QR-code updates through the edit form.
 *
 * URL: /admin/tables
 *   GET                        : list all tables (optional ?edit={id}).
 *   POST action=save (id=0)    : add a new table.
 *   POST action=save (id>0)    : update an existing table.
 *   POST action=delete         : delete a table (blocked if it has an active order).
 *
 * Validation:
 *   - table number and QR code are required and must be unique.
 *   - capacity must be a number greater than zero (schema also enforces this).
 *   - status must be one of Available / Occupied / Cleaning.
 *
 * Uses Post/Redirect/Get. Protected by AuthFilter (Admin role).
 */
@WebServlet(name = "AdminTableServlet", urlPatterns = {"/admin/tables"})
public class AdminTableServlet extends AdminBaseServlet {

    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();
    private final OrderDAO orderDAO = new OrderDAO();

    private static final List<String> STATUSES =
            Arrays.asList("Available", "Occupied", "Cleaning");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("tables", tableDAO.getAllTables());
        request.setAttribute("statuses", STATUSES);

        int editId = parseInt(request.getParameter("edit"), -1);
        if (editId > 0) {
            request.setAttribute("editTable", tableDAO.getTableById(editId));
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/tables.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String ctx = request.getContextPath();
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            int id = parseInt(request.getParameter("id"), -1);
            // Do not delete a table that currently has an active order.
            if (orderDAO.getActiveOrderByTable(id) != null) {
                response.sendRedirect(ctx + "/admin/tables?err=active");
                return;
            }
            boolean ok = tableDAO.deleteTable(id);
            // Deletion can still fail on FK if the table has historical orders.
            response.sendRedirect(ctx + "/admin/tables?" + (ok ? "msg=deleted" : "err=inuse"));
            return;
        }

        // action=save (add when id<=0, update when id>0)
        int id = parseInt(request.getParameter("id"), 0);
        String number = trim(request.getParameter("tableNumber"));
        String qrCode = trim(request.getParameter("qrCode"));
        String status = trim(request.getParameter("status"));
        int capacity = parseInt(request.getParameter("capacity"), 0);

        if (number == null || number.isEmpty() || qrCode == null || qrCode.isEmpty()) {
            response.sendRedirect(ctx + "/admin/tables?err=required" + editSuffix(id));
            return;
        }
        if (capacity <= 0) {
            response.sendRedirect(ctx + "/admin/tables?err=capacity" + editSuffix(id));
            return;
        }
        if (!STATUSES.contains(status)) {
            status = "Available";
        }
        if (isDuplicate(number, qrCode, id)) {
            response.sendRedirect(ctx + "/admin/tables?err=dup" + editSuffix(id));
            return;
        }

        RestaurantTable table = new RestaurantTable(id, number, capacity, qrCode, status);
        if (id > 0) {
            boolean ok = tableDAO.updateTable(table);
            response.sendRedirect(ctx + "/admin/tables?" + (ok ? "msg=updated" : "err=save"));
        } else {
            int newId = tableDAO.insertTable(table);
            response.sendRedirect(ctx + "/admin/tables?" + (newId > 0 ? "msg=added" : "err=save"));
        }
    }

    /** True if another table (different id) already uses this number or QR code. */
    private boolean isDuplicate(String number, String qrCode, int selfId) {
        for (RestaurantTable t : tableDAO.getAllTables()) {
            if (t.getTableId() == selfId) {
                continue;
            }
            if (t.getTableNumber().equalsIgnoreCase(number)
                    || t.getQrCode().equalsIgnoreCase(qrCode)) {
                return true;
            }
        }
        return false;
    }

    /** Keep the edit form open on validation errors during an update. */
    private String editSuffix(int id) {
        return id > 0 ? "&edit=" + id : "";
    }
}
