<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Customer menu. Attributes:
      categories : List<Category> (active, with items)
      menu       : Map<Integer, List<FoodItem>> keyed by category_id
    Session:
      customerTable : RestaurantTable
      cart          : Cart
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="menu"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Menu</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <div class="hero">
                <div class="container-qdq hero__inner">
                    <p class="eyebrow hero__eyebrow">
                        <c:choose>
                            <c:when test="${not empty sessionScope.customerTable}">Table ${sessionScope.customerTable.tableNumber} &middot; Now serving</c:when>
                            <c:otherwise>Fresh from the kitchen</c:otherwise>
                        </c:choose>
                    </p>
                    <h1 class="display">Taste<br>the moment.</h1>
                    <p class="hero__sub">Browse the menu, build your order and send it straight to the kitchen &mdash; no waiting, no queue.</p>
                    <div class="btn-row">
                        <a href="#menu-start" class="qbtn qbtn--onimage">View the menu</a>
                        <a href="${ctx}/order/status" class="qbtn qbtn--outline" style="background:#fff;">Track my order</a>
                    </div>
                </div>
            </div>

            <main class="main">
                <div class="container-qdq">

                    <%-- Help / assistance strip --%>
                    <div class="panel--cloud flex-between section" style="border-radius:var(--r-none);">
                        <div>
                            <p class="h-md" style="margin-bottom:2px;">Need a hand?</p>
                            <p class="caption" style="margin:0;">Call a staff member or ask for the bill any time.</p>
                        </div>
                        <form method="post" action="${ctx}/assistance" class="btn-row" style="margin:0;">
                            <button type="submit" name="type" value="call" class="qbtn qbtn--ink qbtn--sm">Call Staff</button>
                            <button type="submit" name="type" value="bill" class="qbtn qbtn--cloud qbtn--sm" style="background:#fff;border:1px solid var(--hairline);">Request Bill</button>
                        </form>
                    </div>

                    <c:choose>
                        <c:when test="${empty categories}">
                            <div class="empty-state" id="menu-start">
                                <p class="h-lg">The menu is currently empty</p>
                                <p>Please check back shortly &mdash; the kitchen is updating today's dishes.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <%-- Category quick-jump rail --%>
                            <div class="chip-row section" id="menu-start">
                                <c:forEach var="cat" items="${categories}">
                                    <a class="chip" href="#cat-${cat.categoryId}"><c:out value="${cat.categoryName}"/></a>
                                </c:forEach>
                            </div>

                            <c:forEach var="cat" items="${categories}">
                                <section class="section" id="cat-${cat.categoryId}">
                                    <div class="section__head">
                                        <div>
                                            <h2 class="section-title" style="margin-bottom:4px;"><c:out value="${cat.categoryName}"/></h2>
                                            <c:if test="${not empty cat.description}">
                                                <p class="muted" style="margin:0;"><c:out value="${cat.description}"/></p>
                                            </c:if>
                                        </div>
                                    </div>

                                    <div class="food-grid">
                                        <c:forEach var="item" items="${menu[cat.categoryId]}">
                                            <article class="food-card">
                                                <a class="food-card__media ${empty item.imageUrl ? 'food-card__media--empty' : ''}" href="${ctx}/food?id=${item.foodId}">
                                                    <c:choose>
                                                        <c:when test="${not empty item.imageUrl}">
                                                            <img src="<c:out value='${item.imageUrl}'/>" alt="<c:out value='${item.foodName}'/>" loading="lazy"/>
                                                        </c:when>
                                                        <c:otherwise>QDQ</c:otherwise>
                                                    </c:choose>
                                                </a>
                                                <div class="food-card__body">
                                                    <a href="${ctx}/food?id=${item.foodId}" class="food-card__name"><c:out value="${item.foodName}"/></a>
                                                    <span class="food-card__cat"><c:out value="${cat.categoryName}"/></span>
                                                </div>
                                                <div class="food-card__foot">
                                                    <span class="price">
                                                        <fmt:formatNumber value="${item.price}" type="number" groupingUsed="true"/> &#273;
                                                    </span>
                                                    <form method="post" action="${ctx}/cart" class="food-card__add">
                                                        <input type="hidden" name="action" value="add"/>
                                                        <input type="hidden" name="id" value="${item.foodId}"/>
                                                        <input class="qty-input" type="number" name="qty" value="1" min="1" aria-label="Quantity"/>
                                                        <button type="submit" class="qbtn qbtn--ink qbtn--xs">Add</button>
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
            </main>

            <%@ include file="/WEB-INF/views/common/footer.jspf" %>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
