package model;

import java.sql.Timestamp;

/**
 * Model class for table: Orders
 * Columns: order_id, table_id, status, note, created_at, updated_at
 */
public class Orders {

    private int orderId;          // order_id
    private int tableId;          // table_id
    private String status;        // status
    private String note;          // note
    private Timestamp createdAt;  // created_at
    private Timestamp updatedAt;  // updated_at

    public Orders() {
    }

    public Orders(int orderId, int tableId, String status, String note,
                  Timestamp createdAt, Timestamp updatedAt) {
        this.orderId = orderId;
        this.tableId = tableId;
        this.status = status;
        this.note = note;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getTableId() {
        return tableId;
    }

    public void setTableId(int tableId) {
        this.tableId = tableId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }

    @Override
    public String toString() {
        return "Orders{" +
                "orderId=" + orderId +
                ", tableId=" + tableId +
                ", status='" + status + '\'' +
                ", note='" + note + '\'' +
                ", createdAt=" + createdAt +
                ", updatedAt=" + updatedAt +
                '}';
    }
}
