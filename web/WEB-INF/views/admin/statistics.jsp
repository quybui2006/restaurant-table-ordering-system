<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Sales statistics. Attributes:
      revenueByDay, revenueByMonth : List<RevenueRowView> (label, invoiceCount, revenue)
      bestSellers                  : List<NameQtyView>    (name, quantity)
      completedOrders              : int
      activeTables, availableTables: int
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="statistics"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Sales Statistics</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/admin/home" class="link--back mb-3">&larr; Admin home</a>
                    <h1 class="section-title">Sales Statistics</h1>

                    <div class="stat-grid section">
                        <div class="stat stat--ink">
                            <span class="stat__label">Completed orders</span>
                            <span class="stat__value"><c:out value="${completedOrders}"/></span>
                            <span class="stat__hint" style="color:var(--stone);">all time</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Occupied tables</span>
                            <span class="stat__value"><c:out value="${activeTables}"/></span>
                            <span class="stat__hint">in service now</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Available tables</span>
                            <span class="stat__value"><c:out value="${availableTables}"/></span>
                            <span class="stat__hint">ready to seat</span>
                        </div>
                    </div>

                    <section class="section">
                        <h2 class="h-md mb-3">Revenue by Day</h2>
                        <c:choose>
                            <c:when test="${empty revenueByDay}">
                                <div class="empty-state">No paid invoices yet.</div>
                            </c:when>
                            <c:otherwise>
                                <div class="panel qtable-wrap">
                                    <table class="qtable">
                                        <thead><tr><th>Date</th><th class="num">Invoices</th><th class="num">Revenue</th></tr></thead>
                                        <tbody>
                                            <c:forEach var="row" items="${revenueByDay}">
                                                <tr>
                                                    <td class="strong"><c:out value="${row.label}"/></td>
                                                    <td class="num"><c:out value="${row.invoiceCount}"/></td>
                                                    <td class="num"><fmt:formatNumber value="${row.revenue}" type="number" groupingUsed="true"/> &#273;</td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </section>

                    <section class="section">
                        <h2 class="h-md mb-3">Revenue by Month</h2>
                        <c:choose>
                            <c:when test="${empty revenueByMonth}">
                                <div class="empty-state">No paid invoices yet.</div>
                            </c:when>
                            <c:otherwise>
                                <div class="panel qtable-wrap">
                                    <table class="qtable">
                                        <thead><tr><th>Month</th><th class="num">Invoices</th><th class="num">Revenue</th></tr></thead>
                                        <tbody>
                                            <c:forEach var="row" items="${revenueByMonth}">
                                                <tr>
                                                    <td class="strong"><c:out value="${row.label}"/></td>
                                                    <td class="num"><c:out value="${row.invoiceCount}"/></td>
                                                    <td class="num"><fmt:formatNumber value="${row.revenue}" type="number" groupingUsed="true"/> &#273;</td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </section>

                    <section class="section">
                        <h2 class="h-md mb-3">Best-Selling Food Items</h2>
                        <c:choose>
                            <c:when test="${empty bestSellers}">
                                <div class="empty-state">No sales yet.</div>
                            </c:when>
                            <c:otherwise>
                                <div class="panel qtable-wrap">
                                    <table class="qtable">
                                        <thead><tr><th>#</th><th>Food item</th><th class="num">Quantity sold</th></tr></thead>
                                        <tbody>
                                            <c:forEach var="s" items="${bestSellers}" varStatus="st">
                                                <tr>
                                                    <td class="muted"><c:out value="${st.index + 1}"/></td>
                                                    <td class="strong"><c:out value="${s.name}"/></td>
                                                    <td class="num"><c:out value="${s.quantity}"/></td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </section>
                </div>
            </main>

            <footer class="site-footer">
                <div class="container-qdq site-footer__inner">
                    <div class="footer-fine" style="border:none;margin:0;padding:0;">
                        <span>&copy; QDQ Kitchen &middot; Admin Console</span>
                        <a class="link" href="${ctx}/logout">Logout</a>
                    </div>
                </div>
            </footer>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
