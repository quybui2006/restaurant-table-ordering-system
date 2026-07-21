<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Current order status. Attributes:
      order : Orders (null if no active order)
      lines : List<OrderLineView>
      total : BigDecimal
    Query param "requested" carries an assistance confirmation flag.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="status"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Order Status</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/menu" class="link--back mb-3">&larr; Back to menu</a>
                    <h1 class="section-title">Order Status</h1>

                    <c:choose>
                        <c:when test="${param.requested eq 'call'}">
                            <div class="note note--success">A staff member has been called and will be with you shortly.</div>
                        </c:when>
                        <c:when test="${param.requested eq 'bill'}">
                            <div class="note note--success">Your bill has been requested. Staff will prepare it shortly.</div>
                        </c:when>
                        <c:when test="${param.requested eq 'error' or param.requested eq 'invalid'}">
                            <div class="note note--error">Sorry, we could not send your request. Please try again.</div>
                        </c:when>
                    </c:choose>

                    <c:choose>
                        <c:when test="${empty order}">
                            <div class="empty-state">
                                <p class="h-lg">No active order yet</p>
                                <p>Browse the menu to place your first order.</p>
                                <a href="${ctx}/menu" class="qbtn qbtn--ink mt-3">Go to the menu</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="split">
                                <div class="panel">
                                    <div class="flex-between mb-3">
                                        <div>
                                            <p class="eyebrow" style="margin-bottom:4px;">Order #<c:out value="${order.orderId}"/></p>
                                            <span class="badge-status badge-status--info"><c:out value="${order.status}"/></span>
                                        </div>
                                    </div>

                                    <%-- Progress stepper --%>
                                    <c:set var="past" value="${true}"/>
                                    <ul class="steps">
                                        <c:forEach var="s" items="Pending,Preparing,Ready,Served,Completed">
                                            <c:choose>
                                                <c:when test="${s eq order.status}">
                                                    <li class="step is-current"><span class="step__dot"></span><c:out value="${s}"/></li>
                                                    <c:set var="past" value="${false}"/>
                                                </c:when>
                                                <c:when test="${past}">
                                                    <li class="step is-done"><span class="step__dot"></span><c:out value="${s}"/></li>
                                                </c:when>
                                                <c:otherwise>
                                                    <li class="step"><span class="step__dot"></span><c:out value="${s}"/></li>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:forEach>
                                    </ul>

                                    <c:if test="${not empty order.note}">
                                        <div class="note">Note: <c:out value="${order.note}"/></div>
                                    </c:if>

                                    <div class="qtable-wrap mt-3">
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

                                <aside class="panel--cloud">
                                    <p class="eyebrow">Need help?</p>
                                    <p class="caption mb-3">Call a staff member or ask for the bill.</p>
                                    <form method="post" action="${ctx}/assistance" class="stack-sm">
                                        <button type="submit" name="type" value="call" class="qbtn qbtn--ink qbtn--block">Call Staff</button>
                                        <button type="submit" name="type" value="bill" class="qbtn qbtn--outline qbtn--block" style="background:#fff;">Request Bill</button>
                                    </form>
                                </aside>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <c:if test="${empty order}">
                        <div class="panel--cloud section mt-section">
                            <p class="eyebrow">Need help?</p>
                            <form method="post" action="${ctx}/assistance" class="btn-row">
                                <button type="submit" name="type" value="call" class="qbtn qbtn--ink qbtn--sm">Call Staff</button>
                                <button type="submit" name="type" value="bill" class="qbtn qbtn--outline qbtn--sm" style="background:#fff;">Request Bill</button>
                            </form>
                        </div>
                    </c:if>
                </div>
            </main>

            <%@ include file="/WEB-INF/views/common/footer.jspf" %>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
