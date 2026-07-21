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
<c:set var="navActive" value="dashboard"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Admin Dashboard</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <p class="eyebrow">Overview</p>
                    <h1 class="section-title" style="margin-bottom:8px;">Dashboard</h1>
                    <p class="muted mb-4">Signed in as <c:out value="${sessionScope.account.fullName}"/>.</p>

                    <div class="stat-grid section">
                        <div class="stat stat--ink">
                            <span class="stat__label">Total revenue</span>
                            <span class="stat__value"><fmt:formatNumber value="${totalRevenue}" type="number" groupingUsed="true"/></span>
                            <span class="stat__hint" style="color:var(--stone);">&#273; from ${totalInvoices} invoices</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Today's orders</span>
                            <span class="stat__value"><c:out value="${todayOrders}"/></span>
                            <span class="stat__hint">placed today</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Pending orders</span>
                            <span class="stat__value"><c:out value="${pendingOrders}"/></span>
                            <span class="stat__hint">awaiting the kitchen</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Total invoices</span>
                            <span class="stat__value"><c:out value="${totalInvoices}"/></span>
                            <span class="stat__hint">paid to date</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Tables</span>
                            <span class="stat__value"><c:out value="${totalTables}"/></span>
                            <span class="stat__hint">configured</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Food items</span>
                            <span class="stat__value"><c:out value="${totalFoods}"/></span>
                            <span class="stat__hint">on the menu</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Categories</span>
                            <span class="stat__value"><c:out value="${totalCategories}"/></span>
                            <span class="stat__hint">menu sections</span>
                        </div>
                        <div class="stat">
                            <span class="stat__label">Staff accounts</span>
                            <span class="stat__value"><c:out value="${totalStaff}"/></span>
                            <span class="stat__hint">registered</span>
                        </div>
                    </div>

                    <h2 class="h-md mb-3">Manage</h2>
                    <ul class="hub-list">
                        <li><a class="hub-row" href="${ctx}/admin/categories"><span class="hub-row__title" style="font-size:16px;">Categories</span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/foods"><span class="hub-row__title" style="font-size:16px;">Food items</span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/tables"><span class="hub-row__title" style="font-size:16px;">Restaurant tables</span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/staff"><span class="hub-row__title" style="font-size:16px;">Staff accounts</span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/statistics"><span class="hub-row__title" style="font-size:16px;">Sales statistics</span><span class="hub-row__chev">&rarr;</span></a></li>
                    </ul>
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
