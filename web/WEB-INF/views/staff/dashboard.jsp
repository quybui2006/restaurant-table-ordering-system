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
<c:set var="navActive" value="dashboard"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Staff Dashboard</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/staff/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <div class="section__head">
                        <div>
                            <p class="eyebrow" style="margin-bottom:4px;">Front of house</p>
                            <h1 class="section-title" style="margin:0;">Dashboard</h1>
                        </div>
                        <a href="${ctx}/staff/requests" class="qbtn qbtn--cloud qbtn--sm">
                            Assistance Requests
                            <c:if test="${pendingCount gt 0}"><span class="cart-count">${pendingCount}</span></c:if>
                        </a>
                    </div>

                    <p class="muted mb-4">Signed in as <c:out value="${sessionScope.account.fullName}"/>.</p>

                    <div class="panel">
                        <h2 class="h-md mb-3">Tables &amp; Active Orders</h2>
                        <div class="qtable-wrap">
                            <table class="qtable">
                                <thead>
                                    <tr>
                                        <th>Table</th><th>Capacity</th><th>Table status</th>
                                        <th>Active order</th><th>Order status</th><th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="t" items="${tables}">
                                        <c:set var="order" value="${activeByTable[t.tableId]}"/>
                                        <tr>
                                            <td class="strong"><c:out value="${t.tableNumber}"/></td>
                                            <td><c:out value="${t.capacity}"/></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${t.status eq 'Available'}"><span class="badge-status badge-status--ok">Available</span></c:when>
                                                    <c:when test="${t.status eq 'Occupied'}"><span class="badge-status badge-status--busy">Occupied</span></c:when>
                                                    <c:otherwise><span class="badge-status badge-status--warn"><c:out value="${t.status}"/></span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <c:choose>
                                                <c:when test="${not empty order}">
                                                    <td class="strong">#<c:out value="${order.orderId}"/></td>
                                                    <td><span class="badge-status badge-status--info"><c:out value="${order.status}"/></span></td>
                                                    <td><a href="${ctx}/staff/order?id=${order.orderId}" class="qbtn qbtn--ink qbtn--xs">Manage</a></td>
                                                </c:when>
                                                <c:otherwise>
                                                    <td colspan="2" class="muted">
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
                                </tbody>
                            </table>
                        </div>
                    </div>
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
