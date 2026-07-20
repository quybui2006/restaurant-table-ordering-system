<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Category management. Attributes:
      categories   : List<Category>
      editCategory : Category (optional, when ?edit={id})
    Query flags: msg=added|updated|deleted ; err=name|dup|inuse|delete|save
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Manage Categories</title>
    </head>
    <body>
        <p><a href="${ctx}/admin/home">&larr; Admin home</a></p>
        <h2>Manage Categories</h2>

        <c:choose>
            <c:when test="${param.msg eq 'added'}"><p style="color:green;">Category added.</p></c:when>
            <c:when test="${param.msg eq 'updated'}"><p style="color:green;">Category updated.</p></c:when>
            <c:when test="${param.msg eq 'deleted'}"><p style="color:green;">Category deleted.</p></c:when>
            <c:when test="${param.err eq 'name'}"><p style="color:red;">Category name is required.</p></c:when>
            <c:when test="${param.err eq 'dup'}"><p style="color:red;">A category with that name already exists.</p></c:when>
            <c:when test="${param.err eq 'inuse'}"><p style="color:red;">Cannot delete: food items still use this category.</p></c:when>
            <c:when test="${param.err eq 'delete' or param.err eq 'save'}"><p style="color:red;">Operation failed.</p></c:when>
        </c:choose>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr><th>ID</th><th>Name</th><th>Description</th><th>Active</th><th>Actions</th></tr>
            <c:forEach var="cat" items="${categories}">
                <tr>
                    <td><c:out value="${cat.categoryId}"/></td>
                    <td><c:out value="${cat.categoryName}"/></td>
                    <td><c:out value="${cat.description}"/></td>
                    <td><c:out value="${cat.active ? 'Yes' : 'No'}"/></td>
                    <td>
                        <a href="${ctx}/admin/categories?edit=${cat.categoryId}">Edit</a>
                        <form method="post" action="${ctx}/admin/categories" style="display:inline;"
                              onsubmit="return confirm('Delete this category?');">
                            <input type="hidden" name="action" value="delete"/>
                            <input type="hidden" name="id" value="${cat.categoryId}"/>
                            <button type="submit">Delete</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </table>

        <h3><c:out value="${empty editCategory ? 'Add Category' : 'Edit Category'}"/></h3>
        <form method="post" action="${ctx}/admin/categories">
            <input type="hidden" name="action" value="save"/>
            <input type="hidden" name="id" value="${empty editCategory ? 0 : editCategory.categoryId}"/>
            <p>
                Name:
                <input type="text" name="categoryName" value="<c:out value='${editCategory.categoryName}'/>"/>
            </p>
            <p>
                Description:
                <input type="text" name="description" size="40" value="<c:out value='${editCategory.description}'/>"/>
            </p>
            <p>
                <label>
                    <input type="checkbox" name="isActive"
                           <c:if test="${empty editCategory or editCategory.active}">checked</c:if>/>
                    Active
                </label>
            </p>
            <button type="submit"><c:out value="${empty editCategory ? 'Add' : 'Save'}"/></button>
            <c:if test="${not empty editCategory}">
                <a href="${ctx}/admin/categories">Cancel</a>
            </c:if>
        </form>
    </body>
</html>
