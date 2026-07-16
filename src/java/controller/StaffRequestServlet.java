package controller;

import dao.AssistanceRequestDAO;
import dao.RestaurantTableDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;
import model.Account;
import model.RestaurantTable;

/**
 * StaffRequestServlet - view and handle customer assistance requests
 * (Call Staff / Request Bill).
 *
 * URL: /staff/requests
 *   GET               : list all pending requests, oldest first.
 *   POST action=handle (requestId) : mark a request Handled, recording the
 *                                     logged-in staff as the handler.
 *
 * Protected by AuthFilter (Staff role).
 */
@WebServlet(name = "StaffRequestServlet", urlPatterns = {"/staff/requests"})
public class StaffRequestServlet extends StaffBaseServlet {

    private final AssistanceRequestDAO requestDAO = new AssistanceRequestDAO();
    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // table_id -> table_number, so the JSP can show which table asked.
        Map<Integer, String> tableNumbers = new LinkedHashMap<>();
        for (RestaurantTable table : tableDAO.getAllTables()) {
            tableNumbers.put(table.getTableId(), table.getTableNumber());
        }

        request.setAttribute("requests", requestDAO.getPendingRequests());
        request.setAttribute("tableNumbers", tableNumbers);

        request.getRequestDispatcher("/WEB-INF/views/staff/requests.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String action = request.getParameter("action");
        if ("handle".equals(action)) {
            int requestId = parseInt(request.getParameter("requestId"), -1);
            Account staff = getAccount(request);
            if (requestId > 0 && staff != null) {
                requestDAO.updateRequestStatus(requestId, "Handled", staff.getAccountId());
            }
        }
        response.sendRedirect(request.getContextPath() + "/staff/requests");
    }
}
