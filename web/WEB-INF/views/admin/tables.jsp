<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
    Restaurant table management. Attributes:
      tables    : List<RestaurantTable>
      statuses  : List<String> (Available / Occupied / Cleaning)
      editTable : RestaurantTable (optional, when ?edit={id})
    Query flags: msg=added|updated|deleted ; err=required|capacity|dup|active|inuse|save
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>QDQ - Manage Tables</title>
    </head>
    <body>
        <p><a href="${ctx}/admin/home">&larr; Admin home</a></p>
        <h2>Manage Restaurant Tables</h2>

        <c:choose>
            <c:when test="${param.msg eq 'added'}"><p style="color:green;">Table added.</p></c:when>
            <c:when test="${param.msg eq 'updated'}"><p style="color:green;">Table updated.</p></c:when>
            <c:when test="${param.msg eq 'deleted'}"><p style="color:green;">Table deleted.</p></c:when>
            <c:when test="${param.err eq 'required'}"><p style="color:red;">Table number and QR code are required.</p></c:when>
            <c:when test="${param.err eq 'capacity'}"><p style="color:red;">Capacity must be greater than zero.</p></c:when>
            <c:when test="${param.err eq 'dup'}"><p style="color:red;">Table number or QR code already in use.</p></c:when>
            <c:when test="${param.err eq 'active'}"><p style="color:red;">Cannot delete: this table has an active order.</p></c:when>
            <c:when test="${param.err eq 'inuse'}"><p style="color:red;">Cannot delete: this table has order history.</p></c:when>
            <c:when test="${param.err eq 'save'}"><p style="color:red;">Operation failed.</p></c:when>
        </c:choose>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr><th>ID</th><th>Number</th><th>Capacity</th><th>QR code</th><th>Status</th><th>Actions</th></tr>
            <c:forEach var="t" items="${tables}">
                <tr>
                    <td><c:out value="${t.tableId}"/></td>
                    <td><c:out value="${t.tableNumber}"/></td>
                    <td><c:out value="${t.capacity}"/></td>
                    <td><c:out value="${t.qrCode}"/></td>
                    <td><c:out value="${t.status}"/></td>
                    <td>
                        <a href="${ctx}/admin/tables?edit=${t.tableId}">Edit</a>
                        <form method="post" action="${ctx}/admin/tables" style="display:inline;"
                              onsubmit="return confirm('Delete this table?');">
                            <input type="hidden" name="action" value="delete"/>
                            <input type="hidden" name="id" value="${t.tableId}"/>
                            <button type="submit">Delete</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </table>

        <h3><c:out value="${empty editTable ? 'Add Table' : 'Edit Table'}"/></h3>
        <form method="post" action="${ctx}/admin/tables">
            <input type="hidden" name="action" value="save"/>
            <input type="hidden" name="id" value="${empty editTable ? 0 : editTable.tableId}"/>
            <p>Table number:
                <input type="text" name="tableNumber" value="<c:out value='${editTable.tableNumber}'/>"/>
            </p>
            <p>Capacity:
                <input type="number" name="capacity" min="1"
                       value="${empty editTable ? '' : editTable.capacity}"/>
            </p>
            <p>QR code:
                <input type="text" name="qrCode" size="30" value="<c:out value='${editTable.qrCode}'/>"/>
            </p>
            <p>Status:
                <select name="status">
                    <c:forEach var="s" items="${statuses}">
                        <option value="${s}"
                            <c:if test="${not empty editTable and editTable.status eq s}">selected</c:if>>
                            <c:out value="${s}"/>
                        </option>
                    </c:forEach>
                </select>
            </p>
            <button type="submit"><c:out value="${empty editTable ? 'Add' : 'Save'}"/></button>
            <c:if test="${not empty editTable}">
                <a href="${ctx}/admin/tables">Cancel</a>
            </c:if>
        </form>
    </body>
</html>
