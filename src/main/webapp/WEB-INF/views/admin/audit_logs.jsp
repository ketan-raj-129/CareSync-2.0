<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Audit Logs - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="audit_logs" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Hospital Security & Activity Audit Trail</h1>
                    <p class="page-subtitle">Immutable chronological journal of administrative, clinical, pharmacy, and billing operations.</p>
                </div>
            </div>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-custom table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th style="width: 80px;">Log ID</th>
                                    <th style="width: 170px;">Timestamp</th>
                                    <th>Actor / User</th>
                                    <th>Action</th>
                                    <th>Target Entity</th>
                                    <th>Entity ID</th>
                                    <th>Audit Details</th>
                                    <th>IP Address</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="log" items="${auditLogs}">
                                    <tr>
                                        <td class="text-secondary fw-semibold">#${log.logId}</td>
                                        <td class="text-nowrap small text-secondary">${log.createdAt}</td>
                                        <td class="fw-semibold text-dark">${log.userEmail != null ? log.userEmail : 'SYSTEM'}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${log.action.startsWith('CREATE') || log.action.startsWith('ADMIT') || log.action.startsWith('REGISTER')}">
                                                    <span class="badge bg-success-subtle text-success border border-success-subtle fw-semibold">${log.action}</span>
                                                </c:when>
                                                <c:when test="${log.action.startsWith('UPDATE') || log.action.startsWith('EDIT')}">
                                                    <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle fw-semibold">${log.action}</span>
                                                </c:when>
                                                <c:when test="${log.action.contains('PAYMENT') || log.action.contains('INVOICE')}">
                                                    <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle fw-semibold">${log.action}</span>
                                                </c:when>
                                                <c:when test="${log.action.contains('DISPENSE') || log.action.contains('PRESCRIPTION')}">
                                                    <span class="badge bg-teal-subtle text-teal border border-teal-subtle fw-semibold">${log.action}</span>
                                                </c:when>
                                                <c:when test="${log.action.contains('LAB')}">
                                                    <span class="badge bg-primary-subtle text-primary-emphasis border border-primary-subtle fw-semibold">${log.action}</span>
                                                </c:when>
                                                <c:when test="${log.action.contains('DISCHARGE') || log.action.contains('CANCEL') || log.action.contains('DELETE')}">
                                                    <span class="badge bg-danger-subtle text-danger border border-danger-subtle fw-semibold">${log.action}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-dark text-white border border-secondary fw-semibold" style="background-color: #1e293b !important; color: #ffffff !important;">${log.action}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td><span class="badge bg-light text-dark border fw-medium" style="background-color: #f1f5f9 !important; color: #334155 !important;">${log.entity}</span></td>
                                        <td class="text-muted small">#${log.entityId}</td>
                                        <td class="text-secondary small">${log.details}</td>
                                        <td class="text-muted small">${log.ipAddress}</td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
