<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Book Appointment - Patient CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="book" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Book an Appointment</h1>
                    <p class="page-subtitle">Select your medical specialist, choose an open date and time slot, and submit your visit reason.</p>
                </div>
            </div>

            <c:if test="${param.error != null}">
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                    <div>${param.error}</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="row g-4">
                <div class="col-lg-7">
                    <div class="card card-custom p-4 border">
                        <form action="${pageContext.request.contextPath}/patient/book" method="post" id="bookingForm">
                            <h5 class="fw-bold text-teal mb-3 pb-2 border-bottom">Consultation Details</h5>

                            <div class="mb-3">
                                <label for="doctorIdSelect" class="form-label">Select Medical Specialist <span class="text-danger">*</span></label>
                                <select name="doctorId" id="doctorIdSelect" class="form-select" required onchange="onDoctorChange(this)">
                                    <option value="">Choose a specialist...</option>
                                    <c:forEach items="${doctors}" var="d">
                                        <option value="${d.doctorId}" ${selectedDoctor != null && selectedDoctor.doctorId == d.doctorId ? 'selected' : ''}>
                                            ${d.fullName} &bull; ${d.specialization} ($${d.consultationFee})
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label for="appointmentDate" class="form-label">Appointment Date <span class="text-danger">*</span></label>
                                <input type="date" id="appointmentDate" name="appointmentDate" class="form-control" required>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label for="startTime" class="form-label">Start Time <span class="text-danger">*</span></label>
                                    <input type="time" id="startTime" name="startTime" class="form-control" value="09:00" required>
                                </div>
                                <div class="col-md-6">
                                    <label for="endTime" class="form-label">End Time <span class="text-danger">*</span></label>
                                    <input type="time" id="endTime" name="endTime" class="form-control" value="09:30" required>
                                </div>
                            </div>

                            <div class="mb-4">
                                <label for="reason" class="form-label">Chief Complaint / Reason for Consultation <span class="text-danger">*</span></label>
                                <textarea id="reason" name="reason" class="form-control" rows="3"
                                          placeholder="Describe symptoms, medical concerns, or consultation goals..." required></textarea>
                            </div>

                            <button type="submit" class="btn btn-teal w-100 py-3 fs-6 fw-semibold">
                                <i class="bi bi-calendar2-check-fill me-2"></i>Confirm & Book Appointment
                            </button>
                        </form>
                    </div>
                </div>

                <!-- Right Side: Real-time Open Slot Helper -->
                <div class="col-lg-5">
                    <div class="card card-custom p-4 border h-100">
                        <div class="d-flex align-items-center justify-content-between mb-3 pb-2 border-bottom">
                            <h5 class="fw-bold mb-0 text-dark">Doctor's Open Slots</h5>
                            <span class="badge bg-teal-subtle text-teal">One-Click Fill</span>
                        </div>

                        <c:if test="${not empty slots}">
                            <p class="small text-secondary mb-3">Click on any open slot to automatically populate the date and consultation window:</p>
                            <div class="d-grid gap-2">
                                <c:forEach items="${slots}" var="slot">
                                    <c:if test="${slot.available}">
                                        <button type="button" class="btn btn-outline-teal text-start d-flex justify-content-between align-items-center py-2"
                                                onclick="selectSlot('${slot.availableDate}', '${slot.startTime}', '${slot.endTime}')">
                                            <span><i class="bi bi-calendar3 me-2"></i>${slot.availableDate}</span>
                                            <span class="badge bg-teal font-monospace">${slot.startTime} - ${slot.endTime}</span>
                                        </button>
                                    </c:if>
                                </c:forEach>
                            </div>
                        </c:if>
                        <c:if test="${empty slots}">
                            <div class="p-4 bg-light rounded-3 text-center text-muted my-auto border">
                                <i class="bi bi-clock-history fs-2 text-teal d-block mb-2"></i>
                                <div class="fw-semibold text-dark">No Pre-Scheduled Slots Loaded</div>
                                <small class="text-secondary">Select a specialist from the dropdown to view published hours, or manually choose your desired time.</small>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<script>
    // Set min date to today
    var today = new Date().toISOString().split('T')[0];
    document.getElementById('appointmentDate').setAttribute('min', today);
    document.getElementById('appointmentDate').value = today;

    function onDoctorChange(select) {
        var docId = select.value;
        if (docId) {
            window.location.href = '${pageContext.request.contextPath}/patient/book?doctorId=' + docId;
        }
    }

    function selectSlot(date, start, end) {
        document.getElementById('appointmentDate').value = date;
        if (start.length > 5) start = start.substring(0, 5);
        if (end.length > 5) end = end.substring(0, 5);
        document.getElementById('startTime').value = start;
        document.getElementById('endTime').value = end;
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
