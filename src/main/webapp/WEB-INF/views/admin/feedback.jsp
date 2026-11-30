<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Patient Feedback Ledger - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="feedback" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Patient & Visitor Feedback Ledger</h1>
                    <p class="page-subtitle">Review community experiences, clinical service ratings, and system enhancement suggestions.</p>
                </div>
                <div>
                    <input type="text" id="tableSearch" class="form-control form-control-sm" placeholder="Filter feedback..." style="max-width: 250px;">
                </div>
            </div>

            <!-- Alerts -->
            <c:if test="${param.success != null}">
                <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-check-circle-fill fs-5"></i>
                    <div>${param.success}</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${param.error != null}">
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div>${param.error}</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="table-container">
                <div class="table-responsive">
                    <table class="table-custom">
                        <thead>
                            <tr>
                                <th style="width: 70px;">ID</th>
                                <th style="width: 160px;">Date & Time</th>
                                <th>Submitter</th>
                                <th>Category</th>
                                <th>Rating</th>
                                <th>Feedback Message</th>
                                <th>Status</th>
                                <th style="width: 140px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="f" items="${feedbackList}">
                                <tr>
                                    <td class="text-secondary fw-semibold">#${f.feedbackId}</td>
                                    <td class="text-nowrap small text-secondary">${f.createdAt}</td>
                                    <td>
                                        <div class="fw-semibold text-dark">${f.name}</div>
                                        <small class="text-muted">${f.email != null ? f.email : 'No email provided'}</small>
                                    </td>
                                    <td>
                                        <span class="badge bg-teal-subtle text-teal border border-teal-subtle fw-semibold">
                                            ${f.category}
                                        </span>
                                    </td>
                                    <td>
                                        <div class="d-flex align-items-center gap-1 text-warning">
                                            <c:forEach begin="1" end="${f.rating}">
                                                <i class="bi bi-star-fill" style="font-size: 0.8rem;"></i>
                                            </c:forEach>
                                            <span class="small fw-bold text-dark ms-1">${f.rating}/5</span>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="text-secondary small" style="max-width: 380px; line-height: 1.5;">${f.message}</div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${f.reviewed}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle fw-semibold">
                                                    <i class="bi bi-check2-all me-1"></i>Reviewed
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle fw-semibold">
                                                    <i class="bi bi-clock me-1"></i>Pending Review
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-2">
                                            <form action="${pageContext.request.contextPath}/admin/feedback-toggle" method="post" class="d-inline">
                                                <input type="hidden" name="feedbackId" value="${f.feedbackId}">
                                                <input type="hidden" name="isReviewed" value="${f.reviewed}">
                                                <button type="submit" class="btn btn-sm ${f.reviewed ? 'btn-outline-secondary' : 'btn-outline-teal'} py-1 px-2" title="${f.reviewed ? 'Mark as Unreviewed' : 'Mark as Reviewed'}">
                                                    <i class="bi ${f.reviewed ? 'bi-arrow-counterclockwise' : 'bi-check-lg'}"></i>
                                                </button>
                                            </form>

                                            <form action="${pageContext.request.contextPath}/admin/feedback-delete" method="post" class="d-inline"
                                                  onsubmit="return confirm('Permanently remove this feedback entry?');">
                                                <input type="hidden" name="feedbackId" value="${f.feedbackId}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2" title="Delete Feedback">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty feedbackList}">
                                <tr>
                                    <td colspan="8" class="text-center py-5 text-muted">
                                        <i class="bi bi-chat-square-heart fs-1 d-block mb-2 text-teal opacity-50"></i>
                                        <div>No feedback submissions recorded yet.</div>
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
