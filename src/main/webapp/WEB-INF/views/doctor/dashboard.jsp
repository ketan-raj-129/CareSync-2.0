<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Doctor Dashboard - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <!-- Header section -->
            <div class="page-header">
                <div>
                    <h1 class="page-title">Welcome, ${doctor.fullName}</h1>
                    <p class="page-subtitle">
                        <span class="badge bg-teal-subtle text-teal border border-teal-subtle me-2">${doctor.specialization}</span>
                        ${doctor.qualification} &bull; ${doctor.experienceYears} Years Experience
                    </p>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/doctor/availability" class="btn btn-teal">
                        <i class="bi bi-clock-history me-1"></i>Manage Availability
                    </a>
                    <a href="${pageContext.request.contextPath}/doctor/records" class="btn btn-outline-teal">
                        <i class="bi bi-file-earmark-medical me-1"></i>Medical Records
                    </a>
                </div>
            </div>

            <!-- Real Stats Cards Row -->
            <div class="row g-4 mb-4">
                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Today's Visits</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-calendar-day"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${todayAppointments.size()}</div>
                        <small class="text-muted">Scheduled for today</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Pending Requests</span>
                            <div class="stat-icon bg-warning-subtle text-warning">
                                <i class="bi bi-hourglass-split"></i>
                            </div>
                        </div>
                        <div class="stat-value text-warning">${pendingCount}</div>
                        <small class="text-muted">Awaiting confirmation</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Completed Consults</span>
                            <div class="stat-icon bg-success-subtle text-success">
                                <i class="bi bi-check2-circle"></i>
                            </div>
                        </div>
                        <div class="stat-value text-success">${completedCount}</div>
                        <small class="text-muted">Total finished visits</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Appointments</span>
                            <div class="stat-icon bg-info-subtle text-info">
                                <i class="bi bi-calendar2-range"></i>
                            </div>
                        </div>
                        <div class="stat-value text-primary">${totalAppointments}</div>
                        <small class="text-muted">All-time ledger</small>
                    </div>
                </div>
            </div>

            <!-- Today's Scheduled Appointments -->
            <div class="table-container mb-4">
                <div class="p-4 border-bottom d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
                    <div>
                        <h5 class="fw-bold mb-1"><i class="bi bi-clock text-teal me-2"></i>Today's Scheduled Consultations</h5>
                        <p class="text-muted small mb-0">Appointments booked for the current working day.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/doctor/appointments" class="btn btn-sm btn-outline-teal align-self-start">
                        View All Consultations &rarr;
                    </a>
                </div>

                <div class="table-responsive">
                    <table class="table-custom">
                        <thead>
                            <tr>
                                <th>Patient Name</th>
                                <th>Contact</th>
                                <th>Time Slot</th>
                                <th>Chief Complaint / Reason</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${todayAppointments}" var="a">
                                <tr>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="sidebar-avatar" style="width: 32px; height: 32px; font-size: 0.8rem;">
                                                ${a.patientName.substring(0, 1)}
                                            </div>
                                            <div>
                                                <div class="fw-bold">${a.patientName}</div>
                                                <small class="text-muted">${a.patientGender != null ? a.patientGender : ''}</small>
                                            </div>
                                        </div>
                                    </td>
                                    <td><span class="font-monospace small">${a.patientPhone != null ? a.patientPhone : '-'}</span></td>
                                    <td><span class="badge bg-light text-dark border font-monospace">${a.startTime} - ${a.endTime}</span></td>
                                    <td><span class="text-secondary">${a.reason}</span></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${a.status == 'PENDING'}"><span class="badge-status status-pending">Pending</span></c:when>
                                            <c:when test="${a.status == 'CONFIRMED'}"><span class="badge-status status-confirmed">Confirmed</span></c:when>
                                            <c:when test="${a.status == 'COMPLETED'}"><span class="badge-status status-completed">Completed</span></c:when>
                                            <c:otherwise><span class="badge-status status-cancelled">Cancelled</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-1">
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
                            <c:if test="${empty todayAppointments}">
                                <tr>
                                    <td colspan="6" class="text-center text-muted py-5">
                                        <i class="bi bi-calendar-check fs-2 text-teal d-block mb-2"></i>
                                        <div class="fw-semibold">No appointments scheduled for today.</div>
                                        <small>Open up availability slots to allow patients to book appointments.</small>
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
