package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Category;

/**
 * CategoryDAO - Data Access Object for the Category table.
 *
 * Table    : Category
 * Columns  : category_id (PK, identity), category_name (unique),
 *            description, is_active
 *
 * Only handles database access for the Category entity. No business logic here.
 */
public class CategoryDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "category_id, category_name, description, is_active";

    /**
     * Map the current row of a ResultSet to a Category object.
     * The ResultSet must already be positioned on a valid row.
     */
    private Category mapRow(ResultSet rs) throws SQLException {
        return new Category(
                rs.getInt("category_id"),
                rs.getString("category_name"),
                rs.getString("description"),
                rs.getBoolean("is_active"));
    }

    /**
     * Get all categories ordered by category_id.
     *
     * @return a list of {@link Category} (empty list if none found, never null)
     */
    public List<Category> getAllCategories() {
        List<Category> categories = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + " FROM Category ORDER BY category_id";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                categories.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return categories;
    }

    /**
     * Get a single category by its primary key.
     *
     * @param categoryId the category_id to look up
     * @return the matching {@link Category}, or {@code null} if not found
     */
    public Category getCategoryById(int categoryId) {
        String sql = "SELECT " + COLUMNS + " FROM Category WHERE category_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Insert a new category. category_id is an identity column, so it is not
     * supplied here; the database-generated key is returned.
     *
     * @param category the category to insert (category_name and is_active must be set)
     * @return the generated category_id, or -1 if the insert failed
     */
    public int insertCategory(Category category) {
        String sql = "INSERT INTO Category (category_name, description, is_active) "
                + "VALUES (?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, category.getCategoryName());
            ps.setString(2, category.getDescription());
            ps.setBoolean(3, category.isActive());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        return keys.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    /**
     * Update an existing category's editable fields (category_name, description,
     * is_active). category_id is not changed.
     *
     * @param category the category carrying the target category_id and new values
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateCategory(Category category) {
        String sql = "UPDATE Category SET category_name = ?, description = ?, is_active = ? "
                + "WHERE category_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, category.getCategoryName());
            ps.setString(2, category.getDescription());
            ps.setBoolean(3, category.isActive());
            ps.setInt(4, category.getCategoryId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Delete a category by its primary key.
     * Note: will fail if the category is still referenced by a FoodItem (FK).
     *
     * @param categoryId the category_id to delete
     * @return {@code true} if a row was deleted, {@code false} otherwise
     */
    public boolean deleteCategory(int categoryId) {
        String sql = "DELETE FROM Category WHERE category_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, categoryId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
