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
<c:set var="table" value="${sessionScope.customerTable}"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Order Status</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">

                    <div class="page-head">
                        <div>
                            <a href="${ctx}/menu" class="link--back mb-2">&larr; Back to menu</a>
                            <h1 class="page-head__title">Order status</h1>
                            <p class="page-head__sub">Track what the kitchen is preparing for your table.</p>
                        </div>
                        <a href="${ctx}/menu" class="qbtn qbtn--outline qbtn--sm">Add more dishes</a>
                    </div>

                    <c:choose>
                        <c:when test="${param.requested eq 'call'}">
                            <div class="note note--success" role="status">A staff member has been called and will be with you shortly.</div>
                        </c:when>
                        <c:when test="${param.requested eq 'bill'}">
                            <div class="note note--success" role="status">Your bill has been requested. Staff will prepare it shortly.</div>
                        </c:when>
                        <c:when test="${param.requested eq 'error' or param.requested eq 'invalid'}">
                            <div class="note note--error" role="alert">Sorry, we could not send your request. Please try again.</div>
                        </c:when>
                    </c:choose>

                    <c:choose>
                        <c:when test="${empty order}">
                            <div class="empty-state">
                                <p class="h-lg">No active order yet</p>
                                <p>Once you submit an order it will appear here with live kitchen status.</p>
                                <a href="${ctx}/menu" class="qbtn qbtn--ink mt-3">Browse the menu</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="order-grid">

                                <%-- ------------------- Order detail ---------------------- --%>
                                <div class="panel">
                                    <div class="meta-grid">
                                        <div>
                                            <span class="meta__label">Order</span>
                                            <span class="meta__value">#<c:out value="${order.orderId}"/></span>
                                        </div>
                                        <c:if test="${not empty table}">
                                            <div>
                                                <span class="meta__label">Table</span>
                                                <span class="meta__value"><c:out value="${table.tableNumber}"/></span>
                                            </div>
                                        </c:if>
                                        <c:if test="${not empty order.createdAt}">
                                            <div>
                                                <span class="meta__label">Placed</span>
                                                <span class="meta__value"><fmt:formatDate value="${order.createdAt}" pattern="HH:mm"/></span>
                                            </div>
                                        </c:if>
                                        <div>
                                            <span class="meta__label">Status</span>
                                            <span class="meta__value">
                                                <c:choose>
                                                    <c:when test="${order.status eq 'Pending'}"><span class="badge-status badge-status--warn">Pending</span></c:when>
                                                    <c:when test="${order.status eq 'Completed' or order.status eq 'Served'}"><span class="badge-status badge-status--ok"><c:out value="${order.status}"/></span></c:when>
                                                    <c:otherwise><span class="badge-status badge-status--info"><c:out value="${order.status}"/></span></c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>
                                    </div>

                                    <p class="eyebrow">Progress</p>
                                    <c:set var="past" value="${true}"/>
                                    <ul class="steps">
                                        <c:forEach var="s" items="Pending,Preparing,Ready,Served,Completed">
                                            <c:choose>
                                                <c:when test="${s eq order.status}">
                                                    <li class="step is-current" aria-current="step"><span class="step__dot"></span><c:out value="${s}"/></li>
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
                                        <div class="note note--info">Note: <c:out value="${order.note}"/></div>
                                    </c:if>

                                    <p class="eyebrow mt-4">Items</p>
                                    <div class="qtable-wrap">
                                        <table class="qtable">
                                            <thead>
                                                <tr>
                                                    <th scope="col">Item</th>
                                                    <th scope="col" class="num">Unit price</th>
                                                    <th scope="col" class="num">Qty</th>
                                                    <th scope="col" class="num">Line total</th>
                                                </tr>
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

                                <%-- ------------------- Summary + help -------------------- --%>
                                <aside class="stack">
                                    <div class="panel--cloud">
                                        <p class="eyebrow">Summary</p>
                                        <div class="summary-line">
                                            <span>Order</span>
                                            <span class="strong">#<c:out value="${order.orderId}"/></span>
                                        </div>
                                        <div class="summary-line">
                                            <span>Kitchen status</span>
                                            <span class="strong"><c:out value="${order.status}"/></span>
                                        </div>
                                        <div class="summary-line summary-line--total">
                                            <span>Total</span>
                                            <span class="price"><fmt:formatNumber value="${total}" type="number" groupingUsed="true"/> &#273;</span>
                                        </div>
                                        <a href="${ctx}/menu" class="qbtn qbtn--ink qbtn--block mt-3">Add more dishes</a>
                                    </div>

                                    <div class="panel">
                                        <p class="eyebrow">Need help?</p>
                                        <p class="caption mb-3">Call a staff member or ask for the bill at any time.</p>
                                        <form method="post" action="${ctx}/assistance" class="stack-sm">
                                            <button type="submit" name="type" value="call" class="qbtn qbtn--outline qbtn--block">Call Staff</button>
                                            <button type="submit" name="type" value="bill" class="qbtn qbtn--outline qbtn--block">Request Bill</button>
                                        </form>
                                    </div>
                                </aside>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <c:if test="${empty order}">
                        <div class="panel mt-section">
                            <p class="eyebrow">Need help?</p>
                            <p class="caption mb-3">Call a staff member or ask for the bill at any time.</p>
                            <form method="post" action="${ctx}/assistance" class="btn-row">
                                <button type="submit" name="type" value="call" class="qbtn qbtn--outline qbtn--sm">Call Staff</button>
                                <button type="submit" name="type" value="bill" class="qbtn qbtn--outline qbtn--sm">Request Bill</button>
                            </form>
                        </div>
                    </c:if>

                </div>
            </main>
        </div>
    </body>
</html>
