<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Admin home / navigation hub. Reached via /admin/home (AdminHomeServlet),
    protected by AuthFilter (Admin role only). Links to the Admin module pages.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="dashboard"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Admin</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <p class="eyebrow">Admin Console</p>
                    <h1 class="section-title" style="margin-bottom:8px;">Welcome, <c:out value="${sessionScope.account.fullName}"/></h1>
                    <p class="muted mb-4">Signed in as <c:out value="${sessionScope.role}"/>. Manage the restaurant from here.</p>

                    <ul class="hub-list">
                        <li><a class="hub-row" href="${ctx}/admin/dashboard"><span><span class="hub-row__title">Dashboard</span><span class="hub-row__desc">Overview of tables, orders and revenue.</span></span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/categories"><span><span class="hub-row__title">Manage Categories</span><span class="hub-row__desc">Organise the menu into sections.</span></span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/foods"><span><span class="hub-row__title">Manage Food Items</span><span class="hub-row__desc">Add, edit and toggle availability of dishes.</span></span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/tables"><span><span class="hub-row__title">Manage Restaurant Tables</span><span class="hub-row__desc">Configure tables and their QR codes.</span></span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/staff"><span><span class="hub-row__title">Manage Staff Accounts</span><span class="hub-row__desc">Create and manage staff and admin logins.</span></span><span class="hub-row__chev">&rarr;</span></a></li>
                        <li><a class="hub-row" href="${ctx}/admin/statistics"><span><span class="hub-row__title">Sales Statistics</span><span class="hub-row__desc">Revenue trends and best-selling dishes.</span></span><span class="hub-row__chev">&rarr;</span></a></li>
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
