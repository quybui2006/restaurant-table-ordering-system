package viewmodel;

/**
 * NameQtyView - a read-only display row pairing a name with a quantity.
 *
 * Used by the Admin statistics page to present best-selling food items
 * (food name + total quantity sold), so the JSP does not have to perform any
 * lookups or aggregation itself.
 */
public class NameQtyView {

    private final String name;
    private final int quantity;

    public NameQtyView(String name, int quantity) {
        this.name = name;
        this.quantity = quantity;
    }

    public String getName() {
        return name;
    }

    public int getQuantity() {
        return quantity;
    }
}
