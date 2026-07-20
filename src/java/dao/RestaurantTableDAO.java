package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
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
     * Insert a new restaurant table. table_id is an identity column, so it is
     * not supplied here; the database-generated key is returned. table_number
     * and qr_code must be unique (UQ_Table_Number / UQ_Table_QR) and capacity
     * must be > 0 (CK_Table_Capacity).
     *
     * @param table the table to insert (table_number, capacity, qr_code and
     *              status must be set)
     * @return the generated table_id, or -1 if the insert failed
     */
    public int insertTable(RestaurantTable table) {
        String sql = "INSERT INTO RestaurantTable (table_number, capacity, qr_code, status) "
                + "VALUES (?, ?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, table.getTableNumber());
            ps.setInt(2, table.getCapacity());
            ps.setString(3, table.getQrCode());
            ps.setString(4, table.getStatus());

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
     * Update all editable fields of a table (table_number, capacity, qr_code,
     * status). table_id is not changed. Unique/check constraints still apply.
     *
     * @param table the table carrying the target table_id and new values
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateTable(RestaurantTable table) {
        String sql = "UPDATE RestaurantTable SET table_number = ?, capacity = ?, "
                + "qr_code = ?, status = ? WHERE table_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, table.getTableNumber());
            ps.setInt(2, table.getCapacity());
            ps.setString(3, table.getQrCode());
            ps.setString(4, table.getStatus());
            ps.setInt(5, table.getTableId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Delete a table by its primary key.
     * Note: will fail if the table is still referenced by an Orders or
     * AssistanceRequest row (foreign keys).
     *
     * @param tableId the table_id to delete
     * @return {@code true} if a row was deleted, {@code false} otherwise
     */
    public boolean deleteTable(int tableId) {
        String sql = "DELETE FROM RestaurantTable WHERE table_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, tableId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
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

    /**
     * {@link #updateTableStatus(int, String)} using a caller-managed connection,
     * so freeing/occupying a table can take part in the same transaction as the
     * order it belongs to (see SubmitOrderServlet). The caller owns the
     * connection; SQLException is allowed to propagate so it can roll back.
     */
    public boolean updateTableStatus(Connection conn, int tableId, String status) throws SQLException {
        String sql = "UPDATE RestaurantTable SET status = ? WHERE table_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, tableId);
            return ps.executeUpdate() > 0;
        }
    }
}
