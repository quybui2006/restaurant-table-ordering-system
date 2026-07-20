<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Current order status. Attributes:
      order : Orders (null if no active order)
      lines : List<OrderLineView>
      total : BigDecimal
    Query param "requested" carries an assistance confirmation flag.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Order Status</title>
    </head>
    <body>
        <h2>Order Status &ndash; Table <c:out value="${sessionScope.customerTable.tableNumber}"/></h2>
        <p><a href="${ctx}/menu">&larr; Back to menu</a> | <a href="${ctx}/cart">View Cart</a></p>

        <c:choose>
            <c:when test="${param.requested eq 'call'}">
                <p style="color:green;">A staff member has been called and will be with you shortly.</p>
            </c:when>
            <c:when test="${param.requested eq 'bill'}">
                <p style="color:green;">Your bill has been requested. Staff will prepare it shortly.</p>
            </c:when>
            <c:when test="${param.requested eq 'error' or param.requested eq 'invalid'}">
                <p style="color:red;">Sorry, we could not send your request. Please try again.</p>
            </c:when>
        </c:choose>

        <c:choose>
            <c:when test="${empty order}">
                <p>You have no active order yet. Browse the
                   <a href="${ctx}/menu">menu</a> to place one.</p>
            </c:when>
            <c:otherwise>
                <p>Order #<c:out value="${order.orderId}"/> &mdash;
                   Status: <strong><c:out value="${order.status}"/></strong></p>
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
            </c:otherwise>
        </c:choose>

        <h3>Need help?</h3>
        <form method="post" action="${ctx}/assistance">
            <button type="submit" name="type" value="call">Call Staff</button>
            <button type="submit" name="type" value="bill">Request Bill</button>
        </form>
    </body>
</html>
