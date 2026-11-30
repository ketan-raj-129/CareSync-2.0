<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="My Consultations - Doctor CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="appointments" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Patient Consultations</h1>
                    <p class="page-subtitle">Confirm, manage, and complete appointments scheduled with your clinic.</p>
                </div>
                <div class="d-flex gap-2">
                    <input type="text" id="tableSearch" class="form-control form-control-sm" placeholder="Search patient, status..." style="max-width: 250px;">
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
                                <th>Appt #</th>
                                <th>Patient Name</th>
                                <th>Phone</th>
                                <th>Date</th>
                                <th>Time Window</th>
                                <th>Reason</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${appointments}" var="a">
                                <tr>
                                    <td class="fw-bold font-monospace">#${a.appointmentId}</td>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="sidebar-avatar" style="width: 32px; height: 32px; font-size: 0.8rem;">
                                                ${a.patientName.substring(0, 1)}
                                            </div>
                                            <div>
                                                <div class="fw-bold text-dark">${a.patientName}</div>
                                                <small class="text-muted">${a.patientGender != null ? a.patientGender : ''}</small>
                                            </div>
                                        </div>
                                    </td>
                                    <td><span class="font-monospace small">${a.patientPhone != null ? a.patientPhone : '-'}</span></td>
                                    <td><span class="fw-semibold">${a.appointmentDate}</span></td>
                                    <td><span class="badge bg-light text-dark border font-monospace">${a.startTime} - ${a.endTime}</span></td>
                                    <td><span class="text-secondary small">${a.reason}</span></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${a.status == 'PENDING'}"><span class="badge-status status-pending">Pending</span></c:when>
                                            <c:when test="${a.status == 'CONFIRMED'}"><span class="badge-status status-confirmed">Confirmed</span></c:when>
                                            <c:when test="${a.status == 'COMPLETED'}"><span class="badge-status status-completed">Completed</span></c:when>
                                            <c:otherwise><span class="badge-status status-cancelled">Cancelled</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-1 flex-wrap">
                                            <c:if test="${a.status == 'PENDING'}">
                                                <form action="${pageContext.request.contextPath}/doctor/confirm-appointment" method="post" class="d-inline">
                                                    <input type="hidden" name="appointmentId" value="${a.appointmentId}">
                                                    <button type="submit" class="btn btn-sm btn-teal py-1 px-2">Confirm</button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/doctor/cancel-appointment" method="post" class="d-inline"
                                                      onsubmit="return confirm('Decline this booking?');">
                                                    <input type="hidden" name="appointmentId" value="${a.appointmentId}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2">Decline</button>
                                                </form>
                                            </c:if>

                                            <c:if test="${a.status == 'CONFIRMED'}">
                                                <form action="${pageContext.request.contextPath}/doctor/complete-appointment" method="post" class="d-inline">
                                                    <input type="hidden" name="appointmentId" value="${a.appointmentId}">
                                                    <button type="submit" class="btn btn-sm btn-outline-success py-1 px-2">Complete</button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/doctor/cancel-appointment" method="post" class="d-inline"
                                                      onsubmit="return confirm('Cancel confirmed appointment?');">
                                                    <input type="hidden" name="appointmentId" value="${a.appointmentId}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2">Cancel</button>
                                                </form>
                                            </c:if>

                                            <c:if test="${a.status == 'COMPLETED'}">
                                                <a href="${pageContext.request.contextPath}/doctor/records" class="btn btn-sm btn-outline-teal py-1 px-2">
                                                    <i class="bi bi-file-earmark-plus me-1"></i>Add Rx
                                                </a>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty appointments}">
                                <tr>
                                    <td colspan="8" class="text-center text-muted py-5">
                                        <i class="bi bi-calendar-x fs-2 text-secondary d-block mb-2"></i>
                                        <div class="fw-semibold">No appointments found.</div>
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
