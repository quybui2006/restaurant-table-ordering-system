<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    login.jsp - Staff/Admin login form. A single centered card, nothing else.
    Posts to /login (LoginServlet). On failure, LoginServlet forwards back here
    with request attributes "error" and "username".
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Sign In</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <main class="auth-solo">
            <div class="auth-card">
                <h1 class="h-xl">Sign in</h1>
                <p class="caption mb-4">Enter your credentials to continue.</p>

                <c:if test="${not empty error}">
                    <div class="note note--error" role="alert"><c:out value="${error}"/></div>
                </c:if>

                <form method="post" action="${ctx}/login">
                    <div class="field">
                        <label for="username">Username</label>
                        <input class="input" id="username" type="text" name="username"
                               value="<c:out value='${username}'/>"
                               autofocus autocomplete="username" required/>
                    </div>
                    <div class="field">
                        <label for="password">Password</label>
                        <input class="input" id="password" type="password" name="password"
                               autocomplete="current-password" required/>
                    </div>
                    <button type="submit" class="qbtn qbtn--ink qbtn--block mt-3">Sign In</button>
                </form>
            </div>
        </main>
    </body>
</html>
