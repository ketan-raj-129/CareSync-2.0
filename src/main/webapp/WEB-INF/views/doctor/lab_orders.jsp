<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="My Clinical Lab Orders - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="lab_orders" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Diagnostic Pathology Orders</h1>
                    <p class="page-subtitle">Track laboratory orders requested for your patients and review reported diagnostic findings.</p>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty orders}">
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-eyedropper fs-1 text-teal"></i>
                                <h5 class="mt-2 text-dark">No Lab Orders Requested</h5>
                                <p class="mb-0">You have not ordered any laboratory investigations yet.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Order #</th>
                                            <th>Patient</th>
                                            <th>Test Name</th>
                                            <th>Date Requested</th>
                                            <th>Status</th>
                                            <th>Finding / Result</th>
                                            <th>Technician Remarks</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="ord" items="${orders}">
                                            <tr>
                                                <td><span class="fw-bold text-muted">#${ord.orderId}</span></td>
                                                <td>
                                                    <div class="fw-semibold text-dark">${ord.patientName}</div>
                                                    <small class="text-muted">ID: #${ord.patientId}</small>
                                                </td>
                                                <td>
                                                    <div class="fw-semibold text-dark">${ord.testName}</div>
                                                    <span class="badge bg-light text-dark border">${ord.testCode}</span>
                                                </td>
                                                <td class="small">${ord.orderDate}</td>
                                                <td><span class="${ord.statusBadgeClass}">${ord.status}</span></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty ord.resultValue}">
                                                            <div class="fw-bold text-teal">${ord.resultValue}</div>
                                                            <div class="text-muted" style="font-size: 0.72rem;">Ref: ${ord.normalRange}</div>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-muted fst-italic small">Pending analysis</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="small text-secondary">${ord.remarks}</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
