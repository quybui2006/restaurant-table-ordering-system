package dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Invoice;

/**
 * InvoiceDAO - Data Access Object for the Invoice table.
 *
 * Table    : Invoice
 * Columns  : invoice_id (PK, identity), order_id (FK -> Orders, unique),
 *            account_id (FK -> Account, the staff who generated the bill),
 *            payment_method, created_at
 *
 * Note: the database has a UNIQUE (order_id) constraint, so an order can have
 * at most one invoice. No total is stored; totals are computed from OrderDetail.
 *
 * Only handles database access for the Invoice entity. No business logic here.
 */
public class InvoiceDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "invoice_id, order_id, account_id, payment_method, created_at";

    /**
     * Map the current row of a ResultSet to an Invoice object.
     * The ResultSet must already be positioned on a valid row.
     */
    private Invoice mapRow(ResultSet rs) throws SQLException {
        return new Invoice(
                rs.getInt("invoice_id"),
                rs.getInt("order_id"),
                rs.getInt("account_id"),
                rs.getString("payment_method"),
                rs.getTimestamp("created_at"));
    }

    /**
     * Create an invoice for an order. invoice_id is identity and created_at has
     * a database default, so neither is supplied here.
     * Note: fails if the order already has an invoice (unique constraint on order_id).
     *
     * @param invoice the invoice to create (order_id, account_id and
     *                payment_method must be set)
     * @return the generated invoice_id, or -1 if the insert failed
     */
    public int createInvoice(Invoice invoice) {
        String sql = "INSERT INTO Invoice (order_id, account_id, payment_method) "
                + "VALUES (?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, invoice.getOrderId());
            ps.setInt(2, invoice.getAccountId());
            ps.setString(3, invoice.getPaymentMethod());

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
     * Get a single invoice by its primary key.
     *
     * @param invoiceId the invoice_id to look up
     * @return the matching {@link Invoice}, or {@code null} if not found
     */
    public Invoice getInvoiceById(int invoiceId) {
        String sql = "SELECT " + COLUMNS + " FROM Invoice WHERE invoice_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, invoiceId);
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
     * Get all invoices, newest first.
     *
     * @return a list of {@link Invoice} (empty list if none found, never null)
     */
    public List<Invoice> getInvoices() {
        List<Invoice> invoices = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + " FROM Invoice ORDER BY created_at DESC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                invoices.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return invoices;
    }

    /**
     * Get all invoices created on a specific calendar date. Only the date part
     * of created_at is compared, so the time of day is ignored.
     *
     * @param date the calendar date to filter by
     * @return a list of {@link Invoice} (empty list if none found, never null)
     */
    public List<Invoice> getInvoicesByDate(Date date) {
        List<Invoice> invoices = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM Invoice WHERE CAST(created_at AS DATE) = ? ORDER BY created_at DESC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setDate(1, date);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    invoices.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return invoices;
    }
}
