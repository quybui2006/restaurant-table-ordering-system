<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Admin dashboard overview. Attributes:
      totalTables, totalFoods, totalCategories, totalStaff, totalInvoices (int),
      totalRevenue (BigDecimal), todayOrders, pendingOrders (int)
    Session: account (logged-in admin)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Admin Dashboard</title>
    </head>
    <body>
        <p><a href="${ctx}/admin/home">&larr; Admin home</a></p>
        <h2>Admin Dashboard</h2>
        <p>Signed in as <c:out value="${sessionScope.account.fullName}"/></p>

        <table border="1" cellpadding="8" cellspacing="0">
            <tr><th>Total tables</th><td><c:out value="${totalTables}"/></td></tr>
            <tr><th>Total food items</th><td><c:out value="${totalFoods}"/></td></tr>
            <tr><th>Total categories</th><td><c:out value="${totalCategories}"/></td></tr>
            <tr><th>Total staff accounts</th><td><c:out value="${totalStaff}"/></td></tr>
            <tr><th>Total invoices</th><td><c:out value="${totalInvoices}"/></td></tr>
            <tr><th>Total revenue</th>
                <td><fmt:formatNumber value="${totalRevenue}" type="number" groupingUsed="true"/> &#273;</td></tr>
            <tr><th>Today's orders</th><td><c:out value="${todayOrders}"/></td></tr>
            <tr><th>Pending orders</th><td><c:out value="${pendingOrders}"/></td></tr>
        </table>

        <h3>Manage</h3>
        <ul>
            <li><a href="${ctx}/admin/categories">Categories</a></li>
            <li><a href="${ctx}/admin/foods">Food items</a></li>
            <li><a href="${ctx}/admin/tables">Restaurant tables</a></li>
            <li><a href="${ctx}/admin/staff">Staff accounts</a></li>
            <li><a href="${ctx}/admin/statistics">Sales statistics</a></li>
        </ul>
    </body>
</html>
