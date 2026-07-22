<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Customer ordering page: table picker + menu on the left, cart on the right.
    Attributes:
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
<c:set var="hasItems" value="${not empty cart and not empty cart.items}"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Menu</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell ${hasItems ? 'has-cart-jump' : ''}">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">

                    <div class="page-head">
                        <div>
                            <h1 class="page-head__title">Menu</h1>
                            <p class="page-head__sub">
                                <c:choose>
                                    <c:when test="${not empty table}">Ordering for table <c:out value="${table.tableNumber}"/> &middot; add dishes and send them to the kitchen.</c:when>
                                    <c:otherwise>Choose your table to start ordering.</c:otherwise>
                                </c:choose>
                            </p>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${param.err eq 'table'}">
                            <div class="note note--error" role="alert">Please choose your table first.</div>
                        </c:when>
                        <c:when test="${param.err eq 'empty'}">
                            <div class="note note--error" role="alert">Your cart is empty &mdash; add a dish before submitting.</div>
                        </c:when>
                        <c:when test="${param.err eq 'submit'}">
                            <div class="note note--error" role="alert">Could not submit your order. Please try again.</div>
                        </c:when>
                    </c:choose>

                    <div class="order-layout">

                        <%-- ============================ MENU ========================= --%>
                        <div class="menu-col">

                            <%-- Table picker: always available when entering the menu. --%>
                            <form method="post" action="${ctx}/table/select" class="table-pick">
                                <label for="tableId">Table</label>
                                <select class="select" id="tableId" name="tableId">
                                    <option value="">Choose a table&hellip;</option>
                                    <c:forEach var="t" items="${tables}">
                                        <option value="${t.tableId}" ${not empty table and t.tableId eq table.tableId ? 'selected' : ''}>
                                            <c:out value="${t.tableNumber}"/> &middot; <c:out value="${t.capacity}"/> seats<c:if test="${not empty t.status}"> &middot; <c:out value="${t.status}"/></c:if>
                                        </option>
                                    </c:forEach>
                                </select>
                                <button type="submit" class="qbtn qbtn--ink qbtn--sm">
                                    <c:out value="${empty table ? 'Select table' : 'Change table'}"/>
                                </button>
                                <c:if test="${not empty table}">
                                    <span class="table-pick__hint">Seated at <b class="strong"><c:out value="${table.tableNumber}"/></b></span>
                                </c:if>
                            </form>

                            <c:choose>
                                <c:when test="${empty categories}">
                                    <div class="empty-state">
                                        <p class="h-lg">The menu is empty</p>
                                        <p>No dishes are available right now. Please ask a member of staff.</p>
                                    </div>
                                </c:when>
                                <c:otherwise>

                                    <%-- Search + category filters (progressive: plain anchors without JS). --%>
                                    <div class="toolbar">
                                        <div class="search">
                                            <span class="search__icon" aria-hidden="true">
                                                <svg width="16" height="16" viewBox="0 0 16 16" fill="none">
                                                    <circle cx="7" cy="7" r="4.5" stroke="currentColor" stroke-width="1.6"/>
                                                    <path d="M10.5 10.5L14 14" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>
                                                </svg>
                                            </span>
                                            <label class="sr-only" for="menuSearch">Search the menu</label>
                                            <input class="input" id="menuSearch" type="search" placeholder="Search dishes&hellip;" autocomplete="off">
                                        </div>
                                        <div class="chip-row" id="menuFilters">
                                            <a class="chip is-active" href="#menu-top" data-cat="all">All</a>
                                            <c:forEach var="cat" items="${categories}">
                                                <a class="chip" href="#cat-${cat.categoryId}" data-cat="${cat.categoryId}"><c:out value="${cat.categoryName}"/></a>
                                            </c:forEach>
                                        </div>
                                    </div>

                                    <div id="menu-top">
                                        <c:forEach var="cat" items="${categories}">
                                            <c:set var="items" value="${menu[cat.categoryId]}"/>
                                            <section class="menu-section" id="cat-${cat.categoryId}" data-cat="${cat.categoryId}">
                                                <div class="menu-section__head">
                                                    <h2 class="h-lg"><c:out value="${cat.categoryName}"/></h2>
                                                    <span class="menu-section__count">${items.size()} dishes</span>
                                                </div>

                                                <div class="food-grid">
                                                    <c:forEach var="item" items="${items}">
                                                        <article class="food-card">
                                                            <a class="food-card__media ${empty item.imageUrl ? 'food-card__media--empty' : ''}"
                                                               href="${ctx}/food?id=${item.foodId}"
                                                               aria-label="View <c:out value='${item.foodName}'/>">
                                                                <c:if test="${not empty item.imageUrl}">
                                                                    <img src="<c:out value='${item.imageUrl}'/>" alt="<c:out value='${item.foodName}'/>" loading="lazy"/>
                                                                </c:if>
                                                            </a>
                                                            <div class="food-card__body">
                                                                <a href="${ctx}/food?id=${item.foodId}" class="food-card__name"><c:out value="${item.foodName}"/></a>
                                                                <c:if test="${not empty item.description}">
                                                                    <p class="food-card__desc"><c:out value="${item.description}"/></p>
                                                                </c:if>
                                                            </div>
                                                            <div class="food-card__foot">
                                                                <span class="price"><fmt:formatNumber value="${item.price}" type="number" groupingUsed="true"/> &#273;</span>
                                                                <form method="post" action="${ctx}/cart" class="food-card__add">
                                                                    <input type="hidden" name="action" value="add"/>
                                                                    <input type="hidden" name="id" value="${item.foodId}"/>
                                                                    <label class="sr-only" for="qty-${item.foodId}">Quantity of <c:out value="${item.foodName}"/></label>
                                                                    <input class="qty-input" id="qty-${item.foodId}" type="number" name="qty" value="1" min="1" step="1"/>
                                                                    <button type="submit" class="qbtn qbtn--ink qbtn--xs" ${empty table ? 'disabled' : ''}>Add</button>
                                                                </form>
                                                            </div>
                                                        </article>
                                                    </c:forEach>
                                                </div>
                                            </section>
                                        </c:forEach>

                                        <div class="empty-state d-none" id="menuNoResults">
                                            <p class="h-lg">No dishes found</p>
                                            <p>Try a different search term or pick another category.</p>
                                        </div>
                                    </div>

                                </c:otherwise>
                            </c:choose>
                        </div>

                        <%-- ============================ CART ========================= --%>
                        <aside class="cart-col" id="cart" aria-label="Your order">
                            <div class="cart-card">
                                <div class="cart-card__head">
                                    <div>
                                        <h2 class="h-lg">Your order</h2>
                                        <c:if test="${not empty table}">
                                            <span class="caption">Table <c:out value="${table.tableNumber}"/></span>
                                        </c:if>
                                    </div>
                                    <c:if test="${hasItems}">
                                        <span class="cart-count"><c:out value="${cart.totalQuantity}"/></span>
                                    </c:if>
                                </div>

                                <div class="cart-card__body">
                                    <c:if test="${empty table}">
                                        <div class="note">Select a table above to start adding dishes.</div>
                                    </c:if>

                                    <c:choose>
                                        <c:when test="${not hasItems}">
                                            <div class="cart-empty">
                                                <span class="cart-empty__mark" aria-hidden="true"></span>
                                                <p class="strong">No items yet</p>
                                                <p class="caption">Dishes you add will appear here.</p>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach var="item" items="${cart.items}">
                                                <div class="cart-line">
                                                    <div class="cart-line__head">
                                                        <div>
                                                            <div class="cart-line__name"><c:out value="${item.foodName}"/></div>
                                                            <div class="cart-line__unit">
                                                                <fmt:formatNumber value="${item.unitPrice}" type="number" groupingUsed="true"/> &#273; each
                                                            </div>
                                                        </div>
                                                        <span class="price nowrap"><fmt:formatNumber value="${item.lineTotal}" type="number" groupingUsed="true"/> &#273;</span>
                                                    </div>
                                                    <div class="cart-line__foot">
                                                        <%-- Each step is a plain form post, so it works without JS. --%>
                                                        <div class="qty-stepper">
                                                            <form method="post" action="${ctx}/cart">
                                                                <input type="hidden" name="action" value="update"/>
                                                                <input type="hidden" name="id" value="${item.foodId}"/>
                                                                <input type="hidden" name="qty" value="${item.quantity - 1}"/>
                                                                <button type="submit" class="qty-stepper__btn"
                                                                        aria-label="Decrease quantity of <c:out value='${item.foodName}'/>">&minus;</button>
                                                            </form>
                                                            <span class="qty-stepper__value"><c:out value="${item.quantity}"/></span>
                                                            <form method="post" action="${ctx}/cart">
                                                                <input type="hidden" name="action" value="update"/>
                                                                <input type="hidden" name="id" value="${item.foodId}"/>
                                                                <input type="hidden" name="qty" value="${item.quantity + 1}"/>
                                                                <button type="submit" class="qty-stepper__btn"
                                                                        aria-label="Increase quantity of <c:out value='${item.foodName}'/>">+</button>
                                                            </form>
                                                        </div>
                                                        <div class="cart-line__actions">
                                                            <form method="post" action="${ctx}/cart">
                                                                <input type="hidden" name="action" value="remove"/>
                                                                <input type="hidden" name="id" value="${item.foodId}"/>
                                                                <button type="submit" class="icon-btn"
                                                                        aria-label="Remove <c:out value='${item.foodName}'/>">
                                                                    <svg width="15" height="15" viewBox="0 0 16 16" fill="none" aria-hidden="true">
                                                                        <path d="M3 4.5h10M6.5 4.5V3.2h3v1.3M4.6 4.5l.6 8.1h5.6l.6-8.1M6.8 7v3.4M9.2 7v3.4"
                                                                              stroke="currentColor" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round"/>
                                                                    </svg>
                                                                </button>
                                                            </form>
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="cart-card__foot">
                                    <div class="summary-line">
                                        <span>Items</span>
                                        <span class="strong"><c:out value="${hasItems ? cart.totalQuantity : 0}"/></span>
                                    </div>
                                    <div class="summary-line summary-line--total">
                                        <span>Total</span>
                                        <span class="price"><fmt:formatNumber value="${hasItems ? cart.total : 0}" type="number" groupingUsed="true"/> &#273;</span>
                                    </div>

                                    <form method="post" action="${ctx}/order/submit" class="mt-3">
                                        <button type="submit" class="qbtn qbtn--accent qbtn--block"
                                                ${empty table or not hasItems ? 'disabled' : ''}>Submit Order</button>
                                    </form>
                                    <form method="post" action="${ctx}/cart" class="mt-2">
                                        <input type="hidden" name="action" value="clear"/>
                                        <button type="submit" class="qbtn qbtn--outline qbtn--block"
                                                ${not hasItems ? 'disabled' : ''}>Clear Cart</button>
                                    </form>

                                    <form method="post" action="${ctx}/assistance" class="btn-row mt-3">
                                        <button type="submit" name="type" value="call" class="qbtn qbtn--cloud qbtn--sm"
                                                ${empty table ? 'disabled' : ''}>Call Staff</button>
                                        <button type="submit" name="type" value="bill" class="qbtn qbtn--cloud qbtn--sm"
                                                ${empty table ? 'disabled' : ''}>Request Bill</button>
                                    </form>
                                </div>
                            </div>
                        </aside>

                    </div>
                </div>
            </main>

            <%-- Mobile-only: jump straight to the cart card. --%>
            <c:if test="${hasItems}">
                <div class="cart-jump">
                    <span class="cart-jump__meta">
                        <span class="cart-jump__label"><c:out value="${cart.totalQuantity}"/> item(s) in cart</span>
                        <span class="cart-jump__total"><fmt:formatNumber value="${cart.total}" type="number" groupingUsed="true"/> &#273;</span>
                    </span>
                    <a class="qbtn qbtn--sm" href="#cart">View cart</a>
                </div>
            </c:if>
        </div>

        <script>
            /* Client-side menu search + category filter. The page is fully usable
               without this: the chips fall back to in-page anchors. */
            (function () {
                var search = document.getElementById('menuSearch');
                var filters = document.getElementById('menuFilters');
                var empty = document.getElementById('menuNoResults');
                if (!search || !filters) return;

                var sections = Array.prototype.slice.call(document.querySelectorAll('.menu-section'));
                var activeCat = 'all';

                function apply() {
                    var term = search.value.trim().toLowerCase();
                    var shown = 0;

                    sections.forEach(function (section) {
                        var inCat = activeCat === 'all' || section.getAttribute('data-cat') === activeCat;
                        var visibleCards = 0;

                        Array.prototype.forEach.call(section.querySelectorAll('.food-card'), function (card) {
                            var name = (card.querySelector('.food-card__name') || {}).textContent || '';
                            var desc = (card.querySelector('.food-card__desc') || {}).textContent || '';
                            var match = !term || (name + ' ' + desc).toLowerCase().indexOf(term) > -1;
                            card.style.display = match ? '' : 'none';
                            if (match) visibleCards++;
                        });

                        var show = inCat && visibleCards > 0;
                        section.style.display = show ? '' : 'none';
                        shown += show ? visibleCards : 0;
                    });

                    if (empty) empty.classList.toggle('d-none', shown > 0);
                }

                search.addEventListener('input', apply);

                filters.addEventListener('click', function (e) {
                    var chip = e.target.closest('.chip');
                    if (!chip) return;
                    e.preventDefault();
                    Array.prototype.forEach.call(filters.querySelectorAll('.chip'), function (c) {
                        c.classList.toggle('is-active', c === chip);
                    });
                    activeCat = chip.getAttribute('data-cat');
                    apply();
                });
            })();
        </script>
    </body>
</html>
