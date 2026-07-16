package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * StaffHomeServlet - landing page for logged-in Staff users.
 *
 * Access to /staff/* is enforced by {@link AuthFilter}; this servlet forwards
 * to the Staff dashboard JSP (kept under WEB-INF so it cannot be reached
 * directly by URL).
 */
@WebServlet(name = "StaffHomeServlet", urlPatterns = {"/staff/home"})
public class StaffHomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/staff/home.jsp")
                .forward(request, response);
    }
}
