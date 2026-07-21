<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Shown when a customer reaches a page without a valid table context, or scans
    an unknown QR code. Request attribute "error" may carry a specific message.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Scan your table</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="auth-wrap">
            <aside class="auth-aside">
                <a class="brand" href="${ctx}/" style="color:#fff;">QDQ<small style="color:var(--stone);">Kitchen</small></a>
                <div>
                    <p class="eyebrow" style="color:var(--stone);">Welcome</p>
                    <h1 class="display">Scan.<br>Order.<br>Enjoy.</h1>
                    <p class="hero__sub mt-3">Point your camera at the QR code on your table to open the menu and order in seconds.</p>
                </div>
                <p class="caption" style="color:var(--stone);">Restaurant Table Ordering System</p>
            </aside>

            <main class="auth-main">
                <div class="auth-card">
                    <p class="eyebrow">Get started</p>
                    <h2 class="h-xl mb-3">Scan your table</h2>

                    <c:if test="${not empty error}">
                        <div class="note note--error"><c:out value="${error}"/></div>
                    </c:if>

                    <p class="lead mb-4">Please scan the QR code on your table to view the menu and place an order.</p>

                    <div class="panel--cloud">
                        <p class="caption-sm" style="letter-spacing:0.06em;text-transform:uppercase;color:var(--mute);margin-bottom:8px;">Demo tip</p>
                        <p class="caption" style="margin-bottom:12px;">Open the link below to simulate scanning table T01.</p>
                        <a class="qbtn qbtn--ink qbtn--sm qbtn--block" href="${ctx}/table/QR-T01-abc123">Simulate scanning Table T01</a>
                        <p class="caption-sm muted mt-3" style="margin-bottom:0;word-break:break-all;">
                            <code>${ctx}/table/QR-T01-abc123</code>
                        </p>
                    </div>
                </div>
            </main>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
