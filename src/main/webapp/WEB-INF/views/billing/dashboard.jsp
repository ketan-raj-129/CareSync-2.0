<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Hospital Billing & Revenue - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="billing" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Hospital Billing & Cashier Desk</h1>
                    <p class="page-subtitle">Track patient billing portfolios, itemized facility fees, and financial reconciliations.</p>
                </div>
                <div class="d-flex gap-2">
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#newInvoiceModal">
                        <i class="bi bi-file-earmark-plus me-1"></i>Generate Invoice
                    </button>
                    <a href="${pageContext.request.contextPath}/billing/invoices" class="btn btn-outline-teal">
                        <i class="bi bi-receipt me-1"></i>All Invoices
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
                            <span class="stat-label">Total Realized Revenue</span>
                            <div class="stat-icon bg-success-subtle text-success">
                                <i class="bi bi-cash-stack"></i>
                            </div>
                        </div>
                        <div class="stat-value text-success">$<fmt:formatNumber value="${totalRevenue}" minFractionDigits="2" maxFractionDigits="2" /></div>
                        <small class="text-muted">Total collected payments</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Invoices Issued</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-receipt"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${totalInvoices}</div>
                        <small class="text-muted">Clinical & inpatient statements</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Pending Collection</span>
                            <div class="stat-icon bg-warning-subtle text-warning">
                                <i class="bi bi-hourglass-top"></i>
                            </div>
                        </div>
                        <div class="stat-value text-warning">${pendingCount}</div>
                        <small class="text-muted">Unpaid or partially paid accounts</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Fully Settled</span>
                            <div class="stat-icon bg-info-subtle text-info">
                                <i class="bi bi-check2-all"></i>
                            </div>
                        </div>
                        <div class="stat-value text-info">${paidCount}</div>
                        <small class="text-muted">Settled in full (zero balance)</small>
                    </div>
                </div>
            </div>

            <!-- Recent Invoices Table -->
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                    <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-receipt-cutoff text-teal me-2"></i>Recent Patient Billing Statements</h5>
                    <a href="${pageContext.request.contextPath}/billing/invoices" class="btn btn-sm btn-link text-teal text-decoration-none">View All</a>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Invoice #</th>
                                    <th>Patient</th>
                                    <th>Issue Date</th>
                                    <th>Total Billed</th>
                                    <th>Paid</th>
                                    <th>Balance</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="inv" items="${invoices}">
                                    <tr>
                                        <td>
                                            <a href="${pageContext.request.contextPath}/billing/invoice?id=${inv.invoiceId}" class="fw-bold text-teal text-decoration-none">
                                                ${inv.invoiceNumber}
                                            </a>
                                        </td>
                                        <td>
                                            <div class="fw-semibold text-dark">${inv.patientName}</div>
                                            <small class="text-muted">${inv.patientPhone}</small>
                                        </td>
                                        <td class="small">${inv.createdAt}</td>
                                        <td class="fw-bold">$<fmt:formatNumber value="${inv.totalAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td class="text-success">$<fmt:formatNumber value="${inv.paidAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td class="fw-bold ${inv.balance > 0 ? 'text-danger' : 'text-muted'}">$<fmt:formatNumber value="${inv.balance}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td><span class="${inv.statusBadgeClass}">${inv.status}</span></td>
                                        <td>
                                            <a href="${pageContext.request.contextPath}/billing/invoice?id=${inv.invoiceId}" class="btn btn-sm btn-outline-teal">
                                                <i class="bi bi-eye me-1"></i>View / Pay
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- New Invoice Modal -->
            <div class="modal fade" id="newInvoiceModal" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <form method="post" action="${pageContext.request.contextPath}/billing/invoice/create">
                            <div class="modal-header">
                                <h5 class="modal-title"><i class="bi bi-file-earmark-plus text-teal me-2"></i>Generate Patient Invoice</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="mb-3">
                                    <label class="form-label">Select Patient *</label>
                                    <select name="patientId" class="form-select" required>
                                        <c:forEach var="p" items="${patients}">
                                            <option value="${p.patientId}">${p.fullName} (ID: ${p.patientId})</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Item / Service Type *</label>
                                    <select name="itemType" class="form-select" required>
                                        <option value="CONSULTATION">Specialist Consultation Fee</option>
                                        <option value="LAB_TEST">Laboratory Pathology Test</option>
                                        <option value="PHARMACY">Pharmacy Medication</option>
                                        <option value="ROOM_CHARGE">Inpatient Bed Stay Charge</option>
                                        <option value="OTHER">Emergency / Nursing Service</option>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Item Description *</label>
                                    <input type="text" name="description" class="form-control" required placeholder="e.g. Cardiology OPD Specialist Consultation">
                                </div>
                                <div class="row g-2">
                                    <div class="col-6">
                                        <label class="form-label">Quantity *</label>
                                        <input type="number" name="quantity" class="form-control" value="1" min="1" required>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label">Unit Price ($) *</label>
                                        <input type="number" step="0.01" name="unitPrice" class="form-control" value="100.00" min="0" required>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-teal">Create Invoice</button>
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
