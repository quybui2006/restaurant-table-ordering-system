<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Staff dashboard. Attributes:
      tables        : List<RestaurantTable>
      activeByTable : Map<Integer, Orders>  (table_id -> active order)
      pendingCount  : int
    Session: account (logged-in staff)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Staff Dashboard</title>
    </head>
    <body>
        <h2>Staff Dashboard</h2>
        <p>
            Signed in as <c:out value="${sessionScope.account.fullName}"/>
            | <a href="${ctx}/staff/requests">Assistance Requests (${pendingCount})</a>
            | <a href="${ctx}/logout">Logout</a>
        </p>

        <h3>Tables &amp; Active Orders</h3>
        <table border="1" cellpadding="6" cellspacing="0">
            <tr>
                <th>Table</th><th>Capacity</th><th>Table status</th>
                <th>Active order</th><th>Order status</th><th></th>
            </tr>
            <c:forEach var="t" items="${tables}">
                <c:set var="order" value="${activeByTable[t.tableId]}"/>
                <tr>
                    <td><c:out value="${t.tableNumber}"/></td>
                    <td><c:out value="${t.capacity}"/></td>
                    <td><c:out value="${t.status}"/></td>
                    <c:choose>
                        <c:when test="${not empty order}">
                            <td>#<c:out value="${order.orderId}"/></td>
                            <td><c:out value="${order.status}"/></td>
                            <td><a href="${ctx}/staff/order?id=${order.orderId}">Manage</a></td>
                        </c:when>
                        <c:otherwise>
                            <td colspan="2" style="color:gray;">
                                <c:choose>
                                    <c:when test="${t.status eq 'Occupied'}">No active order (awaiting payment / cleanup)</c:when>
                                    <c:otherwise>&mdash;</c:otherwise>
                                </c:choose>
                            </td>
                            <td></td>
                        </c:otherwise>
                    </c:choose>
                </tr>
            </c:forEach>
        </table>
    </body>
</html>
