package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.OrderDetail;

/**
 * OrderDetailDAO - Data Access Object for the OrderDetail table.
 *
 * Table    : OrderDetail
 * Columns  : order_detail_id (PK, identity), order_id (FK -> Orders),
 *            food_id (FK -> FoodItem), quantity, unit_price
 *
 * Note: the database has a UNIQUE (order_id, food_id) constraint, so the same
 * food may appear only once per order (quantity is updated instead).
 * unit_price is the price captured AT ORDER TIME (copied from FoodItem).
 *
 * Only handles database access for the OrderDetail entity. No business logic here.
 */
public class OrderDetailDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "order_detail_id, order_id, food_id, quantity, unit_price";

    /**
     * Map the current row of a ResultSet to an OrderDetail object.
     * The ResultSet must already be positioned on a valid row.
     */
    private OrderDetail mapRow(ResultSet rs) throws SQLException {
        return new OrderDetail(
                rs.getInt("order_detail_id"),
                rs.getInt("order_id"),
                rs.getInt("food_id"),
                rs.getInt("quantity"),
                rs.getBigDecimal("unit_price"));
    }

    /**
     * Add a food line to an order. order_detail_id is identity, so it is not
     * supplied here. unit_price should be the food's current price captured by
     * the caller at order time.
     * Note: fails if the (order_id, food_id) pair already exists (unique constraint).
     *
     * @param detail the line to insert (order_id, food_id, quantity, unit_price must be set)
     * @return the generated order_detail_id, or -1 if the insert failed
     */
    public int addFoodToOrder(OrderDetail detail) {
        String sql = "INSERT INTO OrderDetail (order_id, food_id, quantity, unit_price) "
                + "VALUES (?, ?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, detail.getOrderId());
            ps.setInt(2, detail.getFoodId());
            ps.setInt(3, detail.getQuantity());
            ps.setBigDecimal(4, detail.getUnitPrice());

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
     * Update the quantity of an existing order line.
     * The value must satisfy the CK_OrderDetail_Qty check constraint (quantity > 0).
     *
     * @param orderDetailId the order_detail_id to update
     * @param quantity      the new quantity
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateQuantity(int orderDetailId, int quantity) {
        String sql = "UPDATE OrderDetail SET quantity = ? WHERE order_detail_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, quantity);
            ps.setInt(2, orderDetailId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Remove a single food line from an order by its primary key.
     *
     * @param orderDetailId the order_detail_id to remove
     * @return {@code true} if a row was deleted, {@code false} otherwise
     */
    public boolean removeFood(int orderDetailId) {
        String sql = "DELETE FROM OrderDetail WHERE order_detail_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderDetailId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Get all line items for a given order, ordered by order_detail_id.
     *
     * @param orderId the order_id whose lines are requested
     * @return a list of {@link OrderDetail} (empty list if none found, never null)
     */
    public List<OrderDetail> getOrderDetails(int orderId) {
        List<OrderDetail> details = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM OrderDetail WHERE order_id = ? ORDER BY order_detail_id";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    details.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return details;
    }

    // =========================================================================
    // Transaction-aware overloads
    // -------------------------------------------------------------------------
    // These take a caller-managed Connection so the whole "submit order" unit of
    // work (create order + all lines) is one atomic transaction. The caller owns
    // the connection (commit/rollback/close); these methods do not open or close
    // it and let SQLException propagate so the caller can roll back.
    // =========================================================================

    /** {@link #getOrderDetails(int)} using a caller-managed connection. */
    public List<OrderDetail> getOrderDetails(Connection conn, int orderId) throws SQLException {
        List<OrderDetail> details = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM OrderDetail WHERE order_id = ? ORDER BY order_detail_id";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    details.add(mapRow(rs));
                }
            }
        }
        return details;
    }

    /** {@link #addFoodToOrder(OrderDetail)} using a caller-managed connection. */
    public int addFoodToOrder(Connection conn, OrderDetail detail) throws SQLException {
        String sql = "INSERT INTO OrderDetail (order_id, food_id, quantity, unit_price) "
                + "VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, detail.getOrderId());
            ps.setInt(2, detail.getFoodId());
            ps.setInt(3, detail.getQuantity());
            ps.setBigDecimal(4, detail.getUnitPrice());
            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        return keys.getInt(1);
                    }
                }
            }
        }
        return -1;
    }

    /** {@link #updateQuantity(int, int)} using a caller-managed connection. */
    public boolean updateQuantity(Connection conn, int orderDetailId, int quantity) throws SQLException {
        String sql = "UPDATE OrderDetail SET quantity = ? WHERE order_detail_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, orderDetailId);
            return ps.executeUpdate() > 0;
        }
    }
}
