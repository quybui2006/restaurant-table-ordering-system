package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBContext - Central database connection layer for the QDQ project.
 *
 * Every DAO in the project obtains its {@link java.sql.Connection} from here,
 * so the connection details live in exactly one place.
 *
 * Technology: Microsoft SQL Server + Microsoft JDBC Driver (mssql-jdbc.jar).
 * The driver jar must be added to the project's lib / classpath.
 */
public class DBContext {

    // =========================================================================
    // Connection configuration
    // -------------------------------------------------------------------------
    // These are PLACEHOLDERS. Replace them with your own values (ideally read
    // from a config file / environment variable in a real deployment).
    // Do NOT commit real credentials to source control.
    // =========================================================================
    private static final String SERVER_NAME   = "SERVER_NAME";    // e.g. localhost
    private static final String PORT          = "PORT";           // e.g. 1433
    private static final String DATABASE_NAME = "DATABASE_NAME";  // e.g. QDQ
    private static final String USERNAME      = "USERNAME";       // e.g. sa
    private static final String PASSWORD      = "PASSWORD";       // your SQL login password

    // Fully-qualified class name of the Microsoft SQL Server JDBC driver.
    private static final String DRIVER_CLASS =
            "com.microsoft.sqlserver.jdbc.SQLServerDriver";

    // JDBC connection URL following the SQL Server format:
    //   jdbc:sqlserver://<server>:<port>;databaseName=<db>;...
    // "encrypt=true;trustServerCertificate=true" avoids the SSL handshake
    // error common on local/dev SQL Server instances.
    private static final String CONNECTION_URL =
            "jdbc:sqlserver://" + SERVER_NAME + ":" + PORT
            + ";databaseName=" + DATABASE_NAME
            + ";encrypt=true;trustServerCertificate=true";

    // =========================================================================
    // Driver loading
    // -------------------------------------------------------------------------
    // Load the JDBC driver ONCE when the class is first used. Modern JDBC
    // drivers auto-register, but calling Class.forName keeps this explicit and
    // fails fast with a clear message if the jar is missing from the classpath.
    // =========================================================================
    static {
        try {
            Class.forName(DRIVER_CLASS);
        } catch (ClassNotFoundException e) {
            // The mssql-jdbc jar is not on the classpath.
            throw new ExceptionInInitializerError(
                    "SQL Server JDBC driver not found. "
                    + "Add mssql-jdbc.jar to the project libraries. " + e.getMessage());
        }
    }

    // Utility class: prevent instantiation.
    private DBContext() {
    }

    // =========================================================================
    // Connection factory
    // -------------------------------------------------------------------------
    // Returns a brand-new java.sql.Connection. The CALLER (each DAO) is
    // responsible for closing the connection when finished, preferably with a
    // try-with-resources block.
    // =========================================================================
    /**
     * Open and return a new database connection.
     *
     * @return an open {@link java.sql.Connection} to the QDQ database
     * @throws SQLException if the connection cannot be established
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(CONNECTION_URL, USERNAME, PASSWORD);
    }
}
