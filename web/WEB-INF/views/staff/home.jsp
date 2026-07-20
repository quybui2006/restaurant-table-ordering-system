<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Staff dashboard landing page. Reached via /staff/home (StaffHomeServlet),
    protected by AuthFilter (Staff role only).
--%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Staff</title>
    </head>
    <body>
        <h2>Staff Dashboard</h2>
        <p>Welcome, <c:out value="${sessionScope.account.fullName}"/>
           (<c:out value="${sessionScope.role}"/>)</p>

        <p>Modules:</p>
        <ul>
            <li><a href="${pageContext.request.contextPath}/staff/dashboard">Tables &amp; Active Orders (Dashboard)</a></li>
            <li><a href="${pageContext.request.contextPath}/staff/requests">Assistance Requests</a></li>
        </ul>

        <p><a href="${pageContext.request.contextPath}/logout">Logout</a></p>
    </body>
</html>
