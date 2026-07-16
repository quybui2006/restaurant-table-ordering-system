package controller;

import constant.SessionConst;
import dao.AccountDAO;
import dao.RoleDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;
import model.Account;
import model.Role;

/**
 * AdminStaffServlet - staff/account management (list / add / edit /
 * activate-deactivate).
 *
 * URL: /admin/staff
 *   GET                        : list all accounts + role options
 *                                (optional ?edit={id} to pre-fill the form).
 *   POST action=save (id=0)    : add a new account.
 *   POST action=save (id>0)    : update an existing account (blank password
 *                                keeps the current one).
 *   POST action=toggle         : activate / deactivate an account.
 *
 * Validation:
 *   - username is required and must be unique.
 *   - a new account requires a password; the selected role must exist.
 *
 * Deactivation (not hard deletion) is used because accounts are referenced by
 * Invoice/AssistanceRequest foreign keys. Reflecting the "admin accounts cannot
 * be deleted" and "cannot delete the logged-in admin" rules, an Admin account
 * and the currently logged-in account cannot be deactivated.
 *
 * NOTE (demo project): passwords are stored as PLAINTEXT in password_hash, to
 * match the existing Authentication module's agreed scope.
 *
 * Uses Post/Redirect/Get. Protected by AuthFilter (Admin role).
 */
@WebServlet(name = "AdminStaffServlet", urlPatterns = {"/admin/staff"})
public class AdminStaffServlet extends AdminBaseServlet {

    private final AccountDAO accountDAO = new AccountDAO();
    private final RoleDAO roleDAO = new RoleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("accounts", accountDAO.getAllAccounts());
        request.setAttribute("roles", roleDAO.getAllRoles());

        // role_id -> role_name, so the list can show role names without N lookups.
        Map<Integer, String> roleNames = new LinkedHashMap<>();
        for (Role r : roleDAO.getAllRoles()) {
            roleNames.put(r.getRoleId(), r.getRoleName());
        }
        request.setAttribute("roleNames", roleNames);

        int editId = parseInt(request.getParameter("edit"), -1);
        if (editId > 0) {
            request.setAttribute("editAccount", accountDAO.getAccountById(editId));
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/staff.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String ctx = request.getContextPath();
        String action = request.getParameter("action");

        if ("toggle".equals(action)) {
            handleToggle(request, response);
            return;
        }

        // action=save (add when id<=0, update when id>0)
        int id = parseInt(request.getParameter("id"), 0);
        String username = trim(request.getParameter("username"));
        String password = request.getParameter("password"); // not trimmed: keep as typed
        String fullName = trim(request.getParameter("fullName"));
        int roleId = parseInt(request.getParameter("roleId"), -1);
        boolean active = request.getParameter("isActive") != null;

        if (username == null || username.isEmpty() || fullName == null || fullName.isEmpty()) {
            response.sendRedirect(ctx + "/admin/staff?err=required" + editSuffix(id));
            return;
        }
        if (isDuplicateUsername(username, id)) {
            response.sendRedirect(ctx + "/admin/staff?err=dup" + editSuffix(id));
            return;
        }
        if (roleDAO.getRoleById(roleId) == null) {
            response.sendRedirect(ctx + "/admin/staff?err=role" + editSuffix(id));
            return;
        }

        if (id > 0) {
            Account existing = accountDAO.getAccountById(id);
            if (existing == null) {
                response.sendRedirect(ctx + "/admin/staff?err=save");
                return;
            }
            // Blank password on edit means "keep the current password".
            String pwd = (password == null || password.isEmpty())
                    ? existing.getPasswordHash() : password;
            Account acc = new Account(id, username, pwd, fullName, roleId, active,
                    existing.getCreatedAt());
            boolean ok = accountDAO.updateAccount(acc);
            response.sendRedirect(ctx + "/admin/staff?" + (ok ? "msg=updated" : "err=save"));
        } else {
            if (password == null || password.isEmpty()) {
                response.sendRedirect(ctx + "/admin/staff?err=password");
                return;
            }
            Account acc = new Account(0, username, password, fullName, roleId, active, null);
            int newId = accountDAO.insertAccount(acc);
            response.sendRedirect(ctx + "/admin/staff?" + (newId > 0 ? "msg=added" : "err=save"));
        }
    }

    /** Activate or deactivate an account, honouring the protection rules. */
    private void handleToggle(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String ctx = request.getContextPath();
        int id = parseInt(request.getParameter("id"), -1);
        Account target = (id > 0) ? accountDAO.getAccountById(id) : null;
        if (target == null) {
            response.sendRedirect(ctx + "/admin/staff?err=save");
            return;
        }

        // When turning an account OFF, apply the protection rules.
        if (target.isActive()) {
            Account me = getAccount(request);
            if (me != null && me.getAccountId() == target.getAccountId()) {
                response.sendRedirect(ctx + "/admin/staff?err=self");
                return;
            }
            Role role = roleDAO.getRoleById(target.getRoleId());
            if (role != null && SessionConst.ROLE_ADMIN.equals(role.getRoleName())) {
                response.sendRedirect(ctx + "/admin/staff?err=admin");
                return;
            }
        }

        target.setActive(!target.isActive());
        boolean ok = accountDAO.updateAccount(target);
        response.sendRedirect(ctx + "/admin/staff?" + (ok ? "msg=toggled" : "err=save"));
    }

    /** True if another account (different id) already uses this username. */
    private boolean isDuplicateUsername(String username, int selfId) {
        for (Account a : accountDAO.getAllAccounts()) {
            if (a.getAccountId() != selfId
                    && a.getUsername().equalsIgnoreCase(username)) {
                return true;
            }
        }
        return false;
    }

    /** Keep the edit form open on validation errors during an update. */
    private String editSuffix(int id) {
        return id > 0 ? "&edit=" + id : "";
    }
}
