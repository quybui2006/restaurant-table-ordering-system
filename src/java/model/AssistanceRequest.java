package model;

import java.sql.Timestamp;

/**
 * Model class for table: AssistanceRequest
 * Columns: request_id, table_id, request_type, status, handled_by, created_at, handled_at
 * Note: handled_by is nullable, so it is mapped to Integer.
 */
public class AssistanceRequest {

    private int requestId;        // request_id
    private int tableId;          // table_id
    private String requestType;   // request_type
    private String status;        // status
    private Integer handledBy;    // handled_by (nullable)
    private Timestamp createdAt;  // created_at
    private Timestamp handledAt;  // handled_at (nullable)

    public AssistanceRequest() {
    }

    public AssistanceRequest(int requestId, int tableId, String requestType, String status,
                             Integer handledBy, Timestamp createdAt, Timestamp handledAt) {
        this.requestId = requestId;
        this.tableId = tableId;
        this.requestType = requestType;
        this.status = status;
        this.handledBy = handledBy;
        this.createdAt = createdAt;
        this.handledAt = handledAt;
    }

    public int getRequestId() {
        return requestId;
    }

    public void setRequestId(int requestId) {
        this.requestId = requestId;
    }

    public int getTableId() {
        return tableId;
    }

    public void setTableId(int tableId) {
        this.tableId = tableId;
    }

    public String getRequestType() {
        return requestType;
    }

    public void setRequestType(String requestType) {
        this.requestType = requestType;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Integer getHandledBy() {
        return handledBy;
    }

    public void setHandledBy(Integer handledBy) {
        this.handledBy = handledBy;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getHandledAt() {
        return handledAt;
    }

    public void setHandledAt(Timestamp handledAt) {
        this.handledAt = handledAt;
    }

    @Override
    public String toString() {
        return "AssistanceRequest{" +
                "requestId=" + requestId +
                ", tableId=" + tableId +
                ", requestType='" + requestType + '\'' +
                ", status='" + status + '\'' +
                ", handledBy=" + handledBy +
                ", createdAt=" + createdAt +
                ", handledAt=" + handledAt +
                '}';
    }
}
