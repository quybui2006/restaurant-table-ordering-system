<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Shown when a customer reaches a page without a valid table context, or scans
    an unknown QR code. Request attribute "error" may carry a specific message.
--%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Scan your table</title>
    </head>
    <body>
        <h2>Welcome to QDQ</h2>
        <c:if test="${not empty error}">
            <p style="color:red;"><c:out value="${error}"/></p>
        </c:if>
        <p>Please scan the QR code on your table to view the menu and order.</p>
        <p style="color:gray;">
            (Demo tip: open <code>${pageContext.request.contextPath}/table/QR-T01-abc123</code>
            to simulate scanning table T01.)
        </p>
    </body>
</html>
