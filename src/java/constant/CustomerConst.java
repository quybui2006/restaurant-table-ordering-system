package constant;

/**
 * CustomerConst - session attribute keys and fixed values used by the public
 * (no-login) Customer Ordering module.
 *
 * Kept separate from {@link SessionConst} (which holds Staff/Admin auth keys)
 * so the customer flow has no dependency on the authenticated area.
 */
public final class CustomerConst {

    // ---- Session attribute keys ------------------------------------------
    /** The {@link model.RestaurantTable} the customer entered via QR code. */
    public static final String TABLE = "customerTable";

    /** The customer's session-based {@link cart.Cart}. */
    public static final String CART = "cart";

    // ---- AssistanceRequest.request_type values (match CK_Request_Type) ----
    public static final String REQ_CALL_STAFF = "CallStaff";
    public static final String REQ_REQUEST_BILL = "RequestBill";

    // Utility class: prevent instantiation.
    private CustomerConst() {
    }
}
