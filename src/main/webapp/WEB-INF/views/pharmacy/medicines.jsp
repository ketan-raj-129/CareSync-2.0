<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Medicine Inventory - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="medicines" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Hospital Medicine Inventory</h1>
                    <p class="page-subtitle">Track batch quantities, prices, reorder thresholds, and active formulations.</p>
                </div>
                <div>
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#addMedicineModal">
                        <i class="bi bi-plus-circle me-1"></i>Add New Drug
                    </button>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <!-- Table Card -->
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>ID</th>
                                    <th>Medicine Name</th>
                                    <th>Generic Name</th>
                                    <th>Category</th>
                                    <th>Form & Strength</th>
                                    <th>Unit Price</th>
                                    <th>Stock Level</th>
                                    <th>Expiry</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="m" items="${medicines}">
                                    <tr>
                                        <td><span class="text-muted fw-bold">#${m.medicineId}</span></td>
                                        <td>
                                            <div class="fw-semibold text-dark">${m.name}</div>
                                            <small class="text-muted">${m.manufacturer}</small>
                                        </td>
                                        <td class="text-secondary small">${m.genericName}</td>
                                        <td><span class="badge bg-light text-dark border">${m.category}</span></td>
                                        <td>${m.form} (${m.strength})</td>
                                        <td class="fw-bold text-teal">$<fmt:formatNumber value="${m.unitPrice}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td>
                                            <span class="badge ${m.stockQuantity <= 0 ? 'bg-danger' : (m.stockQuantity <= m.reorderLevel ? 'bg-warning text-dark' : 'bg-success')}">
                                                ${m.stockQuantity} units
                                            </span>
                                            <div class="text-muted" style="font-size: 0.72rem;">Min: ${m.reorderLevel}</div>
                                        </td>
                                        <td class="small">${m.expiryDate}</td>
                                        <td>
                                            <span class="badge ${m.status == 'ACTIVE' ? 'bg-success' : 'bg-danger'}">${m.status}</span>
                                        </td>
                                        <td>
                                            <button class="btn btn-sm btn-outline-teal" data-bs-toggle="modal" data-bs-target="#restockModal${m.medicineId}" title="Restock">
                                                <i class="bi bi-plus-lg me-1"></i>Restock
                                            </button>

                                            <!-- Restock Modal -->
                                            <div class="modal fade" id="restockModal${m.medicineId}" tabindex="-1">
                                                <div class="modal-dialog modal-dialog-centered">
                                                    <div class="modal-content">
                                                        <form method="post" action="${pageContext.request.contextPath}/pharmacy/medicines/restock">
                                                            <input type="hidden" name="medicineId" value="${m.medicineId}">
                                                            <div class="modal-header">
                                                                <h5 class="modal-title">Restock ${m.name}</h5>
                                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                            </div>
                                                            <div class="modal-body">
                                                                <p class="small text-muted">Current Stock: <strong>${m.stockQuantity} units</strong></p>
                                                                <div class="mb-3">
                                                                    <label class="form-label">Units to Add</label>
                                                                    <input type="number" name="quantity" class="form-control" value="50" min="1" required>
                                                                </div>
                                                            </div>
                                                            <div class="modal-footer">
                                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                                                <button type="submit" class="btn btn-teal">Add Stock</button>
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
                </div>
            </div>

            <!-- Add Medicine Modal -->
            <div class="modal fade" id="addMedicineModal" tabindex="-1">
                <div class="modal-dialog modal-lg modal-dialog-centered">
                    <div class="modal-content">
                        <form method="post" action="${pageContext.request.contextPath}/pharmacy/medicines/save">
                            <div class="modal-header">
                                <h5 class="modal-title"><i class="bi bi-capsule-pill text-teal me-2"></i>Register New Medicine</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label">Brand Name *</label>
                                        <input type="text" name="name" class="form-control" required placeholder="e.g. Lipitor">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Generic Name *</label>
                                        <input type="text" name="genericName" class="form-control" required placeholder="e.g. Atorvastatin">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Category</label>
                                        <select name="category" class="form-select">
                                            <option value="Cardiovascular">Cardiovascular</option>
                                            <option value="Antibiotic">Antibiotic</option>
                                            <option value="Analgesic">Analgesic</option>
                                            <option value="Antidiabetic">Antidiabetic</option>
                                            <option value="Respiratory">Respiratory</option>
                                            <option value="Gastrointestinal">Gastrointestinal</option>
                                            <option value="Other">Other</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Dosage Form</label>
                                        <select name="form" class="form-select">
                                            <option value="Tablet">Tablet</option>
                                            <option value="Capsule">Capsule</option>
                                            <option value="Syrup">Syrup</option>
                                            <option value="Injection">Injection</option>
                                            <option value="Ointment">Ointment</option>
                                            <option value="Inhaler">Inhaler</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Strength</label>
                                        <input type="text" name="strength" class="form-control" required placeholder="e.g. 20mg or 500mg">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Manufacturer</label>
                                        <input type="text" name="manufacturer" class="form-control" placeholder="e.g. Pfizer Inc.">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Unit Price ($) *</label>
                                        <input type="number" step="0.01" name="unitPrice" class="form-control" required placeholder="12.50">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Initial Stock *</label>
                                        <input type="number" name="stockQuantity" class="form-control" required value="100">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Reorder Alert Level</label>
                                        <input type="number" name="reorderLevel" class="form-control" value="20">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Expiry Date</label>
                                        <input type="date" name="expiryDate" class="form-control" required>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-teal">Save to Formulary</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
