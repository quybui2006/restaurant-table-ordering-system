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
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Menu</title>
    </head>
    <body>
        <h2>Menu &ndash; Table <c:out value="${sessionScope.customerTable.tableNumber}"/></h2>

        <p>
            <a href="${ctx}/cart">View Cart</a>
            <c:if test="${not empty sessionScope.cart and not empty sessionScope.cart.items}">
                (<c:out value="${sessionScope.cart.totalQuantity}"/> items,
                <fmt:formatNumber value="${sessionScope.cart.total}" type="number" groupingUsed="true"/> &#273;)
            </c:if>
            | <a href="${ctx}/order/status">Order Status</a>
        </p>

        <form method="post" action="${ctx}/assistance" style="margin-bottom:1em;">
            <button type="submit" name="type" value="call">Call Staff</button>
            <button type="submit" name="type" value="bill">Request Bill</button>
        </form>

        <hr/>

        <c:choose>
            <c:when test="${empty categories}">
                <p>The menu is currently empty.</p>
            </c:when>
            <c:otherwise>
                <c:forEach var="cat" items="${categories}">
                    <h3><c:out value="${cat.categoryName}"/></h3>
                    <c:if test="${not empty cat.description}">
                        <p style="color:gray;"><c:out value="${cat.description}"/></p>
                    </c:if>
                    <ul>
                        <c:forEach var="item" items="${menu[cat.categoryId]}">
                            <li>
                                <a href="${ctx}/food?id=${item.foodId}">
                                    <c:out value="${item.foodName}"/>
                                </a>
                                &mdash;
                                <fmt:formatNumber value="${item.price}" type="number" groupingUsed="true"/> &#273;
                                <form method="post" action="${ctx}/cart" style="display:inline;">
                                    <input type="hidden" name="action" value="add"/>
                                    <input type="hidden" name="id" value="${item.foodId}"/>
                                    <input type="number" name="qty" value="1" min="1" style="width:3em;"/>
                                    <button type="submit">Add</button>
                                </form>
                            </li>
                        </c:forEach>
                    </ul>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </body>
</html>
