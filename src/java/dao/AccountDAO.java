package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Account;

/**
 * AccountDAO - Data Access Object for the Account table.
 *
 * Table    : Account
 * Columns  : account_id (PK, identity), username (unique), password_hash,
 *            full_name, role_id (FK -> Role), is_active, created_at
 *
 * Only handles database access for the Account entity. No business logic here.
 */
public class AccountDAO {

    // Reused column list so every read selects exactly the same fields.
    private static final String COLUMNS =
            "account_id, username, password_hash, full_name, role_id, is_active, created_at";

    /**
     * Map the current row of a ResultSet to an Account object.
     * The ResultSet must already be positioned on a valid row.
     */
    private Account mapRow(ResultSet rs) throws SQLException {
        return new Account(
                rs.getInt("account_id"),
                rs.getString("username"),
                rs.getString("password_hash"),
                rs.getString("full_name"),
                rs.getInt("role_id"),
                rs.getBoolean("is_active"),
                rs.getTimestamp("created_at"));
    }

    /**
     * Authenticate a user by username and password hash.
     * The caller is responsible for hashing the raw password before calling this.
     *
     * @param username     the login username
     * @param passwordHash the hashed password to match against password_hash
     * @return the matching {@link Account}, or {@code null} if credentials are invalid
     */
    public Account login(String username, String passwordHash) {
        String sql = "SELECT " + COLUMNS
                + " FROM Account WHERE username = ? AND password_hash = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username);
            ps.setString(2, passwordHash);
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
     * Get a single account by its primary key.
     *
     * @param accountId the account_id to look up
     * @return the matching {@link Account}, or {@code null} if not found
     */
    public Account getAccountById(int accountId) {
        String sql = "SELECT " + COLUMNS + " FROM Account WHERE account_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, accountId);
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
     * Get all accounts ordered by account_id.
     *
     * @return a list of {@link Account} (empty list if none found, never null)
     */
    public List<Account> getAllAccounts() {
        List<Account> accounts = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + " FROM Account ORDER BY account_id";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                accounts.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return accounts;
    }

    /**
     * Insert a new account. account_id is identity and created_at has a database
     * default, so neither is supplied here.
     *
     * @param account the account to insert (username, password_hash, full_name,
     *                role_id and is_active must be set)
     * @return the generated account_id, or -1 if the insert failed
     */
    public int insertAccount(Account account) {
        String sql = "INSERT INTO Account (username, password_hash, full_name, role_id, is_active) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, account.getUsername());
            ps.setString(2, account.getPasswordHash());
            ps.setString(3, account.getFullName());
            ps.setInt(4, account.getRoleId());
            ps.setBoolean(5, account.isActive());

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
     * Update an existing account's editable fields (username, password_hash,
     * full_name, role_id, is_active). account_id and created_at are not changed.
     *
     * @param account the account carrying the target account_id and new values
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateAccount(Account account) {
        String sql = "UPDATE Account SET username = ?, password_hash = ?, full_name = ?, "
                + "role_id = ?, is_active = ? WHERE account_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, account.getUsername());
            ps.setString(2, account.getPasswordHash());
            ps.setString(3, account.getFullName());
            ps.setInt(4, account.getRoleId());
            ps.setBoolean(5, account.isActive());
            ps.setInt(6, account.getAccountId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Delete an account by its primary key.
     * Note: will fail if the account is still referenced by an Invoice or an
     * AssistanceRequest (foreign keys).
     *
     * @param accountId the account_id to delete
     * @return {@code true} if a row was deleted, {@code false} otherwise
     */
    public boolean deleteAccount(int accountId) {
        String sql = "DELETE FROM Account WHERE account_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, accountId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
