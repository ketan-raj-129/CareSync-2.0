<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Inpatient Ward & Bed Admissions - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="admissions" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Inpatient Ward & Bed Admissions</h1>
                    <p class="page-subtitle">Real-time bed occupancy, clinical admissions, patient transfers, and discharge management.</p>
                </div>
                <div class="d-flex gap-2">
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#admitModal">
                        <i class="bi bi-person-plus-fill me-1"></i>Admit Patient
                    </button>
                    <a href="${pageContext.request.contextPath}/admissions/wards" class="btn btn-outline-teal">
                        <i class="bi bi-hospital me-1"></i>Ward & Bed Layout
                    </a>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${not empty param.error}">
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="bi bi-exclamation-triangle me-1"></i>${param.error}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <!-- Metrics -->
            <div class="row g-4 mb-4">
                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Currently Admitted</span>
                            <div class="stat-icon bg-danger-subtle text-danger">
                                <i class="bi bi-person-fill-exclamation"></i>
                            </div>
                        </div>
                        <div class="stat-value text-danger">${occupiedBeds}</div>
                        <small class="text-muted">Inpatients occupying hospital beds</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Available Vacant Beds</span>
                            <div class="stat-icon bg-success-subtle text-success">
                                <i class="bi bi-check2-circle"></i>
                            </div>
                        </div>
                        <div class="stat-value text-success">${availableBedsCount}</div>
                        <small class="text-muted">Ready for immediate intake</small>
                    </div>
                </div>

                <div class="col-sm-6 col-xl-4">
                    <div class="card-stat">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="stat-label">Total Ward Beds</span>
                            <div class="stat-icon bg-teal-subtle text-teal">
                                <i class="bi bi-hospital"></i>
                            </div>
                        </div>
                        <div class="stat-value text-teal">${totalBeds}</div>
                        <small class="text-muted">Configured across all hospital wings</small>
                    </div>
                </div>
            </div>

            <!-- Active Inpatient Manifest -->
            <div class="card border-0 shadow-sm rounded-4 mb-4">
                <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                    <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-hospital-fill text-teal me-2"></i>Active Inpatient Admissions</h5>
                    <span class="badge bg-teal-subtle text-teal fw-bold">${occupiedBeds} Current Patients</span>
                </div>
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty activeAdmissions}">
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-hospital fs-1 text-teal"></i>
                                <h5 class="mt-2 text-dark">No Active Inpatients</h5>
                                <p class="mb-0">All ward beds are currently available.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Adm #</th>
                                            <th>Patient Name</th>
                                            <th>Assigned Bed / Ward</th>
                                            <th>Admitting Doctor</th>
                                            <th>Admission Date</th>
                                            <th>Clinical Reason</th>
                                            <th>Status</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="adm" items="${activeAdmissions}">
                                            <tr>
                                                <td><span class="fw-bold text-muted">#${adm.admissionId}</span></td>
                                                <td>
                                                    <div class="fw-semibold text-dark">${adm.patientName}</div>
                                                    <small class="text-muted">${adm.patientPhone}</small>
                                                </td>
                                                <td>
                                                    <div class="fw-semibold text-teal">${adm.bedNumber}</div>
                                                    <small class="text-muted">${adm.wardName}</small>
                                                </td>
                                                <td>Dr. ${adm.doctorName}</td>
                                                <td class="small">${adm.admissionDate}</td>
                                                <td class="small text-secondary">${adm.reason}</td>
                                                <td><span class="${adm.statusBadgeClass}">${adm.status}</span></td>
                                                <td>
                                                    <button class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#dischargeModal${adm.admissionId}">
                                                        <i class="bi bi-box-arrow-right me-1"></i>Discharge
                                                    </button>

                                                    <!-- Discharge Modal -->
                                                    <div class="modal fade" id="dischargeModal${adm.admissionId}" tabindex="-1">
                                                        <div class="modal-dialog modal-dialog-centered">
                                                            <div class="modal-content">
                                                                <form method="post" action="${pageContext.request.contextPath}/admissions/discharge">
                                                                    <input type="hidden" name="admissionId" value="${adm.admissionId}">
                                                                    <div class="modal-header">
                                                                        <h5 class="modal-title">Discharge Patient: ${adm.patientName}</h5>
                                                                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                                                    </div>
                                                                    <div class="modal-body">
                                                                        <p class="small text-muted">Bed: <strong>${adm.bedNumber} (${adm.wardName})</strong> &bull; Admitted: <strong>${adm.admissionDate}</strong></p>
                                                                        <div class="mb-3">
                                                                            <label class="form-label">Discharge Summary & Medical Advice *</label>
                                                                            <textarea name="dischargeSummary" class="form-control" rows="3" required placeholder="e.g. Patient recovered from acute exacerbation. Vitals stable. Advised 5 days rest and follow-up."></textarea>
                                                                        </div>
                                                                        <div class="alert alert-info small mb-0">
                                                                            <i class="bi bi-info-circle me-1"></i>Discharging will automatically calculate daily ward occupancy charges and generate a billing invoice.
                                                                        </div>
                                                                    </div>
                                                                    <div class="modal-footer">
                                                                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                                                        <button type="submit" class="btn btn-danger">Confirm Discharge & Release Bed</button>
                                                                    </div>
                                                                </form>
                                                            </div>
                                                        </div>
                                                    </div>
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

            <!-- Admit Patient Modal -->
            <div class="modal fade" id="admitModal" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <form method="post" action="${pageContext.request.contextPath}/admissions/admit">
                            <div class="modal-header">
                                <h5 class="modal-title"><i class="bi bi-person-plus-fill text-teal me-2"></i>Inpatient Bed Admission</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="mb-3">
                                    <label class="form-label">Patient *</label>
                                    <select name="patientId" class="form-select" required>
                                        <c:forEach var="p" items="${patients}">
                                            <option value="${p.patientId}">${p.fullName} (ID: #${p.patientId})</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Available Bed *</label>
                                    <select name="bedId" class="form-select" required>
                                        <c:forEach var="b" items="${availableBeds}">
                                            <option value="${b.bedId}">${b.bedNumber} - ${b.wardName} ($${b.dailyRate}/day)</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Admitting Attending Physician *</label>
                                    <select name="doctorId" class="form-select" required>
                                        <c:forEach var="d" items="${doctors}">
                                            <option value="${d.doctorId}">Dr. ${d.fullName} (${d.specialization})</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Reason for Inpatient Admission *</label>
                                    <textarea name="reason" class="form-control" rows="2" required placeholder="e.g. Post-operative observation and intravenous antibiotic therapy."></textarea>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-teal">Admit Patient</button>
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
