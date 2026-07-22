<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Customer ordering page: table picker on top, menu on the left, cart on the
    right. Attributes:
      categories : List<Category> (active, with items)
      menu       : Map<Integer, List<FoodItem>> keyed by category_id
      tables     : List<RestaurantTable> for the table picker
    Session:
      customerTable : RestaurantTable (may be null - the picker sets it)
      cart          : Cart
    Query param "err": table | empty | submit
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="menu"/>
<c:set var="table" value="${sessionScope.customerTable}"/>
<c:set var="cart" value="${sessionScope.cart}"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Menu</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">

                    <%-- Table picker: always shown when entering the menu. --%>
                    <form method="post" action="${ctx}/table/select" class="table-pick">
                        <label for="tableId">Table</label>
                        <select class="select" id="tableId" name="tableId">
                            <option value="">-- choose a table --</option>
                            <c:forEach var="t" items="${tables}">
                                <option value="${t.tableId}" ${not empty table and t.tableId eq table.tableId ? 'selected' : ''}>
                                    <c:out value="${t.tableNumber}"/> (<c:out value="${t.capacity}"/> seats<c:if test="${not empty t.status}"> &middot; <c:out value="${t.status}"/></c:if>)
                                </option>
                            </c:forEach>
                        </select>
                        <button type="submit" class="qbtn qbtn--ink qbtn--sm">Select</button>
                        <c:if test="${not empty table}">
                            <span class="caption">Currently at table <b><c:out value="${table.tableNumber}"/></b></span>
                        </c:if>
                    </form>

                    <c:choose>
                        <c:when test="${param.err eq 'table'}">
                            <div class="note note--error">Please choose your table first.</div>
                        </c:when>
                        <c:when test="${param.err eq 'empty'}">
                            <div class="note note--error">Your cart is empty.</div>
                        </c:when>
                        <c:when test="${param.err eq 'submit'}">
                            <div class="note note--error">Could not submit your order. Please try again.</div>
                        </c:when>
                    </c:choose>

                    <div class="order-layout">

                        <%-- ---------------------------- Menu ------------------------- --%>
                        <div class="menu-col">
                            <c:choose>
                                <c:when test="${empty categories}">
                                    <div class="empty-state">
                                        <p class="h-lg">The menu is empty</p>
                                        <p>No dishes are available right now.</p>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="chip-row mb-3">
                                        <c:forEach var="cat" items="${categories}">
                                            <a class="chip" href="#cat-${cat.categoryId}"><c:out value="${cat.categoryName}"/></a>
                                        </c:forEach>
                                    </div>

                                    <c:forEach var="cat" items="${categories}">
                                        <section class="section" id="cat-${cat.categoryId}">
                                            <h2 class="h-lg mb-3"><c:out value="${cat.categoryName}"/></h2>

                                            <div class="food-grid">
                                                <c:forEach var="item" items="${menu[cat.categoryId]}">
                                                    <article class="food-card">
                                                        <a class="food-card__media ${empty item.imageUrl ? 'food-card__media--empty' : ''}" href="${ctx}/food?id=${item.foodId}">
                                                            <c:choose>
                                                                <c:when test="${not empty item.imageUrl}">
                                                                    <img src="<c:out value='${item.imageUrl}'/>" alt="<c:out value='${item.foodName}'/>" loading="lazy"/>
                                                                </c:when>
                                                                <c:otherwise>&nbsp;</c:otherwise>
                                                            </c:choose>
                                                        </a>
                                                        <div class="food-card__body">
                                                            <a href="${ctx}/food?id=${item.foodId}" class="food-card__name"><c:out value="${item.foodName}"/></a>
                                                        </div>
                                                        <div class="food-card__foot">
                                                            <span class="price">
                                                                <fmt:formatNumber value="${item.price}" type="number" groupingUsed="true"/> &#273;
                                                            </span>
                                                            <form method="post" action="${ctx}/cart" class="food-card__add">
                                                                <input type="hidden" name="action" value="add"/>
                                                                <input type="hidden" name="id" value="${item.foodId}"/>
                                                                <input class="qty-input" type="number" name="qty" value="1" min="1" aria-label="Quantity"/>
                                                                <button type="submit" class="qbtn qbtn--ink qbtn--xs" ${empty table ? 'disabled' : ''}>Add</button>
                                                            </form>
                                                        </div>
                                                    </article>
                                                </c:forEach>
                                            </div>
                                        </section>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <%-- ---------------------------- Cart ------------------------- --%>
                        <aside class="cart-col">
                            <div class="panel--cloud">
                                <h2 class="h-lg mb-3">Cart</h2>

                                <c:if test="${empty table}">
                                    <div class="note">Choose a table above to start ordering.</div>
                                </c:if>

                                <c:choose>
                                    <c:when test="${empty cart or empty cart.items}">
                                        <p class="caption">No items yet.</p>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="item" items="${cart.items}">
                                            <div class="cart-line">
                                                <div class="cart-line__head">
                                                    <span class="strong"><c:out value="${item.foodName}"/></span>
                                                    <span class="strong nowrap"><fmt:formatNumber value="${item.lineTotal}" type="number" groupingUsed="true"/> &#273;</span>
                                                </div>
                                                <div class="cart-line__foot">
                                                    <form method="post" action="${ctx}/cart" class="food-card__add">
                                                        <input type="hidden" name="action" value="update"/>
                                                        <input type="hidden" name="id" value="${item.foodId}"/>
                                                        <input class="qty-input" type="number" name="qty" value="${item.quantity}" min="0" aria-label="Quantity"/>
                                                        <button type="submit" class="qbtn qbtn--cloud qbtn--xs">Update</button>
                                                    </form>
                                                    <form method="post" action="${ctx}/cart">
                                                        <input type="hidden" name="action" value="remove"/>
                                                        <input type="hidden" name="id" value="${item.foodId}"/>
                                                        <button type="submit" class="qbtn qbtn--danger qbtn--xs">Remove</button>
                                                    </form>
                                                </div>
                                            </div>
                                        </c:forEach>

                                        <div class="summary-line summary-line--total">
                                            <span>Total</span>
                                            <span><fmt:formatNumber value="${cart.total}" type="number" groupingUsed="true"/> &#273;</span>
                                        </div>

                                        <form method="post" action="${ctx}/order/submit" class="mt-3">
                                            <button type="submit" class="qbtn qbtn--ink qbtn--block" ${empty table ? 'disabled' : ''}>Submit Order</button>
                                        </form>
                                        <form method="post" action="${ctx}/cart" class="mt-2">
                                            <input type="hidden" name="action" value="clear"/>
                                            <button type="submit" class="qbtn qbtn--outline qbtn--block">Clear Cart</button>
                                        </form>
                                    </c:otherwise>
                                </c:choose>

                                <c:if test="${not empty table}">
                                    <form method="post" action="${ctx}/assistance" class="btn-row mt-3">
                                        <button type="submit" name="type" value="call" class="qbtn qbtn--outline qbtn--xs">Call Staff</button>
                                        <button type="submit" name="type" value="bill" class="qbtn qbtn--outline qbtn--xs">Request Bill</button>
                                    </form>
                                </c:if>
                            </div>
                        </aside>

                    </div>
                </div>
            </main>
        </div>
    </body>
</html>
