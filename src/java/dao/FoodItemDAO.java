package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.FoodItem;

/**
 * FoodItemDAO - Data Access Object for the FoodItem table.
 *
 * Table    : FoodItem
 * Columns  : food_id (PK, identity), category_id (FK -> Category), food_name,
 *            description, price, image_url, is_available
 *
 * Only handles database access for the FoodItem entity. No business logic here.
 */
public class FoodItemDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "food_id, category_id, food_name, description, price, image_url, is_available";

    /**
     * Map the current row of a ResultSet to a FoodItem object.
     * The ResultSet must already be positioned on a valid row.
     */
    private FoodItem mapRow(ResultSet rs) throws SQLException {
        return new FoodItem(
                rs.getInt("food_id"),
                rs.getInt("category_id"),
                rs.getString("food_name"),
                rs.getString("description"),
                rs.getBigDecimal("price"),
                rs.getString("image_url"),
                rs.getBoolean("is_available"));
    }

    /**
     * Get all food items ordered by food_id.
     *
     * @return a list of {@link FoodItem} (empty list if none found, never null)
     */
    public List<FoodItem> getAllFoodItems() {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + " FROM FoodItem ORDER BY food_id";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                items.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }

    /**
     * Get a single food item by its primary key.
     *
     * @param foodId the food_id to look up
     * @return the matching {@link FoodItem}, or {@code null} if not found
     */
    public FoodItem getFoodById(int foodId) {
        String sql = "SELECT " + COLUMNS + " FROM FoodItem WHERE food_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, foodId);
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
     * Get all food items belonging to a given category, ordered by food_name.
     * Used when a customer browses the menu by category.
     *
     * @param categoryId the category_id to filter by
     * @return a list of {@link FoodItem} (empty list if none found, never null)
     */
    public List<FoodItem> getFoodByCategory(int categoryId) {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM FoodItem WHERE category_id = ? ORDER BY food_name";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    items.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }

    /**
     * Search food items whose name contains the given keyword (case-insensitive
     * per the database collation). The keyword is safely parameterized to avoid
     * SQL injection.
     *
     * @param keyword the text to search for within food_name
     * @return a list of matching {@link FoodItem} (empty list if none found, never null)
     */
    public List<FoodItem> searchFoodByName(String keyword) {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM FoodItem WHERE food_name LIKE ? ORDER BY food_name";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            // Wildcards are added to the VALUE, not the SQL, so the input stays parameterized.
            ps.setString(1, "%" + keyword + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    items.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }

    /**
     * Insert a new food item. food_id is an identity column, so it is not
     * supplied here; the database-generated key is returned.
     *
     * @param food the food item to insert (category_id, food_name, price and
     *             is_available must be set)
     * @return the generated food_id, or -1 if the insert failed
     */
    public int insertFoodItem(FoodItem food) {
        String sql = "INSERT INTO FoodItem "
                + "(category_id, food_name, description, price, image_url, is_available) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, food.getCategoryId());
            ps.setString(2, food.getFoodName());
            ps.setString(3, food.getDescription());
            ps.setBigDecimal(4, food.getPrice());
            ps.setString(5, food.getImageUrl());
            ps.setBoolean(6, food.isAvailable());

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
     * Update an existing food item's editable fields. food_id is not changed.
     *
     * @param food the food item carrying the target food_id and new values
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateFoodItem(FoodItem food) {
        String sql = "UPDATE FoodItem SET category_id = ?, food_name = ?, description = ?, "
                + "price = ?, image_url = ?, is_available = ? WHERE food_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, food.getCategoryId());
            ps.setString(2, food.getFoodName());
            ps.setString(3, food.getDescription());
            ps.setBigDecimal(4, food.getPrice());
            ps.setString(5, food.getImageUrl());
            ps.setBoolean(6, food.isAvailable());
            ps.setInt(7, food.getFoodId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Delete a food item by its primary key.
     * Note: will fail if the food item is still referenced by an OrderDetail (FK).
     *
     * @param foodId the food_id to delete
     * @return {@code true} if a row was deleted, {@code false} otherwise
     */
    public boolean deleteFoodItem(int foodId) {
        String sql = "DELETE FROM FoodItem WHERE food_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, foodId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
