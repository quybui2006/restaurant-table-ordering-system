package controller;

import constant.CustomerConst;
import dao.RestaurantTableDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.RestaurantTable;

/**
 * TableEntryServlet - establishes the customer's table context.
 *
 * URLs:
 *   GET  /table/{qrCode}  (e.g. /table/QR-T01-abc123) : scan flow.
 *   POST /table/select    (tableId)                   : picker on the menu page.
 *
 * Both store the table in the session and send the customer to the menu; a bad
 * QR code / id simply returns to the menu, where the picker is shown. Public
 * endpoint (no login), not matched by AuthFilter.
 */
@WebServlet(name = "TableEntryServlet", urlPatterns = {"/table/*"})
public class TableEntryServlet extends CustomerBaseServlet {

    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // pathInfo is "/QR-T01-abc123" -> strip the leading slash.
        String pathInfo = request.getPathInfo();
        String qrCode = (pathInfo == null) ? null : pathInfo.replaceFirst("^/", "").trim();

        RestaurantTable table = (qrCode == null || qrCode.isEmpty())
                ? null : tableDAO.getTableByQRCode(qrCode);

        if (table == null) {
            // Unknown code: back to the menu, where the table can be picked.
            response.sendRedirect(request.getContextPath() + "/menu?err=table");
            return;
        }

        select(request, response, table);
    }

    /** Table picker on the menu page: POST /table/select with tableId. */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int tableId = parseInt(request.getParameter("tableId"), -1);
        RestaurantTable table = (tableId > 0) ? tableDAO.getTableById(tableId) : null;

        if (table == null) {
            response.sendRedirect(request.getContextPath() + "/menu?err=table");
            return;
        }

        select(request, response, table);
    }

    /** Establish the table context for this customer session. */
    private void select(HttpServletRequest request, HttpServletResponse response,
            RestaurantTable table) throws IOException {
        HttpSession session = request.getSession(true);
        session.setAttribute(CustomerConst.TABLE, table);
        response.sendRedirect(request.getContextPath() + "/menu");
    }
}
