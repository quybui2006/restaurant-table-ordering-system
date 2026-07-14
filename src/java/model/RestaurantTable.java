package model;

/**
 * Model class for table: RestaurantTable
 * Columns: table_id, table_number, capacity, qr_code, status
 */
public class RestaurantTable {

    private int tableId;          // table_id
    private String tableNumber;   // table_number
    private int capacity;         // capacity
    private String qrCode;        // qr_code
    private String status;        // status

    public RestaurantTable() {
    }

    public RestaurantTable(int tableId, String tableNumber, int capacity, String qrCode, String status) {
        this.tableId = tableId;
        this.tableNumber = tableNumber;
        this.capacity = capacity;
        this.qrCode = qrCode;
        this.status = status;
    }

    public int getTableId() {
        return tableId;
    }

    public void setTableId(int tableId) {
        this.tableId = tableId;
    }

    public String getTableNumber() {
        return tableNumber;
    }

    public void setTableNumber(String tableNumber) {
        this.tableNumber = tableNumber;
    }

    public int getCapacity() {
        return capacity;
    }

    public void setCapacity(int capacity) {
        this.capacity = capacity;
    }

    public String getQrCode() {
        return qrCode;
    }

    public void setQrCode(String qrCode) {
        this.qrCode = qrCode;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    @Override
    public String toString() {
        return "RestaurantTable{" +
                "tableId=" + tableId +
                ", tableNumber='" + tableNumber + '\'' +
                ", capacity=" + capacity +
                ", qrCode='" + qrCode + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
