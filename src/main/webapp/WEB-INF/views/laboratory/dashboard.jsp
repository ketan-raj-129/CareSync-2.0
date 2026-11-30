<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Diagnostic Laboratory - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Diagnostic Laboratory Services</h1>
                    <p class="page-subtitle">Process clinical pathology samples, update test progression, and publish validated diagnostic results.</p>
                </div>
                <div>
                    <a href="${pageContext.request.contextPath}/laboratory/orders" class="btn btn-teal">
                        <i class="bi bi-eyedropper me-1"></i>Manage All Test Orders
                    </a>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <!-- Metrics -->
            <div class="row g-4 mb-4">
                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Test Orders</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-clipboard2-pulse-fill"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${totalOrders}</div>
                        <small class="text-muted">Cumulative laboratory orders</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Pending / Processing</span>
                            <div class="stat-icon bg-warning-subtle text-warning">
                                <i class="bi bi-hourglass-split"></i>
                            </div>
                        </div>
                        <div class="stat-value text-warning">${pendingCount}</div>
                        <small class="text-muted">Samples awaiting testing</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Completed & Published</span>
                            <div class="stat-icon bg-success-subtle text-success">
                                <i class="bi bi-check-circle-fill"></i>
                            </div>
                        </div>
                        <div class="stat-value text-success">${completedCount}</div>
                        <small class="text-muted">Reports delivered to patients</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Available Test Catalog</span>
                            <div class="stat-icon bg-info-subtle text-info">
                                <i class="bi bi-journal-medical"></i>
                            </div>
                        </div>
                        <div class="stat-value text-info">${totalTestsCatalog}</div>
                        <small class="text-muted">Standard pathology protocols</small>
                    </div>
                </div>
            </div>

            <!-- Two Columns -->
            <div class="row g-4">
                <!-- Actionable Pending Orders -->
                <div class="col-lg-7">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                            <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-clock-history text-warning me-2"></i>Active Testing Queue</h5>
                            <a href="${pageContext.request.contextPath}/laboratory/orders" class="btn btn-sm btn-link text-teal text-decoration-none p-0">View All</a>
                        </div>
                        <div class="card-body p-0">
                            <c:choose>
                                <c:when test="${empty pendingOrders}">
                                    <div class="text-center py-5 text-muted">
                                        <i class="bi bi-check-circle fs-2 text-success"></i>
                                        <p class="mt-2 mb-0">Testing pipeline is up-to-date! No pending orders.</p>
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
                                                    <th>Status</th>
                                                    <th>Action</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="ord" items="${pendingOrders}">
                                                    <tr>
                                                        <td><span class="fw-bold text-muted">#${ord.orderId}</span></td>
                                                        <td>
                                                            <div class="fw-semibold text-dark">${ord.patientName}</div>
                                                            <small class="text-muted">By Dr. ${ord.doctorName}</small>
                                                        </td>
                                                        <td>
                                                            <div class="fw-semibold text-dark">${ord.testName}</div>
                                                            <span class="badge bg-light text-dark border">${ord.testCode}</span>
                                                        </td>
                                                        <td><span class="${ord.statusBadgeClass}">${ord.status}</span></td>
                                                        <td>
                                                            <button class="btn btn-sm btn-teal" data-bs-toggle="modal" data-bs-target="#resultModal${ord.orderId}">
                                                                <i class="bi bi-pencil-square me-1"></i>Enter Results
                                                            </button>

                                                            <!-- Result Modal -->
                                                            <div class="modal fade" id="resultModal${ord.orderId}" tabindex="-1">
                                                                <div class="modal-dialog modal-dialog-centered">
                                                                    <div class="modal-content">
                                                                        <form method="post" action="${pageContext.request.contextPath}/laboratory/orders/result">
                                                                            <input type="hidden" name="orderId" value="${ord.orderId}">
                                                                            <div class="modal-header">
                                                                                <h5 class="modal-title">Enter Results: ${ord.testName}</h5>
                                                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                                            </div>
                                                                            <div class="modal-body">
                                                                                <p class="small text-muted mb-2">Patient: <strong>${ord.patientName}</strong> &bull; Ref Range: <strong>${ord.normalRange}</strong></p>
                                                                                <div class="mb-3">
                                                                                    <label class="form-label">Observed Test Value *</label>
                                                                                    <input type="text" name="resultValue" class="form-control" required placeholder="e.g. 14.2 g/dL or 95 mg/dL">
                                                                                </div>
                                                                                <div class="mb-3">
                                                                                    <label class="form-label">Clinical Remarks / Interpretation</label>
                                                                                    <textarea name="remarks" class="form-control" rows="2" placeholder="e.g. Normal physiological parameters observed."></textarea>
                                                                                </div>
                                                                            </div>
                                                                            <div class="modal-footer">
                                                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                                                                <button type="submit" class="btn btn-teal">Publish Result</button>
                                                                            </div>
                                                                        </form>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

                <!-- Pathology Catalog Summary -->
                <div class="col-lg-5">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-header bg-white py-3 border-0">
                            <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-journal-medical text-teal me-2"></i>Active Diagnostic Protocols</h5>
                        </div>
                        <div class="card-body p-0">
                            <div class="list-group list-group-flush">
                                <c:forEach var="t" items="${catalogTests}">
                                    <div class="list-group-item d-flex justify-content-between align-items-center py-3">
                                        <div>
                                            <div class="fw-bold text-dark">${t.testName}</div>
                                            <small class="text-muted">${t.sampleType} &bull; ${t.category} &bull; Turnaround: ${t.turnaroundHours}h</small>
                                            <div class="text-secondary small mt-1">Ref: ${t.normalRange}</div>
                                        </div>
                                        <div class="text-end">
                                            <span class="badge bg-teal-subtle text-teal fw-bold fs-6">$<fmt:formatNumber value="${t.price}" minFractionDigits="2" maxFractionDigits="2" /></span>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
