package controller;

import constant.CustomerConst;
import dao.AssistanceRequestDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.AssistanceRequest;
import model.RestaurantTable;

/**
 * AssistanceServlet - raises "Call Staff" and "Request Bill" actions for the
 * customer's table so staff can see and handle them.
 *
 * URL: /assistance (POST)
 *   type=call : creates a CallStaff request.
 *   type=bill : creates a RequestBill request.
 *
 * After creating the request the customer is sent to the order status page with
 * a confirmation flag. Requires a table context. Public endpoint (no login).
 */
@WebServlet(name = "AssistanceServlet", urlPatterns = {"/assistance"})
public class AssistanceServlet extends CustomerBaseServlet {

    private final AssistanceRequestDAO requestDAO = new AssistanceRequestDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        RestaurantTable table = getTable(request);
        if (table == null) {
            response.sendRedirect(request.getContextPath() + "/menu");
            return;
        }

        String type = request.getParameter("type");
        String requestType = null;
        if ("call".equals(type)) {
            requestType = CustomerConst.REQ_CALL_STAFF;
        } else if ("bill".equals(type)) {
            requestType = CustomerConst.REQ_REQUEST_BILL;
        }

        String flag = "invalid";
        if (requestType != null) {
            AssistanceRequest req = new AssistanceRequest();
            req.setTableId(table.getTableId());
            req.setRequestType(requestType);
            int id = requestDAO.createRequest(req);
            flag = (id > 0) ? type : "error";
        }

        response.sendRedirect(request.getContextPath() + "/order/status?requested=" + flag);
    }
}
