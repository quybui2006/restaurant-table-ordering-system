package constant;

/**
 * SessionConst - Central place for HTTP session attribute keys and the role
 * name values used throughout the QDQ application.
 *
 * Keeping these as constants avoids "magic strings" scattered across servlets,
 * filters and JSPs, and keeps them consistent with the role_name values seeded
 * in the database (see QDQ_Database.sql: Role table).
 */
public final class SessionConst {

    // ---- Session attribute keys ------------------------------------------
    /** The logged-in {@link model.Account} object. */
    public static final String ACCOUNT = "account";

    /** The logged-in user's role name (e.g. "Admin", "Staff"). */
    public static final String ROLE = "role";

    // ---- Role name values (must match Role.role_name in the database) ----
    public static final String ROLE_ADMIN = "Admin";
    public static final String ROLE_STAFF = "Staff";

    // Utility class: prevent instantiation.
    private SessionConst() {
    }
}
