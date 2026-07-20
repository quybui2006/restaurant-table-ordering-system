<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Pending assistance requests. Attributes:
      requests     : List<AssistanceRequest> (pending, oldest first)
      tableNumbers : Map<Integer, String> (table_id -> table_number)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Assistance Requests</title>
    </head>
    <body>
        <h2>Pending Assistance Requests</h2>
        <p><a href="${ctx}/staff/dashboard">&larr; Back to dashboard</a></p>

        <c:choose>
            <c:when test="${empty requests}">
                <p>No pending requests.</p>
            </c:when>
            <c:otherwise>
                <table border="1" cellpadding="6" cellspacing="0">
                    <tr><th>Table</th><th>Type</th><th>Requested at</th><th></th></tr>
                    <c:forEach var="r" items="${requests}">
                        <tr>
                            <td><c:out value="${tableNumbers[r.tableId]}"/></td>
                            <td>
                                <c:choose>
                                    <c:when test="${r.requestType eq 'CallStaff'}">Call Staff</c:when>
                                    <c:when test="${r.requestType eq 'RequestBill'}">Request Bill</c:when>
                                    <c:otherwise><c:out value="${r.requestType}"/></c:otherwise>
                                </c:choose>
                            </td>
                            <td><fmt:formatDate value="${r.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <form method="post" action="${ctx}/staff/requests" style="margin:0;">
                                    <input type="hidden" name="action" value="handle"/>
                                    <input type="hidden" name="requestId" value="${r.requestId}"/>
                                    <button type="submit">Mark Handled</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </table>
            </c:otherwise>
        </c:choose>
    </body>
</html>
