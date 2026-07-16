package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * AdminHomeServlet - landing page for logged-in Admin users.
 *
 * Access to /admin/* is enforced by {@link AuthFilter}; this servlet simply
 * forwards to the Admin dashboard JSP (kept under WEB-INF so it cannot be
 * reached directly by URL).
 */
@WebServlet(name = "AdminHomeServlet", urlPatterns = {"/admin/home"})
public class AdminHomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/admin/home.jsp")
                .forward(request, response);
    }
}
