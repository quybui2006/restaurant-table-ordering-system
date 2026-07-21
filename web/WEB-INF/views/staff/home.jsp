<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Staff dashboard landing page. Reached via /staff/home (StaffHomeServlet),
    protected by AuthFilter (Staff role only).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="dashboard"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Staff</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/staff/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <p class="eyebrow">Staff Console</p>
                    <h1 class="section-title" style="margin-bottom:8px;">Welcome, <c:out value="${sessionScope.account.fullName}"/></h1>
                    <p class="muted mb-4">Signed in as <c:out value="${sessionScope.role}"/>. Choose a module to get started.</p>

                    <ul class="hub-list">
                        <li>
                            <a class="hub-row" href="${ctx}/staff/dashboard">
                                <span><span class="hub-row__title">Tables &amp; Active Orders</span><span class="hub-row__desc">See every table and manage its live order.</span></span>
                                <span class="hub-row__chev">&rarr;</span>
                            </a>
                        </li>
                        <li>
                            <a class="hub-row" href="${ctx}/staff/requests">
                                <span><span class="hub-row__title">Assistance Requests</span><span class="hub-row__desc">Respond to call-staff and bill requests.</span></span>
                                <span class="hub-row__chev">&rarr;</span>
                            </a>
                        </li>
                    </ul>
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
