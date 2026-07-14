package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Role;

/**
 * RoleDAO - Data Access Object for the Role table.
 *
 * Table    : Role
 * Columns  : role_id (PK, identity), role_name (unique)
 *
 * Only handles database access for the Role entity. No business logic here.
 */
public class RoleDAO {

    /**
     * Get all roles ordered by role_id.
     *
     * @return a list of {@link Role} (empty list if none found, never null)
     */
    public List<Role> getAllRoles() {
        List<Role> roles = new ArrayList<>();
        String sql = "SELECT role_id, role_name FROM Role ORDER BY role_id";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                roles.add(new Role(
                        rs.getInt("role_id"),
                        rs.getString("role_name")));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return roles;
    }

    /**
     * Get a single role by its primary key.
     *
     * @param roleId the role_id to look up
     * @return the matching {@link Role}, or {@code null} if not found
     */
    public Role getRoleById(int roleId) {
        String sql = "SELECT role_id, role_name FROM Role WHERE role_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, roleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Role(
                            rs.getInt("role_id"),
                            rs.getString("role_name"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Insert a new role. role_id is an identity column, so only role_name is
     * supplied; the database-generated key is returned.
     *
     * @param role the role to insert (role_name must be set)
     * @return the generated role_id, or -1 if the insert failed
     */
    public int insertRole(Role role) {
        String sql = "INSERT INTO Role (role_name) VALUES (?)";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, role.getRoleName());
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
     * Update the role_name of an existing role.
     *
     * @param role the role carrying the target role_id and the new role_name
     * @return {@code true} if a row was updated, {@code false} otherwise
     */
    public boolean updateRole(Role role) {
        String sql = "UPDATE Role SET role_name = ? WHERE role_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, role.getRoleName());
            ps.setInt(2, role.getRoleId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Delete a role by its primary key.
     * Note: will fail if the role is still referenced by an Account (FK).
     *
     * @param roleId the role_id to delete
     * @return {@code true} if a row was deleted, {@code false} otherwise
     */
    public boolean deleteRole(int roleId) {
        String sql = "DELETE FROM Role WHERE role_id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, roleId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
