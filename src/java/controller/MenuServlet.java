package controller;

import dao.CategoryDAO;
import dao.FoodItemDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.Category;
import model.FoodItem;
import model.RestaurantTable;

/**
 * MenuServlet - shows the menu for the customer's table, grouped by category.
 *
 * URL: /menu
 *
 * Only ACTIVE categories and AVAILABLE food items are displayed (the DAOs do
 * not filter these, so it is done here). Requires a table context in session.
 */
@WebServlet(name = "MenuServlet", urlPatterns = {"/menu"})
public class MenuServlet extends CustomerBaseServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final FoodItemDAO foodDAO = new FoodItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        RestaurantTable table = requireTable(request, response);
        if (table == null) {
            return; // response already produced
        }

        // Keep only active categories, in DAO order.
        List<Category> categories = new ArrayList<>();
        // category_id -> its available food items
        Map<Integer, List<FoodItem>> menu = new LinkedHashMap<>();

        for (Category category : categoryDAO.getAllCategories()) {
            if (!category.isActive()) {
                continue;
            }
            List<FoodItem> available = new ArrayList<>();
            for (FoodItem food : foodDAO.getFoodByCategory(category.getCategoryId())) {
                if (food.isAvailable()) {
                    available.add(food);
                }
            }
            // Show the category even if empty? Only show categories that have items.
            if (!available.isEmpty()) {
                categories.add(category);
                menu.put(category.getCategoryId(), available);
            }
        }

        request.setAttribute("categories", categories);
        request.setAttribute("menu", menu);
        request.getRequestDispatcher("/WEB-INF/views/customer/menu.jsp")
                .forward(request, response);
    }
}
