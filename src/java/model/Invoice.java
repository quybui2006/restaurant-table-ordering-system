package model;

import java.sql.Timestamp;

/**
 * Model class for table: Invoice
 * Columns: invoice_id, order_id, account_id, payment_method, created_at
 */
public class Invoice {

    private int invoiceId;         // invoice_id
    private int orderId;           // order_id
    private int accountId;         // account_id
    private String paymentMethod;  // payment_method
    private Timestamp createdAt;   // created_at

    public Invoice() {
    }

    public Invoice(int invoiceId, int orderId, int accountId, String paymentMethod, Timestamp createdAt) {
        this.invoiceId = invoiceId;
        this.orderId = orderId;
        this.accountId = accountId;
        this.paymentMethod = paymentMethod;
        this.createdAt = createdAt;
    }

    public int getInvoiceId() {
        return invoiceId;
    }

    public void setInvoiceId(int invoiceId) {
        this.invoiceId = invoiceId;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getAccountId() {
        return accountId;
    }

    public void setAccountId(int accountId) {
        this.accountId = accountId;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    @Override
    public String toString() {
        return "Invoice{" +
                "invoiceId=" + invoiceId +
                ", orderId=" + orderId +
                ", accountId=" + accountId +
                ", paymentMethod='" + paymentMethod + '\'' +
                ", createdAt=" + createdAt +
                '}';
    }
}
