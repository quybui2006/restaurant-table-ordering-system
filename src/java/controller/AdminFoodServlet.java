package controller;

import dao.CategoryDAO;
import dao.FoodItemDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import model.FoodItem;

/**
 * AdminFoodServlet - Food item management (list / add / edit / delete /
 * enable-disable availability).
 *
 * URL: /admin/foods
 *   GET                        : list all food items + category options
 *                                (optional ?edit={id} to pre-fill the form).
 *   POST action=save (id=0)    : add a new food item.
 *   POST action=save (id>0)    : update an existing food item.
 *   POST action=toggle         : flip is_available (enable / disable).
 *   POST action=delete         : delete a food item.
 *
 * Validation:
 *   - food name is required.
 *   - price must be a number greater than zero.
 *   - the selected category must exist.
 *
 * Uses Post/Redirect/Get. Protected by AuthFilter (Admin role).
 */
@WebServlet(name = "AdminFoodServlet", urlPatterns = {"/admin/foods"})
public class AdminFoodServlet extends AdminBaseServlet {

    private final FoodItemDAO foodDAO = new FoodItemDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("foods", foodDAO.getAllFoodItems());
        request.setAttribute("categories", categoryDAO.getAllCategories());

        int editId = parseInt(request.getParameter("edit"), -1);
        if (editId > 0) {
            request.setAttribute("editFood", foodDAO.getFoodById(editId));
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/foods.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String ctx = request.getContextPath();
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            int id = parseInt(request.getParameter("id"), -1);
            // Delete fails at the FK if the item appears in any order history.
            boolean ok = foodDAO.deleteFoodItem(id);
            response.sendRedirect(ctx + "/admin/foods?" + (ok ? "msg=deleted" : "err=inuse"));
            return;
        }

        if ("toggle".equals(action)) {
            int id = parseInt(request.getParameter("id"), -1);
            FoodItem food = (id > 0) ? foodDAO.getFoodById(id) : null;
            if (food != null) {
                food.setAvailable(!food.isAvailable());
                foodDAO.updateFoodItem(food);
                response.sendRedirect(ctx + "/admin/foods?msg=toggled");
            } else {
                response.sendRedirect(ctx + "/admin/foods?err=save");
            }
            return;
        }

        // action=save (add when id<=0, update when id>0)
        int id = parseInt(request.getParameter("id"), 0);
        String name = trim(request.getParameter("foodName"));
        String description = trim(request.getParameter("description"));
        String imageUrl = trim(request.getParameter("imageUrl"));
        int categoryId = parseInt(request.getParameter("categoryId"), -1);
        boolean available = request.getParameter("isAvailable") != null;

        if (name == null || name.isEmpty()) {
            response.sendRedirect(ctx + "/admin/foods?err=name" + editSuffix(id));
            return;
        }
        BigDecimal price = parsePrice(request.getParameter("price"));
        if (price == null || price.signum() <= 0) {
            response.sendRedirect(ctx + "/admin/foods?err=price" + editSuffix(id));
            return;
        }
        if (categoryDAO.getCategoryById(categoryId) == null) {
            response.sendRedirect(ctx + "/admin/foods?err=category" + editSuffix(id));
            return;
        }

        FoodItem food = new FoodItem(id, categoryId, name, description, price, imageUrl, available);
        if (id > 0) {
            boolean ok = foodDAO.updateFoodItem(food);
            response.sendRedirect(ctx + "/admin/foods?" + (ok ? "msg=updated" : "err=save"));
        } else {
            int newId = foodDAO.insertFoodItem(food);
            response.sendRedirect(ctx + "/admin/foods?" + (newId > 0 ? "msg=added" : "err=save"));
        }
    }

    /** Parse a decimal price, returning {@code null} if it is not a valid number. */
    private BigDecimal parsePrice(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            return new BigDecimal(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /** Keep the edit form open on validation errors during an update. */
    private String editSuffix(int id) {
        return id > 0 ? "&edit=" + id : "";
    }
}
