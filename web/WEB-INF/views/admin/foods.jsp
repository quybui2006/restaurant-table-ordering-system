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
<c:set var="navActive" value="foods"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Manage Food Items</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/admin/home" class="link--back mb-3">&larr; Admin home</a>
                    <h1 class="section-title">Manage Food Items</h1>

                    <c:choose>
                        <c:when test="${param.msg eq 'added'}"><div class="note note--success">Food item added.</div></c:when>
                        <c:when test="${param.msg eq 'updated'}"><div class="note note--success">Food item updated.</div></c:when>
                        <c:when test="${param.msg eq 'deleted'}"><div class="note note--success">Food item deleted.</div></c:when>
                        <c:when test="${param.msg eq 'toggled'}"><div class="note note--success">Availability updated.</div></c:when>
                        <c:when test="${param.err eq 'name'}"><div class="note note--error">Food name is required.</div></c:when>
                        <c:when test="${param.err eq 'price'}"><div class="note note--error">Price must be a number greater than zero.</div></c:when>
                        <c:when test="${param.err eq 'category'}"><div class="note note--error">Please choose a valid category.</div></c:when>
                        <c:when test="${param.err eq 'inuse'}"><div class="note note--error">Cannot delete: this item appears in order history. Disable it instead.</div></c:when>
                        <c:when test="${param.err eq 'save'}"><div class="note note--error">Operation failed.</div></c:when>
                    </c:choose>

                    <div class="split">
                        <div class="panel">
                            <div class="qtable-wrap">
                                <table class="qtable">
                                    <thead>
                                        <tr><th>ID</th><th>Name</th><th>Category</th><th class="num">Price</th><th>Available</th><th>Actions</th></tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="f" items="${foods}">
                                            <tr>
                                                <td class="muted"><c:out value="${f.foodId}"/></td>
                                                <td class="strong"><c:out value="${f.foodName}"/></td>
                                                <td class="muted">
                                                    <c:forEach var="cat" items="${categories}">
                                                        <c:if test="${cat.categoryId eq f.categoryId}"><c:out value="${cat.categoryName}"/></c:if>
                                                    </c:forEach>
                                                </td>
                                                <td class="num"><fmt:formatNumber value="${f.price}" type="number" groupingUsed="true"/> &#273;</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${f.available}"><span class="badge-status badge-status--ok">Yes</span></c:when>
                                                        <c:otherwise><span class="badge-status badge-status--busy">No</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="actions">
                                                    <a href="${ctx}/admin/foods?edit=${f.foodId}" class="qbtn qbtn--cloud qbtn--xs">Edit</a>
                                                    <form method="post" action="${ctx}/admin/foods" style="margin:0;">
                                                        <input type="hidden" name="action" value="toggle"/>
                                                        <input type="hidden" name="id" value="${f.foodId}"/>
                                                        <button type="submit" class="qbtn qbtn--outline qbtn--xs"><c:out value="${f.available ? 'Disable' : 'Enable'}"/></button>
                                                    </form>
                                                    <form method="post" action="${ctx}/admin/foods" style="margin:0;"
                                                          onsubmit="return confirm('Delete this food item?');">
                                                        <input type="hidden" name="action" value="delete"/>
                                                        <input type="hidden" name="id" value="${f.foodId}"/>
                                                        <button type="submit" class="qbtn qbtn--danger qbtn--xs">Delete</button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <aside class="form-card">
                            <p class="eyebrow"><c:out value="${empty editFood ? 'Add food item' : 'Edit food item'}"/></p>
                            <form method="post" action="${ctx}/admin/foods">
                                <input type="hidden" name="action" value="save"/>
                                <input type="hidden" name="id" value="${empty editFood ? 0 : editFood.foodId}"/>
                                <div class="field">
                                    <label for="foodName">Name</label>
                                    <input class="input" id="foodName" type="text" name="foodName" value="<c:out value='${editFood.foodName}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="categoryId">Category</label>
                                    <select class="select" id="categoryId" name="categoryId">
                                        <c:forEach var="cat" items="${categories}">
                                            <option value="${cat.categoryId}"
                                                <c:if test="${not empty editFood and editFood.categoryId eq cat.categoryId}">selected</c:if>>
                                                <c:out value="${cat.categoryName}"/>
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="field">
                                    <label for="price">Price</label>
                                    <input class="input" id="price" type="text" name="price" value="<c:out value='${editFood.price}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="foodDescription">Description</label>
                                    <input class="input" id="foodDescription" type="text" name="description" value="<c:out value='${editFood.description}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="imageUrl">Image URL</label>
                                    <input class="input" id="imageUrl" type="text" name="imageUrl" value="<c:out value='${editFood.imageUrl}'/>"/>
                                </div>
                                <div class="field">
                                    <label class="check">
                                        <input type="checkbox" name="isAvailable"
                                               <c:if test="${empty editFood or editFood.available}">checked</c:if>/>
                                        Available
                                    </label>
                                </div>
                                <div class="btn-row">
                                    <button type="submit" class="qbtn qbtn--ink"><c:out value="${empty editFood ? 'Add' : 'Save'}"/></button>
                                    <c:if test="${not empty editFood}">
                                        <a href="${ctx}/admin/foods" class="qbtn qbtn--outline">Cancel</a>
                                    </c:if>
                                </div>
                            </form>
                        </aside>
                    </div>
                </div>
            </main>

            <footer class="site-footer">
                <div class="container-qdq site-footer__inner">
                    <div class="footer-fine" style="border:none;margin:0;padding:0;">
                        <span>&copy; QDQ Kitchen &middot; Admin Console</span>
                        <a class="link" href="${ctx}/logout">Logout</a>
                    </div>
                </div>
            </footer>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
