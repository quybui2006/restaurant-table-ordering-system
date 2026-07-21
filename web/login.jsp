<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    login.jsp - Staff/Admin login form.
    Posts to /login (LoginServlet). On failure, LoginServlet forwards back here
    with request attributes "error" and "username".
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Sign In</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="auth-wrap">
            <aside class="auth-aside">
                <a class="brand" href="${ctx}/login" style="color:#fff;">QDQ<small style="color:var(--stone);">Kitchen</small></a>
                <div>
                    <p class="eyebrow" style="color:var(--stone);">Staff &amp; Admin Access</p>
                    <h1 class="display">Run the<br>floor.</h1>
                    <p class="hero__sub mt-3">Manage tables, orders and the menu from one clean console. Sign in to get started.</p>
                </div>
                <p class="caption" style="color:var(--stone);">Restaurant Table Ordering System</p>
            </aside>

            <main class="auth-main">
                <div class="auth-card">
                    <p class="eyebrow">Welcome back</p>
                    <h2 class="h-xl mb-2">Sign in</h2>
                    <p class="muted mb-4">Enter your staff or admin credentials.</p>

                    <c:if test="${not empty error}">
                        <div class="note note--error"><c:out value="${error}"/></div>
                    </c:if>

                    <form method="post" action="${ctx}/login" class="stack">
                        <div class="field">
                            <label for="username">Username</label>
                            <input class="input" id="username" type="text" name="username"
                                   value="<c:out value='${username}'/>" autofocus autocomplete="username"/>
                        </div>
                        <div class="field">
                            <label for="password">Password</label>
                            <input class="input" id="password" type="password" name="password" autocomplete="current-password"/>
                        </div>
                        <button type="submit" class="qbtn qbtn--ink qbtn--block">Sign In</button>
                    </form>

                    <p class="caption mt-4">
                        Are you a guest? <a class="link" href="${ctx}/menu">Go to the menu</a>
                    </p>
                </div>
            </main>
        </div>
        <%@ include file="/WEB-INF/views/common/scripts.jspf" %>
    </body>
</html>
