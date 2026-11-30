<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Test Orders & Pathology - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="orders" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Diagnostic Test Orders</h1>
                    <p class="page-subtitle">Master manifest of clinical lab investigations, sample collection states, and pathology reports.</p>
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
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Order #</th>
                                    <th>Patient</th>
                                    <th>Doctor</th>
                                    <th>Investigation</th>
                                    <th>Order Date</th>
                                    <th>Sample</th>
                                    <th>Status</th>
                                    <th>Result / Remarks</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="ord" items="${orders}">
                                    <tr>
                                        <td><span class="fw-bold text-muted">#${ord.orderId}</span></td>
                                        <td>
                                            <div class="fw-semibold text-dark">${ord.patientName}</div>
                                            <small class="text-muted">ID: ${ord.patientId}</small>
                                        </td>
                                        <td>Dr. ${ord.doctorName}</td>
                                        <td>
                                            <div class="fw-semibold text-dark">${ord.testName}</div>
                                            <small class="text-muted">${ord.testCode} &bull; $<fmt:formatNumber value="${ord.testPrice}" minFractionDigits="2" maxFractionDigits="2" /></small>
                                        </td>
                                        <td class="small">${ord.orderDate}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${ord.sampleCollected}">
                                                    <span class="badge bg-success-subtle text-success"><i class="bi bi-check-circle-fill me-1"></i>Collected</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <form method="post" action="${pageContext.request.contextPath}/laboratory/orders/status" class="d-inline">
                                                        <input type="hidden" name="orderId" value="${ord.orderId}">
                                                        <input type="hidden" name="status" value="SAMPLE_COLLECTED">
                                                        <button type="submit" class="btn btn-sm btn-outline-primary" title="Mark Sample Collected">
                                                            <i class="bi bi-droplet me-1"></i>Collect
                                                        </button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td><span class="${ord.statusBadgeClass}">${ord.status}</span></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty ord.resultValue}">
                                                    <div class="fw-bold text-teal">${ord.resultValue}</div>
                                                    <small class="text-muted">${ord.remarks}</small>
                                                    <div class="text-secondary" style="font-size: 0.72rem;">Ref: ${ord.normalRange}</div>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-muted fst-italic small">Pending analysis</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:if test="${ord.status != 'COMPLETED'}">
                                                <button class="btn btn-sm btn-teal" data-bs-toggle="modal" data-bs-target="#orderResultModal${ord.orderId}">
                                                    <i class="bi bi-clipboard2-check me-1"></i>Enter Result
                                                </button>

                                                <!-- Result Modal -->
                                                <div class="modal fade" id="orderResultModal${ord.orderId}" tabindex="-1">
                                                    <div class="modal-dialog modal-dialog-centered">
                                                        <div class="modal-content">
                                                            <form method="post" action="${pageContext.request.contextPath}/laboratory/orders/result">
                                                                <input type="hidden" name="orderId" value="${ord.orderId}">
                                                                <div class="modal-header">
                                                                    <h5 class="modal-title">Record Result: ${ord.testName}</h5>
                                                                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                                </div>
                                                                <div class="modal-body">
                                                                    <p class="small text-muted mb-2">Patient: <strong>${ord.patientName}</strong> &bull; Expected Normal Range: <strong>${ord.normalRange}</strong></p>
                                                                    <div class="mb-3">
                                                                        <label class="form-label">Quantitative / Qualitative Finding *</label>
                                                                        <input type="text" name="resultValue" class="form-control" required placeholder="e.g. 13.8 g/dL or Reactive">
                                                                    </div>
                                                                    <div class="mb-3">
                                                                        <label class="form-label">Technologist Remarks</label>
                                                                        <textarea name="remarks" class="form-control" rows="2" placeholder="e.g. Specimen analyzed on Sysmex XN-550. Parameters within reference thresholds."></textarea>
                                                                    </div>
                                                                </div>
                                                                <div class="modal-footer">
                                                                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                                                    <button type="submit" class="btn btn-teal">Certify & Publish</button>
                                                                </div>
                                                            </form>
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </td>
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
