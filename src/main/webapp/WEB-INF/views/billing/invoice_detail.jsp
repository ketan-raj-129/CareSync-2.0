<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Invoice ${invoice.invoiceNumber} - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="billing" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="d-flex justify-content-between align-items-center mb-4 d-print-none">
                <a href="${pageContext.request.contextPath}/billing/invoices" class="btn btn-outline-secondary">
                    <i class="bi bi-arrow-left me-1"></i>Back to Invoices
                </a>
                <div class="d-flex gap-2">
                    <button class="btn btn-outline-teal" onclick="window.print()">
                        <i class="bi bi-printer me-1"></i>Print Invoice
                    </button>
                    <c:if test="${invoice.balance > 0}">
                        <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#paymentModal">
                            <i class="bi bi-credit-card me-1"></i>Collect Payment
                        </button>
                    </c:if>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show d-print-none" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <!-- Printable Invoice Card -->
            <div class="card border-0 shadow-sm rounded-4 p-4 p-md-5 bg-white">
                <!-- Header -->
                <div class="row align-items-start border-bottom pb-4 mb-4">
                    <div class="col-sm-7">
                        <div class="d-flex align-items-center gap-2 mb-2">
                            <div class="d-flex align-items-center justify-content-center bg-teal text-white rounded-3 p-2" style="width: 40px; height: 40px;">
                                <i class="bi bi-heart-pulse-fill fs-5"></i>
                            </div>
                            <span class="fs-3 fw-extrabold text-dark">Care<span class="text-teal">Sync</span> Hospital</span>
                        </div>
                        <p class="text-muted small mb-0">Central Tertiary Care & Diagnostic Center<br>
                        124 Healthcare Boulevard, Medical District, NY 10001<br>
                        Phone: +1 (800) 555-CARE &bull; Email: billing@caresync.com</p>
                    </div>
                    <div class="col-sm-5 text-sm-end mt-3 mt-sm-0">
                        <span class="badge bg-teal-subtle text-teal fw-bold fs-6 mb-2">OFFICIAL STATEMENT</span>
                        <h4 class="fw-extrabold text-dark mb-1">${invoice.invoiceNumber}</h4>
                        <div class="text-muted small">Issued: ${invoice.createdAt}</div>
                        <div class="text-muted small">Due: ${invoice.dueDate}</div>
                        <div class="mt-2">
                            <span class="${invoice.statusBadgeClass} fs-6">${invoice.status}</span>
                        </div>
                    </div>
                </div>

                <!-- Patient & Account Info -->
                <div class="row mb-4">
                    <div class="col-sm-6">
                        <h6 class="text-uppercase text-secondary fw-bold small">Billed To (Patient):</h6>
                        <h5 class="fw-bold text-dark mb-1">${invoice.patientName}</h5>
                        <div class="text-muted small">Patient ID: #${invoice.patientId}</div>
                        <div class="text-muted small">Email: ${invoice.patientEmail}</div>
                        <div class="text-muted small">Phone: ${invoice.patientPhone}</div>
                    </div>
                    <div class="col-sm-6 text-sm-end mt-3 mt-sm-0">
                        <h6 class="text-uppercase text-secondary fw-bold small">Payment Terms:</h6>
                        <div class="text-dark fw-semibold">Net 15 Days</div>
                        <c:if test="${invoice.admissionId != null}">
                            <div class="text-muted small">Inpatient Admission Ref: #${invoice.admissionId}</div>
                        </c:if>
                        <c:if test="${invoice.appointmentId != null}">
                            <div class="text-muted small">Outpatient Consultation Ref: #${invoice.appointmentId}</div>
                        </c:if>
                    </div>
                </div>

                <!-- Line Items Table -->
                <div class="table-responsive mb-4">
                    <table class="table table-bordered align-middle">
                        <thead class="table-light">
                            <tr>
                                <th style="width: 5%;">#</th>
                                <th style="width: 55%;">Item & Clinical Description</th>
                                <th style="width: 15%;" class="text-center">Qty</th>
                                <th style="width: 15%;" class="text-end">Unit Rate</th>
                                <th style="width: 10%;" class="text-end">Amount</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${invoice.items}" varStatus="loop">
                                <tr>
                                    <td>${loop.index + 1}</td>
                                    <td>
                                        <div class="fw-semibold text-dark">${item.description}</div>
                                        <span class="badge bg-light text-dark border small">${item.itemType}</span>
                                    </td>
                                    <td class="text-center">${item.quantity}</td>
                                    <td class="text-end">$<fmt:formatNumber value="${item.unitPrice}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                    <td class="text-end fw-bold text-dark">$<fmt:formatNumber value="${item.totalPrice}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                        <tfoot>
                            <tr>
                                <td colspan="4" class="text-end fw-bold">Subtotal / Gross Amount:</td>
                                <td class="text-end fw-bold">$<fmt:formatNumber value="${invoice.totalAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                            </tr>
                            <tr>
                                <td colspan="4" class="text-end fw-bold text-success">Total Amount Paid:</td>
                                <td class="text-end fw-bold text-success">-$<fmt:formatNumber value="${invoice.paidAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                            </tr>
                            <tr class="table-light">
                                <td colspan="4" class="text-end fw-extrabold fs-5">Outstanding Balance:</td>
                                <td class="text-end fw-extrabold fs-5 ${invoice.balance > 0 ? 'text-danger' : 'text-teal'}">
                                    $<fmt:formatNumber value="${invoice.balance}" minFractionDigits="2" maxFractionDigits="2" />
                                </td>
                            </tr>
                        </tfoot>
                    </table>
                </div>

                <!-- Payments Ledger -->
                <c:if test="${not empty invoice.payments}">
                    <div class="mb-4">
                        <h6 class="fw-bold text-dark mb-2"><i class="bi bi-clock-history me-1 text-teal"></i>Payment Receipts Received</h6>
                        <div class="table-responsive">
                            <table class="table table-sm table-striped small align-middle mb-0">
                                <thead>
                                    <tr>
                                        <th>Receipt #</th>
                                        <th>Date & Time</th>
                                        <th>Method</th>
                                        <th>Transaction Ref</th>
                                        <th>Cashier / Collector</th>
                                        <th class="text-end">Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="pay" items="${invoice.payments}">
                                        <tr>
                                            <td>REC-${pay.paymentId}</td>
                                            <td>${pay.paymentDate}</td>
                                            <td><span class="badge bg-secondary">${pay.paymentMethod}</span></td>
                                            <td>${pay.transactionRef}</td>
                                            <td>${pay.receiverName != null ? pay.receiverName : 'Desk'}</td>
                                            <td class="text-end fw-bold text-success">+$<fmt:formatNumber value="${pay.amount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </c:if>

                <!-- Footer Note -->
                <div class="border-top pt-3 text-center text-muted small">
                    Thank you for choosing CareSync Hospital. Please retain this receipt for insurance claims.
                </div>
            </div>

            <!-- Payment Modal -->
            <div class="modal fade d-print-none" id="paymentModal" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <form method="post" action="${pageContext.request.contextPath}/billing/payment/record">
                            <input type="hidden" name="invoiceId" value="${invoice.invoiceId}">
                            <div class="modal-header">
                                <h5 class="modal-title"><i class="bi bi-cash-coin text-teal me-2"></i>Record Patient Payment</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <p class="small text-muted mb-3">Invoice: <strong>${invoice.invoiceNumber}</strong> &bull; Patient: <strong>${invoice.patientName}</strong></p>
                                <div class="mb-3">
                                    <label class="form-label">Payment Amount ($) *</label>
                                    <input type="number" step="0.01" name="amount" class="form-control" value="${invoice.balance}" max="${invoice.balance}" min="0.01" required>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Payment Method *</label>
                                    <select name="paymentMethod" class="form-select" required>
                                        <option value="CARD">Credit / Debit Card</option>
                                        <option value="CASH">Cash</option>
                                        <option value="UPI">UPI / Digital QR</option>
                                        <option value="INSURANCE">Third-Party Insurance Claim</option>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Transaction Reference #</label>
                                    <input type="text" name="transactionRef" class="form-control" placeholder="e.g. TXN-892301 or Cash Receipt">
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Cashier Notes</label>
                                    <input type="text" name="notes" class="form-control" placeholder="e.g. Paid in full via Visa debit">
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-teal">Confirm & Generate Receipt</button>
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
