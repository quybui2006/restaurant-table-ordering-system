package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.AssistanceRequest;

/**
 * AssistanceRequestDAO - Data Access Object for the AssistanceRequest table.
 *
 * Table    : AssistanceRequest
 * Columns  : request_id (PK, identity), table_id (FK -> RestaurantTable),
 *            request_type ('CallStaff' | 'RequestBill'), status ('Pending' |
 *            'Handled'), handled_by (FK -> Account, nullable), created_at,
 *            handled_at (nullable)
 *
 * Only handles database access for the AssistanceRequest entity. No business logic here.
 */
public class AssistanceRequestDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "request_id, table_id, request_type, status, handled_by, created_at, handled_at";

    /**
     * Map the current row of a ResultSet to an AssistanceRequest object.
     * handled_by is nullable, so wasNull() is used to preserve a real null.
     * The ResultSet must already be positioned on a valid row.
     */
    private AssistanceRequest mapRow(ResultSet rs) throws SQLException {
        int handledByValue = rs.getInt("handled_by");
        Integer handledBy = rs.wasNull() ? null : handledByValue;

        return new AssistanceRequest(
                rs.getInt("request_id"),
                rs.getInt("table_id"),
                rs.getString("request_type"),
                rs.getString("status"),
                handledBy,
                rs.getTimestamp("created_at"),
                rs.getTimestamp("handled_at"));
    }

    /**
     * Create a new assistance request raised at a table. request_id is identity,
     * status defaults to 'Pending' and created_at has a database default, so
     * none of them are supplied here. handled_by and handled_at stay null until
     * a staff member handles the request.
     *
     * @param request the request to create (table_id and request_type must be set)
     * @return the generated request_id, or -1 if the insert failed
     */
    public int createRequest(AssistanceRequest request) {
        String sql = "INSERT INTO AssistanceRequest (table_id, request_type) VALUES (?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, request.getTableId());
            ps.setString(2, request.getRequestType());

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
     * Get all pending (not yet handled) requests, oldest first, so staff handle
     * them in the order they were raised.
     *
     * @return a list of pending {@link AssistanceRequest} (empty list if none, never null)
     */
    public List<AssistanceRequest> getPendingRequests() {
        List<AssistanceRequest> requests = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM AssistanceRequest WHERE status = 'Pending' ORDER BY created_at ASC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                requests.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return requests;
    }

    /**
     * Update the status of a request and record who handled it. When the status
     * is set to 'Handled', handled_at is stamped with the current time; for any
     * other status handled_at is cleared.
     *
     * @param requestId the request_id to update
     * @param status    the new status ('Pending' or 'Handled')
     * @param handledBy the account_id of the staff who handled it, or {@code null}
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateRequestStatus(int requestId, String status, Integer handledBy) {
        // handled_at is stamped only when the request becomes 'Handled'.
        String sql = "UPDATE AssistanceRequest SET status = ?, handled_by = ?, "
                + "handled_at = CASE WHEN ? = 'Handled' THEN GETDATE() ELSE NULL END "
                + "WHERE request_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, status);
            // handled_by is nullable: bind SQL NULL when no staff is provided.
            if (handledBy == null) {
                ps.setNull(2, Types.INTEGER);
            } else {
                ps.setInt(2, handledBy);
            }
            ps.setString(3, status);
            ps.setInt(4, requestId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Get all requests raised at a specific table, newest first.
     *
     * @param tableId the table_id whose requests are requested
     * @return a list of {@link AssistanceRequest} (empty list if none, never null)
     */
    public List<AssistanceRequest> getRequestsByTable(int tableId) {
        List<AssistanceRequest> requests = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM AssistanceRequest WHERE table_id = ? ORDER BY created_at DESC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, tableId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    requests.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return requests;
    }
}
