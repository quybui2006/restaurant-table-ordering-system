package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.RestaurantTable;

/**
 * RestaurantTableDAO - Data Access Object for the RestaurantTable table.
 *
 * Table    : RestaurantTable
 * Columns  : table_id (PK, identity), table_number (unique), capacity,
 *            qr_code (unique), status
 *
 * Only handles database access for the RestaurantTable entity. No business logic here.
 */
public class RestaurantTableDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "table_id, table_number, capacity, qr_code, status";

    /**
     * Map the current row of a ResultSet to a RestaurantTable object.
     * The ResultSet must already be positioned on a valid row.
     */
    private RestaurantTable mapRow(ResultSet rs) throws SQLException {
        return new RestaurantTable(
                rs.getInt("table_id"),
                rs.getString("table_number"),
                rs.getInt("capacity"),
                rs.getString("qr_code"),
                rs.getString("status"));
    }

    /**
     * Get all restaurant tables ordered by table_id.
     *
     * @return a list of {@link RestaurantTable} (empty list if none found, never null)
     */
    public List<RestaurantTable> getAllTables() {
        List<RestaurantTable> tables = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + " FROM RestaurantTable ORDER BY table_id";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                tables.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tables;
    }

    /**
     * Get a single table by its primary key.
     *
     * @param tableId the table_id to look up
     * @return the matching {@link RestaurantTable}, or {@code null} if not found
     */
    public RestaurantTable getTableById(int tableId) {
        String sql = "SELECT " + COLUMNS + " FROM RestaurantTable WHERE table_id = ?";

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
     * Get a single table by its QR code. This is the entry point used when a
     * customer scans the QR code to identify their table.
     *
     * @param qrCode the qr_code to look up
     * @return the matching {@link RestaurantTable}, or {@code null} if not found
     */
    public RestaurantTable getTableByQRCode(String qrCode) {
        String sql = "SELECT " + COLUMNS + " FROM RestaurantTable WHERE qr_code = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, qrCode);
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
     * Update only the status of a table (Available / Occupied / Cleaning).
     * The value must satisfy the CK_Table_Status check constraint in the database.
     *
     * @param tableId the table_id to update
     * @param status  the new status value
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateTableStatus(int tableId, String status) {
        String sql = "UPDATE RestaurantTable SET status = ? WHERE table_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, tableId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
