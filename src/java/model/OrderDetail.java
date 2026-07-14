package model;

import java.math.BigDecimal;

/**
 * Model class for table: OrderDetail
 * Columns: order_detail_id, order_id, food_id, quantity, unit_price
 */
public class OrderDetail {

    private int orderDetailId;   // order_detail_id
    private int orderId;         // order_id
    private int foodId;          // food_id
    private int quantity;        // quantity
    private BigDecimal unitPrice; // unit_price

    public OrderDetail() {
    }

    public OrderDetail(int orderDetailId, int orderId, int foodId, int quantity, BigDecimal unitPrice) {
        this.orderDetailId = orderDetailId;
        this.orderId = orderId;
        this.foodId = foodId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }

    public int getOrderDetailId() {
        return orderDetailId;
    }

    public void setOrderDetailId(int orderDetailId) {
        this.orderDetailId = orderDetailId;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getFoodId() {
        return foodId;
    }

    public void setFoodId(int foodId) {
        this.foodId = foodId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getUnitPrice() {
        return unitPrice;
    }

    public void setUnitPrice(BigDecimal unitPrice) {
        this.unitPrice = unitPrice;
    }

    @Override
    public String toString() {
        return "OrderDetail{" +
                "orderDetailId=" + orderDetailId +
                ", orderId=" + orderId +
                ", foodId=" + foodId +
                ", quantity=" + quantity +
                ", unitPrice=" + unitPrice +
                '}';
    }
}
