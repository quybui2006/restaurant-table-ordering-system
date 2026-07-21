<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Pending assistance requests. Attributes:
      requests     : List<AssistanceRequest> (pending, oldest first)
      tableNumbers : Map<Integer, String> (table_id -> table_number)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="requests"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Assistance Requests</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/staff/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/staff/dashboard" class="link--back mb-3">&larr; Back to dashboard</a>
                    <h1 class="section-title">Pending Assistance Requests</h1>

                    <c:choose>
                        <c:when test="${empty requests}">
                            <div class="empty-state">
                                <p class="h-lg">All caught up</p>
                                <p>There are no pending requests right now.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="panel">
                                <div class="qtable-wrap">
                                    <table class="qtable">
                                        <thead>
                                            <tr><th>Table</th><th>Type</th><th>Requested at</th><th></th></tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="r" items="${requests}">
                                                <tr>
                                                    <td class="strong"><c:out value="${tableNumbers[r.tableId]}"/></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${r.requestType eq 'CallStaff'}"><span class="badge-status badge-status--info">Call Staff</span></c:when>
                                                            <c:when test="${r.requestType eq 'RequestBill'}"><span class="badge-status badge-status--warn">Request Bill</span></c:when>
                                                            <c:otherwise><span class="badge-status"><c:out value="${r.requestType}"/></span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="muted"><fmt:formatDate value="${r.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                                                    <td>
                                                        <form method="post" action="${ctx}/staff/requests" style="margin:0;">
                                                            <input type="hidden" name="action" value="handle"/>
                                                            <input type="hidden" name="requestId" value="${r.requestId}"/>
                                                            <button type="submit" class="qbtn qbtn--ink qbtn--xs">Mark Handled</button>
                                                        </form>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </main>

            <footer class="site-footer">
                <div class="container-qdq site-footer__inner">
                    <div class="footer-fine" style="border:none;margin:0;padding:0;">
                        <span>&copy; QDQ Kitchen &middot; Staff Console</span>
                        <a class="link" href="${ctx}/logout">Logout</a>
                    </div>
                </div>
            </footer>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
