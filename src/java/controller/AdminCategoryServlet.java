package controller;

import dao.CategoryDAO;
import dao.FoodItemDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Category;

/**
 * AdminCategoryServlet - Category management (list / add / edit / delete).
 *
 * URL: /admin/categories
 *   GET                       : list all categories (optional ?edit={id} to
 *                               pre-fill the form for editing).
 *   POST action=save (id=0)   : add a new category.
 *   POST action=save (id>0)   : update an existing category.
 *   POST action=delete        : delete a category.
 *
 * Validation:
 *   - category name is required and must be unique (case-insensitive).
 *   - a category still referenced by any food item cannot be deleted.
 *
 * Uses Post/Redirect/Get: outcomes are carried back as ?msg / ?err flags.
 * Protected by AuthFilter (Admin role).
 */
@WebServlet(name = "AdminCategoryServlet", urlPatterns = {"/admin/categories"})
public class AdminCategoryServlet extends AdminBaseServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final FoodItemDAO foodDAO = new FoodItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("categories", categoryDAO.getAllCategories());

        int editId = parseInt(request.getParameter("edit"), -1);
        if (editId > 0) {
            request.setAttribute("editCategory", categoryDAO.getCategoryById(editId));
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/categories.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String ctx = request.getContextPath();
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            int id = parseInt(request.getParameter("id"), -1);
            // Block deletion while food items still reference this category.
            if (!foodDAO.getFoodByCategory(id).isEmpty()) {
                response.sendRedirect(ctx + "/admin/categories?err=inuse");
                return;
            }
            boolean ok = categoryDAO.deleteCategory(id);
            response.sendRedirect(ctx + "/admin/categories?" + (ok ? "msg=deleted" : "err=delete"));
            return;
        }

        // action=save (add when id<=0, update when id>0)
        int id = parseInt(request.getParameter("id"), 0);
        String name = trim(request.getParameter("categoryName"));
        String description = trim(request.getParameter("description"));
        boolean active = request.getParameter("isActive") != null;

        if (name == null || name.isEmpty()) {
            response.sendRedirect(ctx + "/admin/categories?err=name" + editSuffix(id));
            return;
        }
        if (isDuplicateName(name, id)) {
            response.sendRedirect(ctx + "/admin/categories?err=dup" + editSuffix(id));
            return;
        }

        Category category = new Category(id, name, description, active);
        if (id > 0) {
            boolean ok = categoryDAO.updateCategory(category);
            response.sendRedirect(ctx + "/admin/categories?" + (ok ? "msg=updated" : "err=save"));
        } else {
            int newId = categoryDAO.insertCategory(category);
            response.sendRedirect(ctx + "/admin/categories?" + (newId > 0 ? "msg=added" : "err=save"));
        }
    }

    /** True if another category (different id) already uses this name. */
    private boolean isDuplicateName(String name, int selfId) {
        for (Category c : categoryDAO.getAllCategories()) {
            if (c.getCategoryId() != selfId
                    && c.getCategoryName().equalsIgnoreCase(name)) {
                return true;
            }
        }
        return false;
    }

    /** Keep the edit form open on validation errors during an update. */
    private String editSuffix(int id) {
        return id > 0 ? "&edit=" + id : "";
    }
}
