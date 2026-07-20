<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Food item management. Attributes:
      foods      : List<FoodItem>
      categories : List<Category>   (for the category dropdown + name lookup)
      editFood   : FoodItem (optional, when ?edit={id})
    Query flags: msg=added|updated|deleted|toggled ; err=name|price|category|inuse|save
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Manage Food Items</title>
    </head>
    <body>
        <p><a href="${ctx}/admin/home">&larr; Admin home</a></p>
        <h2>Manage Food Items</h2>

        <c:choose>
            <c:when test="${param.msg eq 'added'}"><p style="color:green;">Food item added.</p></c:when>
            <c:when test="${param.msg eq 'updated'}"><p style="color:green;">Food item updated.</p></c:when>
            <c:when test="${param.msg eq 'deleted'}"><p style="color:green;">Food item deleted.</p></c:when>
            <c:when test="${param.msg eq 'toggled'}"><p style="color:green;">Availability updated.</p></c:when>
            <c:when test="${param.err eq 'name'}"><p style="color:red;">Food name is required.</p></c:when>
            <c:when test="${param.err eq 'price'}"><p style="color:red;">Price must be a number greater than zero.</p></c:when>
            <c:when test="${param.err eq 'category'}"><p style="color:red;">Please choose a valid category.</p></c:when>
            <c:when test="${param.err eq 'inuse'}"><p style="color:red;">Cannot delete: this item appears in order history. Disable it instead.</p></c:when>
            <c:when test="${param.err eq 'save'}"><p style="color:red;">Operation failed.</p></c:when>
        </c:choose>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr><th>ID</th><th>Name</th><th>Category</th><th>Price</th><th>Available</th><th>Actions</th></tr>
            <c:forEach var="f" items="${foods}">
                <tr>
                    <td><c:out value="${f.foodId}"/></td>
                    <td><c:out value="${f.foodName}"/></td>
                    <td>
                        <c:forEach var="cat" items="${categories}">
                            <c:if test="${cat.categoryId eq f.categoryId}"><c:out value="${cat.categoryName}"/></c:if>
                        </c:forEach>
                    </td>
                    <td><fmt:formatNumber value="${f.price}" type="number" groupingUsed="true"/> &#273;</td>
                    <td><c:out value="${f.available ? 'Yes' : 'No'}"/></td>
                    <td>
                        <a href="${ctx}/admin/foods?edit=${f.foodId}">Edit</a>
                        <form method="post" action="${ctx}/admin/foods" style="display:inline;">
                            <input type="hidden" name="action" value="toggle"/>
                            <input type="hidden" name="id" value="${f.foodId}"/>
                            <button type="submit"><c:out value="${f.available ? 'Disable' : 'Enable'}"/></button>
                        </form>
                        <form method="post" action="${ctx}/admin/foods" style="display:inline;"
                              onsubmit="return confirm('Delete this food item?');">
                            <input type="hidden" name="action" value="delete"/>
                            <input type="hidden" name="id" value="${f.foodId}"/>
                            <button type="submit">Delete</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </table>

        <h3><c:out value="${empty editFood ? 'Add Food Item' : 'Edit Food Item'}"/></h3>
        <form method="post" action="${ctx}/admin/foods">
            <input type="hidden" name="action" value="save"/>
            <input type="hidden" name="id" value="${empty editFood ? 0 : editFood.foodId}"/>
            <p>Name:
                <input type="text" name="foodName" value="<c:out value='${editFood.foodName}'/>"/>
            </p>
            <p>Category:
                <select name="categoryId">
                    <c:forEach var="cat" items="${categories}">
                        <option value="${cat.categoryId}"
                            <c:if test="${not empty editFood and editFood.categoryId eq cat.categoryId}">selected</c:if>>
                            <c:out value="${cat.categoryName}"/>
                        </option>
                    </c:forEach>
                </select>
            </p>
            <p>Price:
                <input type="text" name="price" value="<c:out value='${editFood.price}'/>"/>
            </p>
            <p>Description:
                <input type="text" name="description" size="40" value="<c:out value='${editFood.description}'/>"/>
            </p>
            <p>Image URL:
                <input type="text" name="imageUrl" size="40" value="<c:out value='${editFood.imageUrl}'/>"/>
            </p>
            <p>
                <label>
                    <input type="checkbox" name="isAvailable"
                           <c:if test="${empty editFood or editFood.available}">checked</c:if>/>
                    Available
                </label>
            </p>
            <button type="submit"><c:out value="${empty editFood ? 'Add' : 'Save'}"/></button>
            <c:if test="${not empty editFood}">
                <a href="${ctx}/admin/foods">Cancel</a>
            </c:if>
        </form>
    </body>
</html>
