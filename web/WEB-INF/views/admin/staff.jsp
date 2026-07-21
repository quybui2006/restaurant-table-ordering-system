<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Staff / account management. Attributes:
      accounts   : List<Account>
      roles      : List<Role>            (for the role dropdown)
      roleNames  : Map<Integer,String>   (role_id -> role_name)
      editAccount: Account (optional, when ?edit={id})
    Query flags: msg=added|updated|toggled ;
                 err=required|dup|role|password|self|admin|save
    NOTE (demo): passwords are stored/shown as plaintext by project scope.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navActive" value="staff"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Manage Staff</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/admin/home" class="link--back mb-3">&larr; Admin home</a>
                    <h1 class="section-title">Manage Staff Accounts</h1>

                    <c:choose>
                        <c:when test="${param.msg eq 'added'}"><div class="note note--success">Account added.</div></c:when>
                        <c:when test="${param.msg eq 'updated'}"><div class="note note--success">Account updated.</div></c:when>
                        <c:when test="${param.msg eq 'toggled'}"><div class="note note--success">Account status changed.</div></c:when>
                        <c:when test="${param.err eq 'required'}"><div class="note note--error">Username and full name are required.</div></c:when>
                        <c:when test="${param.err eq 'dup'}"><div class="note note--error">That username is already taken.</div></c:when>
                        <c:when test="${param.err eq 'role'}"><div class="note note--error">Please choose a valid role.</div></c:when>
                        <c:when test="${param.err eq 'password'}"><div class="note note--error">A password is required for a new account.</div></c:when>
                        <c:when test="${param.err eq 'self'}"><div class="note note--error">You cannot deactivate your own account.</div></c:when>
                        <c:when test="${param.err eq 'admin'}"><div class="note note--error">Admin accounts cannot be deactivated.</div></c:when>
                        <c:when test="${param.err eq 'save'}"><div class="note note--error">Operation failed.</div></c:when>
                    </c:choose>

                    <div class="split">
                        <div class="panel">
                            <div class="qtable-wrap">
                                <table class="qtable">
                                    <thead>
                                        <tr><th>ID</th><th>Username</th><th>Full name</th><th>Role</th><th>Active</th><th>Created</th><th>Actions</th></tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="a" items="${accounts}">
                                            <tr>
                                                <td class="muted"><c:out value="${a.accountId}"/></td>
                                                <td class="strong"><c:out value="${a.username}"/></td>
                                                <td><c:out value="${a.fullName}"/></td>
                                                <td><span class="badge-status"><c:out value="${roleNames[a.roleId]}"/></span></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${a.active}"><span class="badge-status badge-status--ok">Yes</span></c:when>
                                                        <c:otherwise><span class="badge-status badge-status--busy">No</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="muted"><fmt:formatDate value="${a.createdAt}" pattern="yyyy-MM-dd"/></td>
                                                <td class="actions">
                                                    <a href="${ctx}/admin/staff?edit=${a.accountId}" class="qbtn qbtn--cloud qbtn--xs">Edit</a>
                                                    <form method="post" action="${ctx}/admin/staff" style="margin:0;">
                                                        <input type="hidden" name="action" value="toggle"/>
                                                        <input type="hidden" name="id" value="${a.accountId}"/>
                                                        <button type="submit" class="qbtn qbtn--outline qbtn--xs"><c:out value="${a.active ? 'Deactivate' : 'Activate'}"/></button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <aside class="form-card">
                            <p class="eyebrow"><c:out value="${empty editAccount ? 'Add account' : 'Edit account'}"/></p>
                            <form method="post" action="${ctx}/admin/staff">
                                <input type="hidden" name="action" value="save"/>
                                <input type="hidden" name="id" value="${empty editAccount ? 0 : editAccount.accountId}"/>
                                <div class="field">
                                    <label for="username">Username</label>
                                    <input class="input" id="username" type="text" name="username" value="<c:out value='${editAccount.username}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="fullName">Full name</label>
                                    <input class="input" id="fullName" type="text" name="fullName" value="<c:out value='${editAccount.fullName}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="password">Password</label>
                                    <input class="input" id="password" type="text" name="password" value="<c:out value='${editAccount.passwordHash}'/>"/>
                                    <c:if test="${not empty editAccount}"><span class="caption-sm muted">Leave unchanged to keep the current password.</span></c:if>
                                </div>
                                <div class="field">
                                    <label for="roleId">Role</label>
                                    <select class="select" id="roleId" name="roleId">
                                        <c:forEach var="r" items="${roles}">
                                            <option value="${r.roleId}"
                                                <c:if test="${not empty editAccount and editAccount.roleId eq r.roleId}">selected</c:if>>
                                                <c:out value="${r.roleName}"/>
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="field">
                                    <label class="check">
                                        <input type="checkbox" name="isActive"
                                               <c:if test="${empty editAccount or editAccount.active}">checked</c:if>/>
                                        Active
                                    </label>
                                </div>
                                <div class="btn-row">
                                    <button type="submit" class="qbtn qbtn--ink"><c:out value="${empty editAccount ? 'Add' : 'Save'}"/></button>
                                    <c:if test="${not empty editAccount}">
                                        <a href="${ctx}/admin/staff" class="qbtn qbtn--outline">Cancel</a>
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
