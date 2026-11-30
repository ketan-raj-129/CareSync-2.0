<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Admin Console - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Executive Overview</h1>
                    <p class="page-subtitle">Hospital performance indicators, appointment volume, and staff management.</p>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-teal">
                        <i class="bi bi-person-plus-fill me-1"></i>Manage Users
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/settings" class="btn btn-outline-teal">
                        <i class="bi bi-sliders me-1"></i>Settings
                    </a>
                </div>
            </div>

            <!-- Metric Cards -->
            <div class="row g-4 mb-4">
                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Doctors</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-heart-pulse-fill"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${stats.totalDoctors}</div>
                        <small class="text-muted">Registered specialists</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Patients</span>
                            <div class="stat-icon bg-info-subtle text-info">
                                <i class="bi bi-people-fill"></i>
                            </div>
                        </div>
                        <div class="stat-value text-primary">${stats.totalPatients}</div>
                        <small class="text-muted">Registered patient profiles</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Revenue</span>
                            <div class="stat-icon bg-success-subtle text-success">
                                <i class="bi bi-cash-stack"></i>
                            </div>
                        </div>
                        <div class="stat-value text-success">$${stats.totalRevenue != null ? stats.totalRevenue : '0.00'}</div>
                        <small class="text-muted">Collected fees</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Admitted Patients</span>
                            <div class="stat-icon bg-danger-subtle text-danger">
                                <i class="bi bi-hospital-fill"></i>
                            </div>
                        </div>
                        <div class="stat-value text-danger">${stats.activeAdmissions != null ? stats.activeAdmissions : '0'}</div>
                        <small class="text-muted">Occupying ward beds</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Pending Appointments</span>
                            <div class="stat-icon bg-warning-subtle text-warning">
                                <i class="bi bi-hourglass-split"></i>
                            </div>
                        </div>
                        <div class="stat-value text-warning">${stats.pendingAppointments}</div>
                        <small class="text-muted">Awaiting confirmation</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Pending Lab Tests</span>
                            <div class="stat-icon bg-primary-subtle text-primary">
                                <i class="bi bi-eyedropper"></i>
                            </div>
                        </div>
                        <div class="stat-value text-primary">${stats.pendingLabOrders != null ? stats.pendingLabOrders : '0'}</div>
                        <small class="text-muted">Diagnostic processing</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Low Stock Drugs</span>
                            <div class="stat-icon bg-warning-subtle text-warning">
                                <i class="bi bi-capsule"></i>
                            </div>
                        </div>
                        <div class="stat-value text-warning">${stats.lowStockMedicines != null ? stats.lowStockMedicines : '0'}</div>
                        <small class="text-muted">Below reorder levels</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-3">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Operational Staff</span>
                            <div class="stat-icon bg-secondary-subtle text-secondary">
                                <i class="bi bi-person-gear"></i>
                            </div>
                        </div>
                        <div class="stat-value text-secondary">${stats.totalStaff != null ? stats.totalStaff : '3'}</div>
                        <small class="text-muted">Pharmacy, Lab, Reception</small>
                    </div>
                </div>
            </div>

            <!-- Recent Appointments Table -->
            <div class="table-container mb-4">
                <div class="p-4 border-bottom d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
                    <div>
                        <h5 class="fw-bold mb-1"><i class="bi bi-calendar2-range text-teal me-2"></i>Recent Appointment Requests</h5>
                        <p class="text-muted small mb-0">System-wide appointment throughput and clinical activity.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/appointments" class="btn btn-sm btn-outline-teal align-self-start">
                        All Appointments &rarr;
                    </a>
                </div>

                <div class="table-responsive">
                    <table class="table-custom">
                        <thead>
                            <tr>
                                <th>Appt #</th>
                                <th>Patient Name</th>
                                <th>Doctor</th>
                                <th>Date & Time</th>
                                <th>Reason</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${recentAppointments}" var="a">
                                <tr>
                                    <td class="fw-bold font-monospace">#${a.appointmentId}</td>
                                    <td>
                                        <div class="fw-bold text-dark">${a.patientName}</div>
                                        <small class="text-muted font-monospace">${a.patientPhone}</small>
                                    </td>
                                    <td>
                                        <div class="fw-bold text-dark">${a.doctorName}</div>
                                        <small class="text-teal">${a.doctorSpecialization}</small>
                                    </td>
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
                            <c:if test="${empty recentAppointments}">
                                <tr>
                                    <td colspan="7" class="text-center text-muted py-5">No appointments recorded yet.</td>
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
