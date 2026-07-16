package controller;

import dao.FoodItemDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.FoodItem;
import model.RestaurantTable;

/**
 * FoodDetailServlet - shows the details of a single food item with an
 * add-to-cart form.
 *
 * URL: /food?id={foodId}
 *
 * Requires a table context in session. Unavailable or unknown items are
 * rejected back to the menu-detail page with a message.
 */
@WebServlet(name = "FoodDetailServlet", urlPatterns = {"/food"})
public class FoodDetailServlet extends CustomerBaseServlet {

    private final FoodItemDAO foodDAO = new FoodItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        RestaurantTable table = requireTable(request, response);
        if (table == null) {
            return;
        }

        int foodId = parseInt(request.getParameter("id"), -1);
        FoodItem food = (foodId > 0) ? foodDAO.getFoodById(foodId) : null;

        if (food == null) {
            request.setAttribute("error", "Food item not found.");
        } else if (!food.isAvailable()) {
            request.setAttribute("error", "This item is currently unavailable.");
            request.setAttribute("food", food);
        } else {
            request.setAttribute("food", food);
        }

        request.getRequestDispatcher("/WEB-INF/views/customer/food.jsp")
                .forward(request, response);
    }
}
