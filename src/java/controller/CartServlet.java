package controller;

import cart.Cart;
import dao.FoodItemDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.FoodItem;
import model.RestaurantTable;

/**
 * CartServlet - manages the session-based cart before the order is submitted.
 *
 * URL: /cart
 *   GET               : show the cart.
 *   POST action=add    (id, qty) : add a food item / increase its quantity.
 *   POST action=update (id, qty) : set an exact quantity (0 removes the line).
 *   POST action=remove (id)      : remove a food line.
 *   POST action=clear            : empty the cart.
 *
 * All POST actions redirect back to /cart (Post/Redirect/Get) to avoid
 * duplicate submissions on refresh. Requires a table context in session.
 */
@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends CustomerBaseServlet {

    private final FoodItemDAO foodDAO = new FoodItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RestaurantTable table = requireTable(request, response);
        if (table == null) {
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/customer/cart.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        RestaurantTable table = getTable(request);
        if (table == null) {
            response.sendRedirect(request.getContextPath() + "/menu");
            return;
        }

        Cart cart = getCart(request);
        String action = request.getParameter("action");
        int foodId = parseInt(request.getParameter("id"), -1);

        if ("add".equals(action)) {
            int qty = parseInt(request.getParameter("qty"), 1);
            FoodItem food = (foodId > 0) ? foodDAO.getFoodById(foodId) : null;
            if (food != null && food.isAvailable() && qty > 0) {
                cart.addItem(food, qty);
            }
        } else if ("update".equals(action)) {
            int qty = parseInt(request.getParameter("qty"), -1);
            if (foodId > 0 && qty >= 0) {
                cart.updateQuantity(foodId, qty);
            }
        } else if ("remove".equals(action)) {
            if (foodId > 0) {
                cart.removeItem(foodId);
            }
        } else if ("clear".equals(action)) {
            cart.clear();
        }

        response.sendRedirect(request.getContextPath() + "/cart");
    }
}
