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
 * TableEntryServlet - entry point when a customer scans a table's QR code.
 *
 * URL: /table/{qrCode}  (e.g. /table/QR-T01-abc123)
 *
 * Looks up the table by its QR code, stores it in the session as the customer's
 * table context, and forwards to the menu. An unknown QR code shows an error
 * page. This is a public endpoint (no login) and is not matched by AuthFilter.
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

        if (qrCode == null || qrCode.isEmpty()) {
            invalid(request, response, "No QR code provided.");
            return;
        }

        RestaurantTable table = tableDAO.getTableByQRCode(qrCode);
        if (table == null) {
            invalid(request, response, "Unknown QR code. Please scan the code on your table.");
            return;
        }

        // Establish the table context for this customer session.
        HttpSession session = request.getSession(true);
        session.setAttribute(CustomerConst.TABLE, table);

        response.sendRedirect(request.getContextPath() + "/menu");
    }

    private void invalid(HttpServletRequest request, HttpServletResponse response,
            String message) throws ServletException, IOException {
        request.setAttribute("error", message);
        request.getRequestDispatcher("/WEB-INF/views/customer/noTable.jsp")
                .forward(request, response);
    }
}
