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
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Manage Staff</title>
    </head>
    <body>
        <p><a href="${ctx}/admin/home">&larr; Admin home</a></p>
        <h2>Manage Staff Accounts</h2>

        <c:choose>
            <c:when test="${param.msg eq 'added'}"><p style="color:green;">Account added.</p></c:when>
            <c:when test="${param.msg eq 'updated'}"><p style="color:green;">Account updated.</p></c:when>
            <c:when test="${param.msg eq 'toggled'}"><p style="color:green;">Account status changed.</p></c:when>
            <c:when test="${param.err eq 'required'}"><p style="color:red;">Username and full name are required.</p></c:when>
            <c:when test="${param.err eq 'dup'}"><p style="color:red;">That username is already taken.</p></c:when>
            <c:when test="${param.err eq 'role'}"><p style="color:red;">Please choose a valid role.</p></c:when>
            <c:when test="${param.err eq 'password'}"><p style="color:red;">A password is required for a new account.</p></c:when>
            <c:when test="${param.err eq 'self'}"><p style="color:red;">You cannot deactivate your own account.</p></c:when>
            <c:when test="${param.err eq 'admin'}"><p style="color:red;">Admin accounts cannot be deactivated.</p></c:when>
            <c:when test="${param.err eq 'save'}"><p style="color:red;">Operation failed.</p></c:when>
        </c:choose>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr><th>ID</th><th>Username</th><th>Full name</th><th>Role</th><th>Active</th><th>Created</th><th>Actions</th></tr>
            <c:forEach var="a" items="${accounts}">
                <tr>
                    <td><c:out value="${a.accountId}"/></td>
                    <td><c:out value="${a.username}"/></td>
                    <td><c:out value="${a.fullName}"/></td>
                    <td><c:out value="${roleNames[a.roleId]}"/></td>
                    <td><c:out value="${a.active ? 'Yes' : 'No'}"/></td>
                    <td><fmt:formatDate value="${a.createdAt}" pattern="yyyy-MM-dd"/></td>
                    <td>
                        <a href="${ctx}/admin/staff?edit=${a.accountId}">Edit</a>
                        <form method="post" action="${ctx}/admin/staff" style="display:inline;">
                            <input type="hidden" name="action" value="toggle"/>
                            <input type="hidden" name="id" value="${a.accountId}"/>
                            <button type="submit"><c:out value="${a.active ? 'Deactivate' : 'Activate'}"/></button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </table>

        <h3><c:out value="${empty editAccount ? 'Add Account' : 'Edit Account'}"/></h3>
        <form method="post" action="${ctx}/admin/staff">
            <input type="hidden" name="action" value="save"/>
            <input type="hidden" name="id" value="${empty editAccount ? 0 : editAccount.accountId}"/>
            <p>Username:
                <input type="text" name="username" value="<c:out value='${editAccount.username}'/>"/>
            </p>
            <p>Full name:
                <input type="text" name="fullName" value="<c:out value='${editAccount.fullName}'/>"/>
            </p>
            <p>Password:
                <input type="text" name="password" value="<c:out value='${editAccount.passwordHash}'/>"/>
                <c:if test="${not empty editAccount}"><small>(leave unchanged to keep the current password)</small></c:if>
            </p>
            <p>Role:
                <select name="roleId">
                    <c:forEach var="r" items="${roles}">
                        <option value="${r.roleId}"
                            <c:if test="${not empty editAccount and editAccount.roleId eq r.roleId}">selected</c:if>>
                            <c:out value="${r.roleName}"/>
                        </option>
                    </c:forEach>
                </select>
            </p>
            <p>
                <label>
                    <input type="checkbox" name="isActive"
                           <c:if test="${empty editAccount or editAccount.active}">checked</c:if>/>
                    Active
                </label>
            </p>
            <button type="submit"><c:out value="${empty editAccount ? 'Add' : 'Save'}"/></button>
            <c:if test="${not empty editAccount}">
                <a href="${ctx}/admin/staff">Cancel</a>
            </c:if>
        </form>
    </body>
</html>
