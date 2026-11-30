<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Prescriptions Queue - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="prescriptions" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Dispensary Fulfillment Queue</h1>
                    <p class="page-subtitle">Verify clinician prescriptions, ensure stock availability, and dispense patient medications.</p>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${not empty param.error}">
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="bi bi-exclamation-triangle me-1"></i>${param.error}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty prescriptions}">
                            <div class="text-center py-5">
                                <i class="bi bi-clipboard2-check fs-1 text-teal"></i>
                                <h5 class="mt-3 fw-bold text-dark">Queue is Clear</h5>
                                <p class="text-muted">No pending prescriptions awaiting dispensary fulfillment at this time.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Queue #</th>
                                            <th>Medication Details</th>
                                            <th>Dosage & Regimen</th>
                                            <th>Instructions</th>
                                            <th>Quantity</th>
                                            <th>Status</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${prescriptions}">
                                            <tr>
                                                <td><span class="text-muted fw-bold">#${item.itemId}</span></td>
                                                <td>
                                                    <div class="fw-semibold text-dark">${item.medicineName}</div>
                                                    <small class="text-muted">Clinical Record #${item.recordId}</small>
                                                </td>
                                                <td>
                                                    <div class="small fw-semibold text-dark">${item.dosage}</div>
                                                    <small class="text-muted">${item.frequency} &bull; ${item.duration}</small>
                                                </td>
                                                <td class="small text-secondary">${item.instructions}</td>
                                                <td><span class="badge bg-light text-dark border fs-6">${item.quantity}</span></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${item.dispensed}">
                                                            <span class="badge bg-success"><i class="bi bi-check-circle me-1"></i>Dispensed</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-warning text-dark"><i class="bi bi-clock me-1"></i>Pending</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:if test="${!item.dispensed}">
                                                        <form method="post" action="${pageContext.request.contextPath}/pharmacy/prescriptions/dispense">
                                                            <input type="hidden" name="itemId" value="${item.itemId}">
                                                            <button type="submit" class="btn btn-sm btn-teal">
                                                                <i class="bi bi-check-lg me-1"></i>Dispense & Deduct Stock
                                                            </button>
                                                        </form>
                                                    </c:if>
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

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
