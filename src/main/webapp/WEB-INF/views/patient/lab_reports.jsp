<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="My Diagnostic Reports - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="lab_reports" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Diagnostic Pathology & Lab Reports</h1>
                    <p class="page-subtitle">Access your verified clinical investigations, blood panels, and laboratory findings.</p>
                </div>
            </div>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty orders}">
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-file-earmark-bar-graph fs-1 text-teal"></i>
                                <h5 class="mt-2 text-dark">No Diagnostic Reports On File</h5>
                                <p class="mb-0">When your doctor orders blood or pathology investigations, results will appear here.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Order #</th>
                                            <th>Investigation Name</th>
                                            <th>Ordering Doctor</th>
                                            <th>Date Requested</th>
                                            <th>Status</th>
                                            <th>Finding / Result</th>
                                            <th>Reference Range</th>
                                            <th>Remarks</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="ord" items="${orders}">
                                            <tr>
                                                <td><span class="fw-bold text-muted">#${ord.orderId}</span></td>
                                                <td>
                                                    <div class="fw-semibold text-dark">${ord.testName}</div>
                                                    <span class="badge bg-light text-dark border">${ord.testCode}</span>
                                                </td>
                                                <td>Dr. ${ord.doctorName}</td>
                                                <td class="small">${ord.orderDate}</td>
                                                <td><span class="${ord.statusBadgeClass}">${ord.status}</span></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty ord.resultValue}">
                                                            <span class="fw-bold text-teal fs-6">${ord.resultValue}</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-muted fst-italic small">Processing...</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="small text-secondary">${ord.normalRange}</td>
                                                <td class="small text-muted">${ord.remarks != null ? ord.remarks : '—'}</td>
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
