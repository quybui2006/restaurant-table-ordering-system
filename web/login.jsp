<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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

        <% if (request.getAttribute("error") != null) { %>
            <p style="color:red;"><%= request.getAttribute("error") %></p>
        <% } %>

        <form method="post" action="${pageContext.request.contextPath}/login">
            <p>
                <label>Username:</label><br/>
                <input type="text" name="username"
                       value="<%= request.getAttribute("username") == null ? "" : request.getAttribute("username") %>"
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
