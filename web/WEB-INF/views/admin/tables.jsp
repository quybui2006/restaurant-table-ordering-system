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
<c:set var="navActive" value="tables"/>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>QDQ &mdash; Manage Tables</title>
        <%@ include file="/WEB-INF/views/common/styles.jspf" %>
    </head>
    <body>
        <div class="qdq-shell">
            <%@ include file="/WEB-INF/views/admin/_nav.jspf" %>

            <main class="main">
                <div class="container-qdq">
                    <a href="${ctx}/admin/home" class="link--back mb-3">&larr; Admin home</a>
                    <h1 class="section-title">Manage Restaurant Tables</h1>

                    <c:choose>
                        <c:when test="${param.msg eq 'added'}"><div class="note note--success">Table added.</div></c:when>
                        <c:when test="${param.msg eq 'updated'}"><div class="note note--success">Table updated.</div></c:when>
                        <c:when test="${param.msg eq 'deleted'}"><div class="note note--success">Table deleted.</div></c:when>
                        <c:when test="${param.err eq 'required'}"><div class="note note--error">Table number and QR code are required.</div></c:when>
                        <c:when test="${param.err eq 'capacity'}"><div class="note note--error">Capacity must be greater than zero.</div></c:when>
                        <c:when test="${param.err eq 'dup'}"><div class="note note--error">Table number or QR code already in use.</div></c:when>
                        <c:when test="${param.err eq 'active'}"><div class="note note--error">Cannot delete: this table has an active order.</div></c:when>
                        <c:when test="${param.err eq 'inuse'}"><div class="note note--error">Cannot delete: this table has order history.</div></c:when>
                        <c:when test="${param.err eq 'save'}"><div class="note note--error">Operation failed.</div></c:when>
                    </c:choose>

                    <div class="split">
                        <div class="panel">
                            <div class="qtable-wrap">
                                <table class="qtable">
                                    <thead>
                                        <tr><th>ID</th><th>Number</th><th>Capacity</th><th>QR code</th><th>Status</th><th>Actions</th></tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="t" items="${tables}">
                                            <tr>
                                                <td class="muted"><c:out value="${t.tableId}"/></td>
                                                <td class="strong"><c:out value="${t.tableNumber}"/></td>
                                                <td><c:out value="${t.capacity}"/></td>
                                                <td class="muted"><c:out value="${t.qrCode}"/></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${t.status eq 'Available'}"><span class="badge-status badge-status--ok">Available</span></c:when>
                                                        <c:when test="${t.status eq 'Occupied'}"><span class="badge-status badge-status--busy">Occupied</span></c:when>
                                                        <c:otherwise><span class="badge-status badge-status--warn"><c:out value="${t.status}"/></span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="actions">
                                                    <a href="${ctx}/admin/tables?edit=${t.tableId}" class="qbtn qbtn--cloud qbtn--xs">Edit</a>
                                                    <form method="post" action="${ctx}/admin/tables" style="margin:0;"
                                                          onsubmit="return confirm('Delete this table?');">
                                                        <input type="hidden" name="action" value="delete"/>
                                                        <input type="hidden" name="id" value="${t.tableId}"/>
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
                            <p class="eyebrow"><c:out value="${empty editTable ? 'Add table' : 'Edit table'}"/></p>
                            <form method="post" action="${ctx}/admin/tables">
                                <input type="hidden" name="action" value="save"/>
                                <input type="hidden" name="id" value="${empty editTable ? 0 : editTable.tableId}"/>
                                <div class="field">
                                    <label for="tableNumber">Table number</label>
                                    <input class="input" id="tableNumber" type="text" name="tableNumber" value="<c:out value='${editTable.tableNumber}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="capacity">Capacity</label>
                                    <input class="input" id="capacity" type="number" name="capacity" min="1"
                                           value="${empty editTable ? '' : editTable.capacity}"/>
                                </div>
                                <div class="field">
                                    <label for="qrCode">QR code</label>
                                    <input class="input" id="qrCode" type="text" name="qrCode" value="<c:out value='${editTable.qrCode}'/>"/>
                                </div>
                                <div class="field">
                                    <label for="status">Status</label>
                                    <select class="select" id="status" name="status">
                                        <c:forEach var="s" items="${statuses}">
                                            <option value="${s}"
                                                <c:if test="${not empty editTable and editTable.status eq s}">selected</c:if>>
                                                <c:out value="${s}"/>
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="btn-row">
                                    <button type="submit" class="qbtn qbtn--ink"><c:out value="${empty editTable ? 'Add' : 'Save'}"/></button>
                                    <c:if test="${not empty editTable}">
                                        <a href="${ctx}/admin/tables" class="qbtn qbtn--outline">Cancel</a>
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
