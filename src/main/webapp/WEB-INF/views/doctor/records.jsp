<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Medical Records - Doctor CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="records" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Medical Records & Prescriptions</h1>
                    <p class="page-subtitle">Document patient diagnoses, issue prescriptions, and attach clinical follow-up notes.</p>
                </div>
                <div class="d-flex gap-2">
                    <button class="btn btn-outline-teal" data-bs-toggle="modal" data-bs-target="#orderLabModal">
                        <i class="bi bi-eyedropper me-1"></i>Order Lab Test
                    </button>
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#addRecordModal">
                        <i class="bi bi-file-earmark-plus me-1"></i>Issue New Rx / Record
                    </button>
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

            <!-- Grid of Medical Records -->
            <div class="row g-4">
                <c:forEach items="${records}" var="r">
                    <div class="col-lg-6">
                        <div class="card card-custom p-4 h-100 border">
                            <div class="d-flex justify-content-between align-items-start mb-3 pb-3 border-bottom">
                                <div class="d-flex align-items-center gap-3">
                                    <div class="sidebar-avatar" style="width: 42px; height: 42px; font-size: 1rem;">
                                        ${r.patientName.substring(0, 1)}
                                    </div>
                                    <div>
                                        <h5 class="fw-bold mb-0 text-dark">${r.patientName}</h5>
                                        <small class="text-muted"><i class="bi bi-calendar-event me-1"></i>Visit Date: ${r.appointmentDate != null ? r.appointmentDate : 'General'}</small>
                                    </div>
                                </div>
                                <span class="badge bg-teal-subtle text-teal border border-teal-subtle">Rx #${r.recordId}</span>
                            </div>

                            <div class="mb-3">
                                <div class="text-secondary small fw-bold text-uppercase mb-1">Clinical Diagnosis</div>
                                <div class="p-2 bg-light rounded-2 fw-semibold text-dark border">${r.diagnosis}</div>
                            </div>

                            <div class="mb-3">
                                <div class="text-secondary small fw-bold text-uppercase mb-1">Prescribed Medication & Dosage</div>
                                <div class="p-3 rounded-2 text-primary border" style="background-color: var(--accent-blue-subtle);">
                                    <i class="bi bi-prescription2 me-2"></i><strong>${r.prescription}</strong>
                                </div>
                            </div>

                            <c:if test="${not empty r.notes}">
                                <div class="mt-auto pt-2 border-top">
                                    <div class="text-secondary small fw-bold text-uppercase mb-1">Physician Advice</div>
                                    <p class="text-muted small mb-0">${r.notes}</p>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </c:forEach>

                <c:if test="${empty records}">
                    <div class="col-12">
                        <div class="card card-custom p-5 text-center text-muted border">
                            <i class="bi bi-file-earmark-medical fs-1 text-teal mb-2"></i>
                            <h5 class="fw-bold text-dark">No Medical Records Logged Yet</h5>
                            <p class="small mb-3">Once you complete a patient consultation, click the button below to issue an electronic prescription.</p>
                            <div>
                                <button class="btn btn-sm btn-teal" data-bs-toggle="modal" data-bs-target="#addRecordModal">
                                    <i class="bi bi-plus-circle me-1"></i>Issue New Rx
                                </button>
                            </div>
                        </div>
                    </div>
                </c:if>
            </div>

        </main>
    </div>
</div>

<!-- Add Record Modal -->
<div class="modal fade" id="addRecordModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/doctor/add-record" method="post">
                <div class="modal-header bg-teal text-white">
                    <h5 class="modal-title fw-bold"><i class="bi bi-file-medical me-2"></i>Issue Electronic Prescription & Diagnosis</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label">Select Completed Appointment / Patient <span class="text-danger">*</span></label>
                        <select name="appointmentId" class="form-select" id="apptSelect" required onchange="syncPatientId(this)">
                            <option value="">Choose completed consultation...</option>
                            <c:forEach items="${completedAppointments}" var="ca">
                                <option value="${ca.appointmentId}" data-patient-id="${ca.patientId}">
                                    #${ca.appointmentId} - ${ca.patientName} (${ca.appointmentDate})
                                </option>
                            </c:forEach>
                        </select>
                        <input type="hidden" name="patientId" id="patientIdInput" value="">
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Clinical Diagnosis <span class="text-danger">*</span></label>
                        <textarea name="diagnosis" class="form-control" rows="2" placeholder="e.g. Stage 1 Hypertension, Acute Rhinitis..." required></textarea>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Select Pharmacy Formulation (Automated Dispensary Integration)</label>
                        <select name="medicineId" class="form-select mb-2">
                            <option value="">-- Optional: Link to Hospital Pharmacy Formulary --</option>
                            <c:forEach var="med" items="${availableMedicines}">
                                <option value="${med.medicineId}">${med.name} (${med.strength} ${med.form}) - ${med.stockQuantity} in stock</option>
                            </c:forEach>
                        </select>
                        <div class="row g-2">
                            <div class="col-md-4">
                                <input type="text" name="dosage" class="form-control form-control-sm" placeholder="Dosage: 1 Tab">
                            </div>
                            <div class="col-md-4">
                                <input type="text" name="frequency" class="form-control form-control-sm" placeholder="Frequency: 1-0-1">
                            </div>
                            <div class="col-md-4">
                                <input type="number" name="quantity" class="form-control form-control-sm" placeholder="Total Qty: 10" value="10">
                            </div>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Prescription & Dosage Details <span class="text-danger">*</span></label>
                        <textarea name="prescription" class="form-control" rows="2" placeholder="e.g. Amoxicillin 500mg TDS for 5 days. Paracetamol 500mg PRN." required></textarea>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Clinical Follow-up Notes / Advice</label>
                        <textarea name="notes" class="form-control" rows="2" placeholder="Diet recommendations, activity restrictions, return precautions..."></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-teal">Save & Issue Record</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Order Lab Modal -->
<div class="modal fade" id="orderLabModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/doctor/order-lab" method="post">
                <div class="modal-header bg-teal text-white">
                    <h5 class="modal-title fw-bold"><i class="bi bi-eyedropper me-2"></i>Order Diagnostic Pathology Test</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label">Select Patient Consultation <span class="text-danger">*</span></label>
                        <select name="appointmentId" class="form-select" required onchange="syncLabPatientId(this)">
                            <option value="">Choose consultation...</option>
                            <c:forEach items="${completedAppointments}" var="ca">
                                <option value="${ca.appointmentId}" data-patient-id="${ca.patientId}">
                                    #${ca.appointmentId} - ${ca.patientName} (${ca.appointmentDate})
                                </option>
                            </c:forEach>
                        </select>
                        <input type="hidden" name="patientId" id="labPatientIdInput" value="">
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Laboratory Investigation <span class="text-danger">*</span></label>
                        <select name="testId" class="form-select" required>
                            <c:forEach var="t" items="${catalogLabTests}">
                                <option value="${t.testId}">${t.testName} (${t.testCode}) - $${t.price}</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-teal">Submit Lab Order</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function syncPatientId(select) {
        var opt = select.options[select.selectedIndex];
        var pid = opt.getAttribute('data-patient-id');
        document.getElementById('patientIdInput').value = pid ? pid : '';
    }
    function syncLabPatientId(select) {
        var opt = select.options[select.selectedIndex];
        var pid = opt.getAttribute('data-patient-id');
        document.getElementById('labPatientIdInput').value = pid ? pid : '';
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
