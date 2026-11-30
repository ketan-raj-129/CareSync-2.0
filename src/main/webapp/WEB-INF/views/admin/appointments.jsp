<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Appointments Ledger - Admin CareSync" />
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
                    <h1 class="page-title">Hospital Appointment Ledger</h1>
                    <p class="page-subtitle">Global appointment schedule with real-time patient, doctor, and status records.</p>
                </div>
                <div>
                    <input type="text" id="tableSearch" class="form-control form-control-sm" placeholder="Filter appointments..." style="max-width: 250px;">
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
                                <th>Doctor Name</th>
                                <th>Specialization</th>
                                <th>Date & Time</th>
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
                                        <div class="fw-bold text-dark">${a.patientName}</div>
                                        <small class="text-muted font-monospace">${a.patientPhone}</small>
                                    </td>
                                    <td><span class="fw-semibold text-dark">${a.doctorName}</span></td>
                                    <td><span class="badge bg-teal-subtle text-teal border border-teal-subtle">${a.doctorSpecialization}</span></td>
                                    <td>
                                        <div class="fw-semibold text-dark">${a.appointmentDate}</div>
                                        <span class="badge bg-light text-dark border font-monospace">${a.startTime} - ${a.endTime}</span>
                                    </td>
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
                                        <c:if test="${a.status != 'CANCELLED' && a.status != 'COMPLETED'}">
                                            <form action="${pageContext.request.contextPath}/admin/cancel-appointment" method="post" class="d-inline"
                                                  onsubmit="return confirm('Cancel appointment #${a.appointmentId}?');">
                                                <input type="hidden" name="appointmentId" value="${a.appointmentId}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2">Cancel</button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty appointments}">
                                <tr>
                                    <td colspan="8" class="text-center text-muted py-5">No appointments found in the system.</td>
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
