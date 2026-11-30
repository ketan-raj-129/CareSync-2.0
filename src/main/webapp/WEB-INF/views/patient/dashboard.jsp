<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Patient Dashboard - CareSync" />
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
                    <h1 class="page-title">Hello, ${patient.fullName}</h1>
                    <p class="page-subtitle">
                        Patient ID: <span class="fw-bold font-monospace">#${patient.patientId}</span> &bull;
                        Blood Group: <span class="badge bg-danger-subtle text-danger border border-danger-subtle">${patient.bloodGroup != null ? patient.bloodGroup : 'Not set'}</span>
                    </p>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/patient/book" class="btn btn-teal">
                        <i class="bi bi-calendar-plus me-1"></i>Book New Appointment
                    </a>
                </div>
            </div>

            <!-- Stats Row -->
            <div class="row g-4 mb-4">
                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Upcoming Appointments</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-calendar-check"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${upcomingAppointments.size()}</div>
                        <small class="text-muted">Scheduled future visits</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Past Consultations</span>
                            <div class="stat-icon bg-info-subtle text-info">
                                <i class="bi bi-calendar2-range"></i>
                            </div>
                        </div>
                        <div class="stat-value text-primary">${pastAppointments.size()}</div>
                        <small class="text-muted">Completed or history</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Medical Records</span>
                            <div class="stat-icon bg-success-subtle text-success">
                                <i class="bi bi-file-earmark-medical"></i>
                            </div>
                        </div>
                        <div class="stat-value text-success">${records.size()}</div>
                        <small class="text-muted">Diagnoses & prescriptions</small>
                    </div>
                </div>
            </div>

            <!-- Quick Action Cards -->
            <div class="row g-3 mb-4">
                <div class="col-6 col-md-3">
                    <a href="${pageContext.request.contextPath}/patient/doctors" class="text-decoration-none">
                        <div class="card card-custom p-3 text-center border h-100">
                            <div class="d-inline-flex p-3 rounded-circle bg-teal-subtle text-teal mx-auto mb-2 fs-4">
                                <i class="bi bi-person-heart"></i>
                            </div>
                            <div class="fw-bold text-dark small">Find Specialists</div>
                            <small class="text-muted">Browse doctors</small>
                        </div>
                    </a>
                </div>
                <div class="col-6 col-md-3">
                    <a href="${pageContext.request.contextPath}/patient/book" class="text-decoration-none">
                        <div class="card card-custom p-3 text-center border h-100">
                            <div class="d-inline-flex p-3 rounded-circle bg-primary-subtle text-primary mx-auto mb-2 fs-4">
                                <i class="bi bi-calendar-plus"></i>
                            </div>
                            <div class="fw-bold text-dark small">Book Visit</div>
                            <small class="text-muted">Schedule appointment</small>
                        </div>
                    </a>
                </div>
                <div class="col-6 col-md-3">
                    <a href="${pageContext.request.contextPath}/patient/records" class="text-decoration-none">
                        <div class="card card-custom p-3 text-center border h-100">
                            <div class="d-inline-flex p-3 rounded-circle bg-success-subtle text-success mx-auto mb-2 fs-4">
                                <i class="bi bi-prescription2"></i>
                            </div>
                            <div class="fw-bold text-dark small">My Prescriptions</div>
                            <small class="text-muted">View doctor Rx</small>
                        </div>
                    </a>
                </div>
                <div class="col-6 col-md-3">
                    <a href="${pageContext.request.contextPath}/patient/profile" class="text-decoration-none">
                        <div class="card card-custom p-3 text-center border h-100">
                            <div class="d-inline-flex p-3 rounded-circle bg-warning-subtle text-warning mx-auto mb-2 fs-4">
                                <i class="bi bi-person-gear"></i>
                            </div>
                            <div class="fw-bold text-dark small">Edit Profile</div>
                            <small class="text-muted">Manage health info</small>
                        </div>
                    </a>
                </div>
            </div>

            <!-- Upcoming Appointments Table -->
            <div class="table-container mb-4">
                <div class="p-4 border-bottom d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
                    <div>
                        <h5 class="fw-bold mb-1"><i class="bi bi-calendar2-check text-teal me-2"></i>Upcoming Consultations</h5>
                        <p class="text-muted small mb-0">Active appointments awaiting or confirmed by doctors.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/patient/appointments" class="btn btn-sm btn-outline-teal align-self-start">
                        Full History &rarr;
                    </a>
                </div>

                <div class="table-responsive">
                    <table class="table-custom">
                        <thead>
                            <tr>
                                <th>Specialist</th>
                                <th>Specialization</th>
                                <th>Date & Time</th>
                                <th>Reason</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${upcomingAppointments}" var="a">
                                <tr>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="sidebar-avatar" style="width: 32px; height: 32px; font-size: 0.8rem;">
                                                ${a.doctorName.substring(0, 1)}
                                            </div>
                                            <span class="fw-bold text-dark">${a.doctorName}</span>
                                        </div>
                                    </td>
                                    <td><span class="badge bg-teal-subtle text-teal border border-teal-subtle">${a.doctorSpecialization}</span></td>
                                    <td>
                                        <div class="fw-semibold text-dark">${a.appointmentDate}</div>
                                        <span class="badge bg-light text-dark border font-monospace">${a.startTime} - ${a.endTime}</span>
                                    </td>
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
                                        <c:if test="${a.status != 'CANCELLED'}">
                                            <form action="${pageContext.request.contextPath}/patient/cancel-appointment" method="post" class="d-inline"
                                                  onsubmit="return confirm('Cancel this appointment?');">
                                                <input type="hidden" name="appointmentId" value="${a.appointmentId}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2">Cancel</button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty upcomingAppointments}">
                                <tr>
                                    <td colspan="6" class="text-center text-muted py-5">
                                        <i class="bi bi-calendar-plus fs-2 text-teal d-block mb-2"></i>
                                        <div class="fw-semibold">No upcoming appointments scheduled.</div>
                                        <small>Click "Book New Appointment" to schedule a visit with one of our specialists.</small>
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Recent Records Preview -->
            <div class="card card-custom p-4 border">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="fw-bold mb-0"><i class="bi bi-prescription2 text-teal me-2"></i>Recent Prescriptions & Diagnoses</h5>
                    <a href="${pageContext.request.contextPath}/patient/records" class="btn btn-sm btn-outline-teal">All Records &rarr;</a>
                </div>
                <div class="row g-3">
                    <c:forEach items="${records}" var="r" end="1">
                        <div class="col-md-6">
                            <div class="p-3 bg-light rounded-3 border h-100">
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <div>
                                        <div class="fw-bold text-dark">${r.doctorName}</div>
                                        <small class="text-teal">${r.doctorSpecialization}</small>
                                    </div>
                                    <span class="badge bg-white text-muted border font-monospace">${r.createdAt}</span>
                                </div>
                                <div class="small text-secondary mb-2"><strong>Diagnosis:</strong> ${r.diagnosis}</div>
                                <div class="small text-primary p-2 bg-white rounded border">
                                    <i class="bi bi-prescription2 me-1"></i><strong>${r.prescription}</strong>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                    <c:if test="${empty records}">
                        <div class="col-12 text-center text-muted py-3">No prescriptions recorded yet. Completed appointments with doctor diagnoses will appear here.</div>
                    </c:if>
                </div>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
