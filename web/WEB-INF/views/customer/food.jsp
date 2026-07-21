<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Food details. Attributes:
      food  : FoodItem (may be null if not found)
      error : optional message
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="menu"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; <c:out value="${empty food ? 'Dish' : food.foodName}"/></title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/customer/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/menu" class="link--back mb-4">&larr; Back to menu</a>

                    <c:if test="${not empty error}">
                        <div class="note note--error"><c:out value="${error}"/></div>
                    </c:if>

                    <c:choose>
                        <c:when test="${empty food}">
                            <div class="empty-state">
                                <p class="h-lg">No item to display</p>
                                <p>This dish may have been removed. <a class="link" href="${ctx}/menu">Return to the menu</a>.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="split mt-3">
                                <div class="food-card__media ${empty food.imageUrl ? 'food-card__media--empty' : ''}" style="aspect-ratio:4/5;">
                                    <c:choose>
                                        <c:when test="${not empty food.imageUrl}">
                                            <img src="<c:out value='${food.imageUrl}'/>" alt="<c:out value='${food.foodName}'/>"/>
                                        </c:when>
                                        <c:otherwise>QDQ</c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="panel">
                                    <p class="eyebrow">QDQ Kitchen</p>
                                    <h1 class="h-xl mb-3"><c:out value="${food.foodName}"/></h1>
                                    <p class="price price--lg mb-4">
                                        <fmt:formatNumber value="${food.price}" type="number" groupingUsed="true"/> &#273;
                                    </p>

                                    <c:if test="${not empty food.description}">
                                        <p class="lead mb-4"><c:out value="${food.description}"/></p>
                                    </c:if>

                                    <c:choose>
                                        <c:when test="${food.available}">
                                            <form method="post" action="${ctx}/cart" class="stack">
                                                <input type="hidden" name="action" value="add"/>
                                                <input type="hidden" name="id" value="${food.foodId}"/>
                                                <div class="btn-row">
                                                    <div class="field" style="margin:0;">
                                                        <label for="qty" class="caption-sm">Quantity</label>
                                                        <input class="qty-input" id="qty" type="number" name="qty" value="1" min="1"/>
                                                    </div>
                                                </div>
                                                <button type="submit" class="qbtn qbtn--ink qbtn--block">Add to cart</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="note">Currently unavailable. Please choose another dish from the <a class="link" href="${ctx}/menu">menu</a>.</div>
                                        </c:otherwise>
                                    </c:choose>

                                    <ul class="hub-list mt-4">
                                        <li class="hub-row" style="cursor:default;">
                                            <span><span class="hub-row__title" style="font-size:16px;">Freshly prepared</span><span class="hub-row__desc">Cooked to order by our kitchen team.</span></span>
                                        </li>
                                        <li class="hub-row" style="cursor:default;">
                                            <span><span class="hub-row__title" style="font-size:16px;">Served to your table</span><span class="hub-row__desc">No queue &mdash; we bring it to you.</span></span>
                                        </li>
                                    </ul>
                                </div>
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
