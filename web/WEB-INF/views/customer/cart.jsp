<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Session cart. Session: customerTable, cart.
    Attribute "error" may be set if a submit attempt failed.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="cart" value="${sessionScope.cart}"/>
<c:set var="navActive" value="cart"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Cart</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/menu" class="link--back mb-3">&larr; Back to menu</a>
                    <h1 class="section-title">Your Cart</h1>

                    <c:if test="${not empty error}">
                        <div class="note note--error"><c:out value="${error}"/></div>
                    </c:if>

                    <c:choose>
                        <c:when test="${empty cart or empty cart.items}">
                            <div class="empty-state">
                                <p class="h-lg">Your cart is empty</p>
                                <p>Add a few dishes from the menu to get started.</p>
                                <a href="${ctx}/menu" class="qbtn qbtn--ink mt-3">Browse the menu</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="split">
                                <%-- Line items --%>
                                <div class="panel">
                                    <div class="qtable-wrap">
                                        <table class="qtable">
                                            <thead>
                                                <tr>
                                                    <th>Item</th>
                                                    <th class="num">Unit price</th>
                                                    <th>Quantity</th>
                                                    <th class="num">Line total</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="item" items="${cart.items}">
                                                    <tr>
                                                        <td class="strong"><c:out value="${item.foodName}"/></td>
                                                        <td class="num"><fmt:formatNumber value="${item.unitPrice}" type="number" groupingUsed="true"/> &#273;</td>
                                                        <td>
                                                            <form method="post" action="${ctx}/cart" class="food-card__add" style="margin:0;">
                                                                <input type="hidden" name="action" value="update"/>
                                                                <input type="hidden" name="id" value="${item.foodId}"/>
                                                                <input class="qty-input" type="number" name="qty" value="${item.quantity}" min="0"/>
                                                                <button type="submit" class="qbtn qbtn--cloud qbtn--xs">Update</button>
                                                            </form>
                                                        </td>
                                                        <td class="num strong"><fmt:formatNumber value="${item.lineTotal}" type="number" groupingUsed="true"/> &#273;</td>
                                                        <td>
                                                            <form method="post" action="${ctx}/cart" style="margin:0;">
                                                                <input type="hidden" name="action" value="remove"/>
                                                                <input type="hidden" name="id" value="${item.foodId}"/>
                                                                <button type="submit" class="qbtn qbtn--danger qbtn--xs">Remove</button>
                                                            </form>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                                <%-- Order summary --%>
                                <aside class="panel--cloud">
                                    <p class="eyebrow">Order summary</p>
                                    <c:if test="${not empty sessionScope.customerTable}">
                                        <div class="summary-line">
                                            <span class="muted">Table</span>
                                            <span class="strong"><c:out value="${sessionScope.customerTable.tableNumber}"/></span>
                                        </div>
                                    </c:if>
                                    <div class="summary-line">
                                        <span class="muted">Items</span>
                                        <span class="strong"><c:out value="${cart.totalQuantity}"/></span>
                                    </div>
                                    <div class="summary-line summary-line--total">
                                        <span>Total</span>
                                        <span><fmt:formatNumber value="${cart.total}" type="number" groupingUsed="true"/> &#273;</span>
                                    </div>

                                    <form method="post" action="${ctx}/order/submit" class="mt-3">
                                        <button type="submit" class="qbtn qbtn--ink qbtn--block">Submit Order</button>
                                    </form>
                                    <form method="post" action="${ctx}/cart" class="mt-2">
                                        <input type="hidden" name="action" value="clear"/>
                                        <button type="submit" class="qbtn qbtn--outline qbtn--block">Clear Cart</button>
                                    </form>
                                    <p class="caption mt-3" style="margin-bottom:0;">Your order is sent to the kitchen once submitted.</p>
                                </aside>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </main>

            <%@ include file="/WEB-INF/views/common/footer.jspf" %>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
