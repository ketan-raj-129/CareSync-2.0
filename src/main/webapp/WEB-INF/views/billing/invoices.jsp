<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="All Patient Invoices - CareSync" />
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
                    <h1 class="page-title">Patient Invoices Directory</h1>
                    <p class="page-subtitle">Complete registry of medical billing statements, payment receipts, and balance statuses.</p>
                </div>
                <div>
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#newInvoiceModal">
                        <i class="bi bi-plus-circle me-1"></i>New Invoice
                    </button>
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
                                    <th>Invoice #</th>
                                    <th>Patient</th>
                                    <th>Date Issued</th>
                                    <th>Due Date</th>
                                    <th>Total Billed</th>
                                    <th>Total Paid</th>
                                    <th>Outstanding Balance</th>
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
                                            <small class="text-muted">${inv.patientEmail}</small>
                                        </td>
                                        <td class="small">${inv.createdAt}</td>
                                        <td class="small text-muted">${inv.dueDate}</td>
                                        <td class="fw-bold text-dark">$<fmt:formatNumber value="${inv.totalAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td class="text-success fw-semibold">$<fmt:formatNumber value="${inv.paidAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td class="fw-bold ${inv.balance > 0 ? 'text-danger' : 'text-muted'}">$<fmt:formatNumber value="${inv.balance}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        <td><span class="${inv.statusBadgeClass}">${inv.status}</span></td>
                                        <td>
                                            <a href="${pageContext.request.contextPath}/billing/invoice?id=${inv.invoiceId}" class="btn btn-sm btn-outline-teal">
                                                <i class="bi bi-receipt-cutoff me-1"></i>Statement & Pay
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
                                    <input type="text" name="description" class="form-control" required placeholder="e.g. Inpatient General Ward Nursing Care">
                                </div>
                                <div class="row g-2">
                                    <div class="col-6">
                                        <label class="form-label">Quantity *</label>
                                        <input type="number" name="quantity" class="form-control" value="1" min="1" required>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label">Unit Price ($) *</label>
                                        <input type="number" step="0.01" name="unitPrice" class="form-control" value="150.00" min="0" required>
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
