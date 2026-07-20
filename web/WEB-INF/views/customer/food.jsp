<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Food details. Attributes:
      food  : FoodItem (may be null if not found)
      error : optional message
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Food details</title>
    </head>
    <body>
        <p><a href="${ctx}/menu">&larr; Back to menu</a></p>

        <c:if test="${not empty error}">
            <p style="color:red;"><c:out value="${error}"/></p>
        </c:if>

        <c:choose>
            <c:when test="${empty food}">
                <p>No item to display.</p>
            </c:when>
            <c:otherwise>
                <h2><c:out value="${food.foodName}"/></h2>
                <c:if test="${not empty food.imageUrl}">
                    <p><img src="<c:out value='${food.imageUrl}'/>" alt="" style="max-width:300px;"/></p>
                </c:if>
                <p><c:out value="${food.description}"/></p>
                <p><strong>
                    <fmt:formatNumber value="${food.price}" type="number" groupingUsed="true"/> &#273;
                </strong></p>

                <c:choose>
                    <c:when test="${food.available}">
                        <form method="post" action="${ctx}/cart">
                            <input type="hidden" name="action" value="add"/>
                            <input type="hidden" name="id" value="${food.foodId}"/>
                            <label>Quantity:
                                <input type="number" name="qty" value="1" min="1" style="width:4em;"/>
                            </label>
                            <button type="submit">Add to cart</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <p style="color:gray;">Currently unavailable.</p>
                    </c:otherwise>
                </c:choose>
            </c:otherwise>
        </c:choose>
    </body>
</html>
