package cart;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.Map;
import model.FoodItem;

/**
 * Cart - the customer's session-based shopping cart.
 *
 * Holds one {@link CartItem} per food item (keyed by food_id, so adding the
 * same food again increases its quantity rather than creating a duplicate line,
 * matching the database's UNIQUE(order_id, food_id) rule). Insertion order is
 * preserved for a stable display.
 *
 * This object lives in the HTTP session; it is Serializable so it survives
 * session persistence/failover.
 */
public class Cart implements Serializable {

    private static final long serialVersionUID = 1L;

    // food_id -> line
    private final Map<Integer, CartItem> items = new LinkedHashMap<>();

    /**
     * Add a food item to the cart. If it is already present, the quantity is
     * increased; otherwise a new line is created.
     *
     * @param food     the food being added
     * @param quantity how many to add (must be positive)
     */
    public void addItem(FoodItem food, int quantity) {
        if (food == null || quantity <= 0) {
            return;
        }
        CartItem existing = items.get(food.getFoodId());
        if (existing == null) {
            items.put(food.getFoodId(), new CartItem(food, quantity));
        } else {
            existing.setQuantity(existing.getQuantity() + quantity);
        }
    }

    /**
     * Set the exact quantity for a food line. A quantity of zero or less removes
     * the line.
     */
    public void updateQuantity(int foodId, int quantity) {
        CartItem item = items.get(foodId);
        if (item == null) {
            return;
        }
        if (quantity <= 0) {
            items.remove(foodId);
        } else {
            item.setQuantity(quantity);
        }
    }

    /** Remove a food line entirely. */
    public void removeItem(int foodId) {
        items.remove(foodId);
    }

    /** Empty the cart. */
    public void clear() {
        items.clear();
    }

    public Collection<CartItem> getItems() {
        return items.values();
    }

    public boolean isEmpty() {
        return items.isEmpty();
    }

    /** Total number of individual units across all lines. */
    public int getTotalQuantity() {
        int total = 0;
        for (CartItem item : items.values()) {
            total += item.getQuantity();
        }
        return total;
    }

    /** Grand total = sum of all line totals. */
    public BigDecimal getTotal() {
        BigDecimal total = BigDecimal.ZERO;
        for (CartItem item : items.values()) {
            total = total.add(item.getLineTotal());
        }
        return total;
    }
}
