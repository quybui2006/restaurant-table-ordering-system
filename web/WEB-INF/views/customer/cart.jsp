<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Session cart. Session: customerTable, cart.
    Attribute "error" may be set if a submit attempt failed.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="cart" value="${sessionScope.cart}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Cart</title>
    </head>
    <body>
        <h2>Your Cart &ndash; Table <c:out value="${sessionScope.customerTable.tableNumber}"/></h2>
        <p><a href="${ctx}/menu">&larr; Back to menu</a> | <a href="${ctx}/order/status">Order Status</a></p>

        <c:if test="${not empty error}">
            <p style="color:red;"><c:out value="${error}"/></p>
        </c:if>

        <c:choose>
            <c:when test="${empty cart or empty cart.items}">
                <p>Your cart is empty.</p>
            </c:when>
            <c:otherwise>
                <table border="1" cellpadding="6" cellspacing="0">
                    <tr>
                        <th>Item</th><th>Unit price</th><th>Quantity</th>
                        <th>Line total</th><th></th>
                    </tr>
                    <c:forEach var="item" items="${cart.items}">
                        <tr>
                            <td><c:out value="${item.foodName}"/></td>
                            <td><fmt:formatNumber value="${item.unitPrice}" type="number" groupingUsed="true"/> &#273;</td>
                            <td>
                                <form method="post" action="${ctx}/cart" style="margin:0;">
                                    <input type="hidden" name="action" value="update"/>
                                    <input type="hidden" name="id" value="${item.foodId}"/>
                                    <input type="number" name="qty" value="${item.quantity}" min="0" style="width:4em;"/>
                                    <button type="submit">Update</button>
                                </form>
                            </td>
                            <td><fmt:formatNumber value="${item.lineTotal}" type="number" groupingUsed="true"/> &#273;</td>
                            <td>
                                <form method="post" action="${ctx}/cart" style="margin:0;">
                                    <input type="hidden" name="action" value="remove"/>
                                    <input type="hidden" name="id" value="${item.foodId}"/>
                                    <button type="submit">Remove</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <tr>
                        <td colspan="3" align="right"><strong>Total</strong></td>
                        <td colspan="2">
                            <strong><fmt:formatNumber value="${cart.total}" type="number" groupingUsed="true"/> &#273;</strong>
                        </td>
                    </tr>
                </table>

                <p>
                    <form method="post" action="${ctx}/order/submit" style="display:inline;">
                        <button type="submit">Submit Order</button>
                    </form>
                    <form method="post" action="${ctx}/cart" style="display:inline;">
                        <input type="hidden" name="action" value="clear"/>
                        <button type="submit">Clear Cart</button>
                    </form>
                </p>
            </c:otherwise>
        </c:choose>
    </body>
</html>
