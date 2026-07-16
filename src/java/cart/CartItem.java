package cart;

import java.math.BigDecimal;
import model.FoodItem;

/**
 * CartItem - one line in the session-based customer cart (before the order is
 * submitted to the database).
 *
 * The food name and unit price are COPIED from the {@link FoodItem} at the
 * moment it is added, so the cart keeps showing correct values without hitting
 * the database again, and the captured price is later stored as OrderDetail
 * unit_price at submit time.
 */
public class CartItem {

    private final int foodId;
    private final String foodName;
    private final BigDecimal unitPrice;
    private int quantity;

    public CartItem(FoodItem food, int quantity) {
        this.foodId = food.getFoodId();
        this.foodName = food.getFoodName();
        this.unitPrice = food.getPrice();
        this.quantity = quantity;
    }

    public int getFoodId() {
        return foodId;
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

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    /** Line total = unit price * quantity (derived, never stored). */
    public BigDecimal getLineTotal() {
        return unitPrice.multiply(BigDecimal.valueOf(quantity));
    }
}
