<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Admin home / navigation hub. Reached via /admin/home (AdminHomeServlet),
    protected by AuthFilter (Admin role only). Links to the Admin module pages.
--%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Admin</title>
    </head>
    <body>
        <h2>Admin Home</h2>
        <p>Welcome, <c:out value="${sessionScope.account.fullName}"/>
           (<c:out value="${sessionScope.role}"/>)</p>

        <p>Modules:</p>
        <ul>
            <li><a href="${pageContext.request.contextPath}/admin/dashboard">Dashboard (overview)</a></li>
            <li><a href="${pageContext.request.contextPath}/admin/categories">Manage Categories</a></li>
            <li><a href="${pageContext.request.contextPath}/admin/foods">Manage Food Items</a></li>
            <li><a href="${pageContext.request.contextPath}/admin/tables">Manage Restaurant Tables</a></li>
            <li><a href="${pageContext.request.contextPath}/admin/staff">Manage Staff Accounts</a></li>
            <li><a href="${pageContext.request.contextPath}/admin/statistics">Sales Statistics</a></li>
        </ul>

        <p><a href="${pageContext.request.contextPath}/logout">Logout</a></p>
    </body>
</html>
