package util;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * OrderStatusFlow - the allowed order-status progression for staff.
 *
 * Linear workflow: Pending -> Preparing -> Ready -> Served -> Completed.
 * Any transition that is not the single defined "next" step is rejected, which
 * is how the Staff module prevents invalid status changes.
 *
 * (Cancelled exists in the database schema but is intentionally not part of this
 * forward-only staff workflow.)
 */
public final class OrderStatusFlow {

    // current status -> the only status it may advance to
    private static final Map<String, String> NEXT = new LinkedHashMap<>();
    static {
        NEXT.put("Pending", "Preparing");
        NEXT.put("Preparing", "Ready");
        NEXT.put("Ready", "Served");
        NEXT.put("Served", "Completed");
    }

    /**
     * @return the next status after {@code current}, or {@code null} if
     *         {@code current} is a terminal status (Completed) or unknown.
     */
    public static String next(String current) {
        return (current == null) ? null : NEXT.get(current);
    }

    /**
     * @return {@code true} if advancing from {@code current} to {@code target}
     *         is exactly the one permitted forward step.
     */
    public static boolean canAdvance(String current, String target) {
        String allowed = next(current);
        return allowed != null && allowed.equals(target);
    }

    private OrderStatusFlow() {
    }
}
