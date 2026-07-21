<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Category management. Attributes:
      categories   : List<Category>
      editCategory : Category (optional, when ?edit={id})
    Query flags: msg=added|updated|deleted ; err=name|dup|inuse|delete|save
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="categories"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Manage Categories</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/admin/home" class="link--back mb-3">&larr; Admin home</a>
                    <h1 class="section-title">Manage Categories</h1>

                    <c:choose>
                        <c:when test="${param.msg eq 'added'}"><div class="note note--success">Category added.</div></c:when>
                        <c:when test="${param.msg eq 'updated'}"><div class="note note--success">Category updated.</div></c:when>
                        <c:when test="${param.msg eq 'deleted'}"><div class="note note--success">Category deleted.</div></c:when>
                        <c:when test="${param.err eq 'name'}"><div class="note note--error">Category name is required.</div></c:when>
                        <c:when test="${param.err eq 'dup'}"><div class="note note--error">A category with that name already exists.</div></c:when>
                        <c:when test="${param.err eq 'inuse'}"><div class="note note--error">Cannot delete: food items still use this category.</div></c:when>
                        <c:when test="${param.err eq 'delete' or param.err eq 'save'}"><div class="note note--error">Operation failed.</div></c:when>
                    </c:choose>

                    <div class="split">
                        <div class="panel">
                            <div class="qtable-wrap">
                                <table class="qtable">
                                    <thead>
                                        <tr><th>ID</th><th>Name</th><th>Description</th><th>Active</th><th>Actions</th></tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="cat" items="${categories}">
                                            <tr>
                                                <td class="muted"><c:out value="${cat.categoryId}"/></td>
                                                <td class="strong"><c:out value="${cat.categoryName}"/></td>
                                                <td class="muted"><c:out value="${cat.description}"/></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${cat.active}"><span class="badge-status badge-status--ok">Yes</span></c:when>
                                                        <c:otherwise><span class="badge-status">No</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="actions">
                                                    <a href="${ctx}/admin/categories?edit=${cat.categoryId}" class="qbtn qbtn--cloud qbtn--xs">Edit</a>
                                                    <form method="post" action="${ctx}/admin/categories" style="margin:0;"
                                                          onsubmit="return confirm('Delete this category?');">
                                                        <input type="hidden" name="action" value="delete"/>
                                                        <input type="hidden" name="id" value="${cat.categoryId}"/>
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
                            <p class="eyebrow"><c:out value="${empty editCategory ? 'Add category' : 'Edit category'}"/></p>
                            <form method="post" action="${ctx}/admin/categories">
                                <input type="hidden" name="action" value="save"/>
                                <input type="hidden" name="id" value="${empty editCategory ? 0 : editCategory.categoryId}"/>
                                <div class="field">
                                    <label for="categoryName">Name</label>
                                    <input class="input" id="categoryName" type="text" name="categoryName" value="<c:out value='${editCategory.categoryName}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="description">Description</label>
                                    <input class="input" id="description" type="text" name="description" value="<c:out value='${editCategory.description}'/>"/>
                                </div>
                                <div class="field">
                                    <label class="check">
                                        <input type="checkbox" name="isActive"
                                               <c:if test="${empty editCategory or editCategory.active}">checked</c:if>/>
                                        Active
                                    </label>
                                </div>
                                <div class="btn-row">
                                    <button type="submit" class="qbtn qbtn--ink"><c:out value="${empty editCategory ? 'Add' : 'Save'}"/></button>
                                    <c:if test="${not empty editCategory}">
                                        <a href="${ctx}/admin/categories" class="qbtn qbtn--outline">Cancel</a>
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
