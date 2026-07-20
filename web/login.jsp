<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    login.jsp - Staff/Admin login form.
    Posts to /login (LoginServlet). On failure, LoginServlet forwards back here
    with request attributes "error" and "username".
--%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Login</title>
    </head>
    <body>
        <h2>QDQ - Staff / Admin Login</h2>

        <c:if test="${not empty error}">
            <p style="color:red;"><c:out value="${error}"/></p>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/login">
            <p>
                <label>Username:</label><br/>
                <input type="text" name="username"
                       value="<c:out value='${username}'/>"
                       autofocus/>
            </p>
            <p>
                <label>Password:</label><br/>
                <input type="password" name="password"/>
            </p>
            <p>
                <button type="submit">Login</button>
            </p>
        </form>
    </body>
</html>
