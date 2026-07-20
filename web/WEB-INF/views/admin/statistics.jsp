<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    Sales statistics. Attributes:
      revenueByDay, revenueByMonth : List<RevenueRowView> (label, invoiceCount, revenue)
      bestSellers                  : List<NameQtyView>    (name, quantity)
      completedOrders              : int
      activeTables, availableTables: int
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Sales Statistics</title>
    </head>
    <body>
        <p><a href="${ctx}/admin/home">&larr; Admin home</a></p>
        <h2>Sales Statistics</h2>

        <table border="1" cellpadding="8" cellspacing="0">
            <tr><th>Total completed orders</th><td><c:out value="${completedOrders}"/></td></tr>
            <tr><th>Active (occupied) tables</th><td><c:out value="${activeTables}"/></td></tr>
            <tr><th>Available tables</th><td><c:out value="${availableTables}"/></td></tr>
        </table>

        <h3>Revenue by Day</h3>
        <c:choose>
            <c:when test="${empty revenueByDay}"><p style="color:gray;">No paid invoices yet.</p></c:when>
            <c:otherwise>
                <table border="1" cellpadding="6" cellspacing="0">
                    <tr><th>Date</th><th>Invoices</th><th>Revenue</th></tr>
                    <c:forEach var="row" items="${revenueByDay}">
                        <tr>
                            <td><c:out value="${row.label}"/></td>
                            <td><c:out value="${row.invoiceCount}"/></td>
                            <td><fmt:formatNumber value="${row.revenue}" type="number" groupingUsed="true"/> &#273;</td>
                        </tr>
                    </c:forEach>
                </table>
            </c:otherwise>
        </c:choose>

        <h3>Revenue by Month</h3>
        <c:choose>
            <c:when test="${empty revenueByMonth}"><p style="color:gray;">No paid invoices yet.</p></c:when>
            <c:otherwise>
                <table border="1" cellpadding="6" cellspacing="0">
                    <tr><th>Month</th><th>Invoices</th><th>Revenue</th></tr>
                    <c:forEach var="row" items="${revenueByMonth}">
                        <tr>
                            <td><c:out value="${row.label}"/></td>
                            <td><c:out value="${row.invoiceCount}"/></td>
                            <td><fmt:formatNumber value="${row.revenue}" type="number" groupingUsed="true"/> &#273;</td>
                        </tr>
                    </c:forEach>
                </table>
            </c:otherwise>
        </c:choose>

        <h3>Best-Selling Food Items</h3>
        <c:choose>
            <c:when test="${empty bestSellers}"><p style="color:gray;">No sales yet.</p></c:when>
            <c:otherwise>
                <table border="1" cellpadding="6" cellspacing="0">
                    <tr><th>#</th><th>Food item</th><th>Quantity sold</th></tr>
                    <c:forEach var="s" items="${bestSellers}" varStatus="st">
                        <tr>
                            <td><c:out value="${st.index + 1}"/></td>
                            <td><c:out value="${s.name}"/></td>
                            <td><c:out value="${s.quantity}"/></td>
                        </tr>
                    </c:forEach>
                </table>
            </c:otherwise>
        </c:choose>
    </body>
</html>
