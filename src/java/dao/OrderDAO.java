package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Orders;

/**
 * OrderDAO - Data Access Object for the Orders table.
 *
 * Table    : Orders
 * Columns  : order_id (PK, identity), table_id (FK -> RestaurantTable), status,
 *            note, created_at, updated_at
 *
 * Business rule (enforced in the database by a filtered unique index): a table
 * may have at most ONE active order at a time. "Active" means the status is
 * Pending, Preparing, Ready or Served (i.e. not Completed or Cancelled).
 *
 * Only handles database access for the Orders entity. No business logic here.
 */
public class OrderDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "order_id, table_id, status, note, created_at, updated_at";

    // Statuses that count as "active" (not yet closed).
    private static final String ACTIVE_STATUSES =
            "('Pending','Preparing','Ready','Served')";

    /**
     * Map the current row of a ResultSet to an Orders object.
     * The ResultSet must already be positioned on a valid row.
     */
    private Orders mapRow(ResultSet rs) throws SQLException {
        return new Orders(
                rs.getInt("order_id"),
                rs.getInt("table_id"),
                rs.getString("status"),
                rs.getString("note"),
                rs.getTimestamp("created_at"),
                rs.getTimestamp("updated_at"));
    }

    /**
     * Create a new order for a table. order_id is identity and created_at /
     * updated_at have database defaults, so none of them are supplied here.
     * The status is left to its database default ('Pending') unless provided.
     *
     * @param order the order to create (table_id must be set; status and note optional)
     * @return the generated order_id, or -1 if the insert failed
     */
    public int createOrder(Orders order) {
        String sql = "INSERT INTO Orders (table_id, status, note) VALUES (?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, order.getTableId());
            // Fall back to the database default 'Pending' if no status was set.
            ps.setString(2, order.getStatus() != null ? order.getStatus() : "Pending");
            ps.setString(3, order.getNote());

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
     * Get a single order by its primary key.
     *
     * @param orderId the order_id to look up
     * @return the matching {@link Orders}, or {@code null} if not found
     */
    public Orders getOrderById(int orderId) {
        String sql = "SELECT " + COLUMNS + " FROM Orders WHERE order_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);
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
     * Get all orders, newest first. Used by the Admin module to count orders by
     * date (today's orders) and by status (pending / completed) for the
     * dashboard and sales statistics. There is no single-status or by-date order
     * reader, so callers filter the returned list in Java.
     *
     * @return a list of {@link Orders} (empty list if none found, never null)
     */
    public List<Orders> getAllOrders() {
        List<Orders> orders = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + " FROM Orders ORDER BY order_id DESC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                orders.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return orders;
    }

    /**
     * Get the current ACTIVE order for a table, if any. Because the database
     * allows at most one active order per table, this returns a single object.
     *
     * @param tableId the table_id to look up
     * @return the active {@link Orders} for the table, or {@code null} if none is active
     */
    public Orders getActiveOrderByTable(int tableId) {
        String sql = "SELECT " + COLUMNS
                + " FROM Orders WHERE table_id = ? AND status IN " + ACTIVE_STATUSES;

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, tableId);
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
     * Update the status of an order (Pending -> Preparing -> Ready -> Served ->
     * Completed, or Cancelled). Also refreshes updated_at to the current time.
     * The value must satisfy the CK_Order_Status check constraint.
     *
     * @param orderId the order_id to update
     * @param status  the new status value
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateOrderStatus(int orderId, String status) {
        String sql = "UPDATE Orders SET status = ?, updated_at = GETDATE() WHERE order_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Close an order by marking it 'Completed' and refreshing updated_at.
     * Typically called after the customer has paid so the table can be freed.
     *
     * @param orderId the order_id to close
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean closeOrder(int orderId) {
        String sql = "UPDATE Orders SET status = 'Completed', updated_at = GETDATE() "
                + "WHERE order_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Transaction-aware overloads
    // -------------------------------------------------------------------------
    // These take a Connection supplied by the caller so several DAO operations
    // can share ONE transaction (see SubmitOrderServlet). The caller owns the
    // connection: it sets autoCommit(false), commits/rolls back and closes it.
    // These methods therefore do NOT open or close the connection themselves and
    // let SQLException propagate so the caller can roll back.
    // =========================================================================

    /** {@link #getActiveOrderByTable(int)} using a caller-managed connection. */
    public Orders getActiveOrderByTable(Connection conn, int tableId) throws SQLException {
        String sql = "SELECT " + COLUMNS
                + " FROM Orders WHERE table_id = ? AND status IN " + ACTIVE_STATUSES;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tableId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /** {@link #createOrder(Orders)} using a caller-managed connection. */
    public int createOrder(Connection conn, Orders order) throws SQLException {
        String sql = "INSERT INTO Orders (table_id, status, note) VALUES (?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, order.getTableId());
            ps.setString(2, order.getStatus() != null ? order.getStatus() : "Pending");
            ps.setString(3, order.getNote());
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
}
