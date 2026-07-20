<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Order management. Attributes:
      order, table, lines (List<OrderLineView>), total,
      nextStatus (String or null), paymentMethods (List<String>),
      invoice (optional), invoiceStaffName (optional), error (optional)
    Query param "err" carries an action error flag.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Manage Order</title>
    </head>
    <body>
        <p><a href="${ctx}/staff/dashboard">&larr; Back to dashboard</a></p>

        <c:if test="${not empty error}">
            <p style="color:red;"><c:out value="${error}"/></p>
        </c:if>
        <c:choose>
            <c:when test="${param.err eq 'badstatus'}">
                <p style="color:red;">Invalid status transition.</p>
            </c:when>
            <c:when test="${param.err eq 'invoice'}">
                <p style="color:red;">Invoice can only be generated once for a Completed order.</p>
            </c:when>
            <c:when test="${param.err eq 'free'}">
                <p style="color:red;">Generate the invoice before freeing the table.</p>
            </c:when>
        </c:choose>

        <c:if test="${not empty order}">
            <h2>Order #<c:out value="${order.orderId}"/>
                &ndash; Table <c:out value="${table.tableNumber}"/></h2>
            <p>Status: <strong><c:out value="${order.status}"/></strong></p>
            <c:if test="${not empty order.note}">
                <p>Note: <c:out value="${order.note}"/></p>
            </c:if>

            <table border="1" cellpadding="6" cellspacing="0">
                <tr><th>Item</th><th>Unit price</th><th>Qty</th><th>Line total</th></tr>
                <c:forEach var="line" items="${lines}">
                    <tr>
                        <td><c:out value="${line.foodName}"/></td>
                        <td><fmt:formatNumber value="${line.unitPrice}" type="number" groupingUsed="true"/> &#273;</td>
                        <td><c:out value="${line.quantity}"/></td>
                        <td><fmt:formatNumber value="${line.lineTotal}" type="number" groupingUsed="true"/> &#273;</td>
                    </tr>
                </c:forEach>
                <tr>
                    <td colspan="3" align="right"><strong>Total</strong></td>
                    <td><strong><fmt:formatNumber value="${total}" type="number" groupingUsed="true"/> &#273;</strong></td>
                </tr>
            </table>

            <h3>Update Status</h3>
            <c:choose>
                <c:when test="${not empty nextStatus}">
                    <form method="post" action="${ctx}/staff/order">
                        <input type="hidden" name="id" value="${order.orderId}"/>
                        <input type="hidden" name="action" value="status"/>
                        <input type="hidden" name="newStatus" value="${nextStatus}"/>
                        <button type="submit">Advance to <c:out value="${nextStatus}"/></button>
                    </form>
                </c:when>
                <c:otherwise>
                    <p style="color:gray;">No further status changes (order is <c:out value="${order.status}"/>).</p>
                </c:otherwise>
            </c:choose>

            <h3>Invoice</h3>
            <c:choose>
                <c:when test="${order.status ne 'Completed'}">
                    <p style="color:gray;">The invoice can be generated once the order is Completed.</p>
                </c:when>
                <c:when test="${empty invoice}">
                    <form method="post" action="${ctx}/staff/order">
                        <input type="hidden" name="id" value="${order.orderId}"/>
                        <input type="hidden" name="action" value="invoice"/>
                        <label>Payment method:
                            <select name="paymentMethod">
                                <c:forEach var="m" items="${paymentMethods}">
                                    <option value="${m}"><c:out value="${m}"/></option>
                                </c:forEach>
                            </select>
                        </label>
                        <button type="submit">Generate Invoice</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <p>Invoice #<c:out value="${invoice.invoiceId}"/></p>
                    <ul>
                        <li>Payment method: <c:out value="${invoice.paymentMethod}"/></li>
                        <li>Issued: <fmt:formatDate value="${invoice.createdAt}" pattern="yyyy-MM-dd HH:mm"/></li>
                        <li>Issued by: <c:out value="${invoiceStaffName}"/></li>
                        <li>Amount: <fmt:formatNumber value="${total}" type="number" groupingUsed="true"/> &#273;</li>
                    </ul>

                    <c:choose>
                        <c:when test="${table.status ne 'Available'}">
                            <form method="post" action="${ctx}/staff/order">
                                <input type="hidden" name="id" value="${order.orderId}"/>
                                <input type="hidden" name="action" value="free"/>
                                <button type="submit">Mark Table Available (payment done)</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <p style="color:green;">Table is Available.</p>
                        </c:otherwise>
                    </c:choose>
                </c:otherwise>
            </c:choose>
        </c:if>
    </body>
</html>
