<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="My Billing & Invoices - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="invoices" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">My Invoices & Medical Bills</h1>
                    <p class="page-subtitle">View itemized consultation, pharmacy, lab, and hospital room statements.</p>
                </div>
            </div>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty invoices}">
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-receipt fs-1 text-teal"></i>
                                <h5 class="mt-2 text-dark">No Invoices on Account</h5>
                                <p class="mb-0">You have no billed hospital charges or pending balances.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Invoice #</th>
                                            <th>Date Billed</th>
                                            <th>Due Date</th>
                                            <th>Total Charges</th>
                                            <th>Amount Paid</th>
                                            <th>Remaining Balance</th>
                                            <th>Status</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="inv" items="${invoices}">
                                            <tr>
                                                <td><span class="fw-bold text-teal">${inv.invoiceNumber}</span></td>
                                                <td class="small">${inv.createdAt}</td>
                                                <td class="small text-muted">${inv.dueDate}</td>
                                                <td class="fw-bold text-dark">$<fmt:formatNumber value="${inv.totalAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                                <td class="text-success">$<fmt:formatNumber value="${inv.paidAmount}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                                <td class="fw-bold ${inv.balance > 0 ? 'text-danger' : 'text-muted'}">$<fmt:formatNumber value="${inv.balance}" minFractionDigits="2" maxFractionDigits="2" /></td>
                                                <td><span class="${inv.statusBadgeClass}">${inv.status}</span></td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/billing/invoice?id=${inv.invoiceId}" class="btn btn-sm btn-outline-teal">
                                                        <i class="bi bi-eye me-1"></i>View Statement
                                                    </a>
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
