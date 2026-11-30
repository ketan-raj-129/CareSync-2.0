<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Pharmacy Operations - CareSync" />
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
                    <h1 class="page-title">Pharmacy Operations</h1>
                    <p class="page-subtitle">Centralized drug dispensary, stock thresholds, and patient prescription fulfillments.</p>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/pharmacy/medicines" class="btn btn-teal">
                        <i class="bi bi-capsule-pill me-1"></i>Manage Inventory
                    </a>
                    <a href="${pageContext.request.contextPath}/pharmacy/prescriptions" class="btn btn-outline-teal">
                        <i class="bi bi-prescription2 me-1"></i>Prescriptions Queue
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
                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Drug Formulations</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-capsule"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${totalMedicines}</div>
                        <small class="text-muted">Active pharmaceuticals in formulary</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Low Stock Alerts</span>
                            <div class="stat-icon bg-warning-subtle text-warning">
                                <i class="bi bi-exclamation-triangle-fill"></i>
                            </div>
                        </div>
                        <div class="stat-value text-warning">${lowStockCount}</div>
                        <small class="text-muted">Medicines below reorder threshold</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Pending Prescriptions</span>
                            <div class="stat-icon bg-info-subtle text-info">
                                <i class="bi bi-prescription"></i>
                            </div>
                        </div>
                        <div class="stat-value text-info">${pendingCount}</div>
                        <small class="text-muted">Awaiting fulfillment & dispensing</small>
                    </div>
                </div>
            </div>

            <!-- Two Column Section -->
            <div class="row g-4">
                <!-- Critical Low Stock Alerts -->
                <div class="col-lg-6">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                            <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-shield-exclamation text-danger me-2"></i>Critical Low Stock</h5>
                            <a href="${pageContext.request.contextPath}/pharmacy/medicines" class="btn btn-sm btn-link text-teal text-decoration-none p-0">View All</a>
                        </div>
                        <div class="card-body p-0">
                            <c:choose>
                                <c:when test="${empty lowStockMedicines}">
                                    <div class="text-center py-5 text-muted">
                                        <i class="bi bi-check2-circle fs-2 text-success"></i>
                                        <p class="mt-2 mb-0">All medicine inventories are adequately stocked!</p>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="table-responsive">
                                        <table class="table table-hover align-middle mb-0">
                                            <thead class="table-light">
                                                <tr>
                                                    <th>Drug Name</th>
                                                    <th>Category</th>
                                                    <th>Stock Left</th>
                                                    <th>Action</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="med" items="${lowStockMedicines}">
                                                    <tr>
                                                        <td>
                                                            <div class="fw-semibold text-dark">${med.name}</div>
                                                            <small class="text-muted">${med.strength} &bull; ${med.form}</small>
                                                        </td>
                                                        <td><span class="badge bg-light text-dark border">${med.category}</span></td>
                                                        <td>
                                                            <span class="badge ${med.stockQuantity <= 0 ? 'bg-danger' : 'bg-warning text-dark'}">
                                                                ${med.stockQuantity} units
                                                            </span>
                                                        </td>
                                                        <td>
                                                            <button class="btn btn-sm btn-outline-teal" data-bs-toggle="modal" data-bs-target="#restockModal${med.medicineId}">
                                                                <i class="bi bi-plus-lg me-1"></i>Restock
                                                            </button>

                                                            <!-- Restock Modal -->
                                                            <div class="modal fade" id="restockModal${med.medicineId}" tabindex="-1">
                                                                <div class="modal-dialog">
                                                                    <div class="modal-content">
                                                                        <form method="post" action="${pageContext.request.contextPath}/pharmacy/medicines/restock">
                                                                            <input type="hidden" name="medicineId" value="${med.medicineId}">
                                                                            <div class="modal-header">
                                                                                <h5 class="modal-title">Restock ${med.name}</h5>
                                                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                                            </div>
                                                                            <div class="modal-body">
                                                                                <p class="small text-muted">Current Stock: <strong>${med.stockQuantity} units</strong></p>
                                                                                <label class="form-label">Units to Add:</label>
                                                                                <input type="number" name="quantity" class="form-control" value="50" min="1" required>
                                                                            </div>
                                                                            <div class="modal-footer">
                                                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                                                                <button type="submit" class="btn btn-teal">Confirm Restock</button>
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

                <!-- Recent Prescription Queue -->
                <div class="col-lg-6">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                            <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-clock-history text-teal me-2"></i>Pending Dispensing Queue</h5>
                            <a href="${pageContext.request.contextPath}/pharmacy/prescriptions" class="btn btn-sm btn-link text-teal text-decoration-none p-0">View Queue</a>
                        </div>
                        <div class="card-body p-0">
                            <c:choose>
                                <c:when test="${empty pendingPrescriptions}">
                                    <div class="text-center py-5 text-muted">
                                        <i class="bi bi-clipboard-check fs-2 text-teal"></i>
                                        <p class="mt-2 mb-0">No pending prescriptions in the dispensary queue.</p>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="table-responsive">
                                        <table class="table table-hover align-middle mb-0">
                                            <thead class="table-light">
                                                <tr>
                                                    <th>Medicine</th>
                                                    <th>Dosage / Instructions</th>
                                                    <th>Qty</th>
                                                    <th>Action</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="item" items="${pendingPrescriptions}">
                                                    <tr>
                                                        <td>
                                                            <div class="fw-semibold text-dark">${item.medicineName}</div>
                                                            <small class="text-muted">Record #${item.recordId}</small>
                                                        </td>
                                                        <td>
                                                            <div class="small">${item.dosage} &bull; ${item.frequency}</div>
                                                            <small class="text-muted">${item.duration}</small>
                                                        </td>
                                                        <td><span class="badge bg-secondary">${item.quantity}</span></td>
                                                        <td>
                                                            <form method="post" action="${pageContext.request.contextPath}/pharmacy/prescriptions/dispense" class="d-inline">
                                                                <input type="hidden" name="itemId" value="${item.itemId}">
                                                                <button type="submit" class="btn btn-sm btn-teal">
                                                                    <i class="bi bi-check-lg me-1"></i>Dispense
                                                                </button>
                                                            </form>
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
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
