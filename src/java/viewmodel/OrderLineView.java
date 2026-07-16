package viewmodel;

import java.math.BigDecimal;

/**
 * OrderLineView - a read-only display row for the customer's order status page.
 *
 * Combines an OrderDetail line with the food's display name (resolved from
 * FoodItem) and its computed line total, so the JSP does not have to perform
 * lookups or arithmetic. Used only for presentation in the Customer module.
 */
public class OrderLineView {

    private final String foodName;
    private final BigDecimal unitPrice;
    private final int quantity;

    public OrderLineView(String foodName, BigDecimal unitPrice, int quantity) {
        this.foodName = foodName;
        this.unitPrice = unitPrice;
        this.quantity = quantity;
    }

    public String getFoodName() {
        return foodName;
    }

    public BigDecimal getUnitPrice() {
        return unitPrice;
    }

    public int getQuantity() {
        return quantity;
    }

    public BigDecimal getLineTotal() {
        return unitPrice.multiply(BigDecimal.valueOf(quantity));
    }
}
