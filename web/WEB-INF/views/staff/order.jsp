<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Order management. Attributes:
      order, table, lines (List<OrderLineView>), total,
      nextStatus (String or null), paymentMethods (List<String>),
      invoice (optional), invoiceStaffName (optional), error (optional)
    Query param "err" carries an action error flag.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="dashboard"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Manage Order</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/staff/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/staff/dashboard" class="link--back mb-3">&larr; Back to dashboard</a>

                    <c:if test="${not empty error}">
                        <div class="note note--error"><c:out value="${error}"/></div>
                    </c:if>
                    <c:choose>
                        <c:when test="${param.err eq 'badstatus'}"><div class="note note--error">Invalid status transition.</div></c:when>
                        <c:when test="${param.err eq 'invoice'}"><div class="note note--error">Invoice can only be generated once for a Completed order.</div></c:when>
                        <c:when test="${param.err eq 'free'}"><div class="note note--error">Generate the invoice before freeing the table.</div></c:when>
                    </c:choose>

                    <c:if test="${not empty order}">
                        <div class="section__head">
                            <div>
                                <p class="eyebrow" style="margin-bottom:4px;">Table <c:out value="${table.tableNumber}"/></p>
                                <h1 class="section-title" style="margin:0;">Order #<c:out value="${order.orderId}"/></h1>
                            </div>
                            <span class="badge-status badge-status--info"><c:out value="${order.status}"/></span>
                        </div>

                        <c:if test="${not empty order.note}">
                            <div class="note">Note: <c:out value="${order.note}"/></div>
                        </c:if>

                        <div class="split">
                            <%-- Order lines --%>
                            <div class="panel">
                                <h2 class="h-md mb-3">Order items</h2>
                                <div class="qtable-wrap">
                                    <table class="qtable">
                                        <thead>
                                            <tr><th>Item</th><th class="num">Unit price</th><th class="num">Qty</th><th class="num">Line total</th></tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="line" items="${lines}">
                                                <tr>
                                                    <td class="strong"><c:out value="${line.foodName}"/></td>
                                                    <td class="num"><fmt:formatNumber value="${line.unitPrice}" type="number" groupingUsed="true"/> &#273;</td>
                                                    <td class="num"><c:out value="${line.quantity}"/></td>
                                                    <td class="num strong"><fmt:formatNumber value="${line.lineTotal}" type="number" groupingUsed="true"/> &#273;</td>
                                                </tr>
                                            </c:forEach>
                                            <tr class="is-total">
                                                <td colspan="3" class="num">Total</td>
                                                <td class="num"><fmt:formatNumber value="${total}" type="number" groupingUsed="true"/> &#273;</td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>

                            <%-- Actions: status + invoice --%>
                            <aside class="stack">
                                <div class="panel--cloud">
                                    <p class="eyebrow">Update status</p>
                                    <c:choose>
                                        <c:when test="${not empty nextStatus}">
                                            <p class="caption mb-3">Current status: <span class="strong"><c:out value="${order.status}"/></span></p>
                                            <form method="post" action="${ctx}/staff/order">
                                                <input type="hidden" name="id" value="${order.orderId}"/>
                                                <input type="hidden" name="action" value="status"/>
                                                <input type="hidden" name="newStatus" value="${nextStatus}"/>
                                                <button type="submit" class="qbtn qbtn--ink qbtn--block">Advance to <c:out value="${nextStatus}"/></button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <p class="caption" style="margin:0;">No further status changes (order is <c:out value="${order.status}"/>).</p>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="panel--cloud">
                                    <p class="eyebrow">Invoice</p>
                                    <c:choose>
                                        <c:when test="${order.status ne 'Completed'}">
                                            <p class="caption" style="margin:0;">The invoice can be generated once the order is Completed.</p>
                                        </c:when>
                                        <c:when test="${empty invoice}">
                                            <form method="post" action="${ctx}/staff/order" class="stack">
                                                <input type="hidden" name="id" value="${order.orderId}"/>
                                                <input type="hidden" name="action" value="invoice"/>
                                                <div class="field" style="margin:0;">
                                                    <label for="paymentMethod">Payment method</label>
                                                    <select class="select" id="paymentMethod" name="paymentMethod">
                                                        <c:forEach var="m" items="${paymentMethods}">
                                                            <option value="${m}"><c:out value="${m}"/></option>
                                                        </c:forEach>
                                                    </select>
                                                </div>
                                                <button type="submit" class="qbtn qbtn--ink qbtn--block">Generate Invoice</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <p class="strong mb-2">Invoice #<c:out value="${invoice.invoiceId}"/></p>
                                            <div class="summary-line"><span class="muted">Payment method</span><span class="strong"><c:out value="${invoice.paymentMethod}"/></span></div>
                                            <div class="summary-line"><span class="muted">Issued</span><span><fmt:formatDate value="${invoice.createdAt}" pattern="yyyy-MM-dd HH:mm"/></span></div>
                                            <div class="summary-line"><span class="muted">Issued by</span><span><c:out value="${invoiceStaffName}"/></span></div>
                                            <div class="summary-line summary-line--total"><span>Amount</span><span><fmt:formatNumber value="${total}" type="number" groupingUsed="true"/> &#273;</span></div>

                                            <c:choose>
                                                <c:when test="${table.status ne 'Available'}">
                                                    <form method="post" action="${ctx}/staff/order" class="mt-3">
                                                        <input type="hidden" name="id" value="${order.orderId}"/>
                                                        <input type="hidden" name="action" value="free"/>
                                                        <button type="submit" class="qbtn qbtn--ink qbtn--block">Mark Table Available (payment done)</button>
                                                    </form>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="note note--success mt-3" style="margin-bottom:0;">Table is Available.</div>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </aside>
                        </div>
                    </c:if>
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
