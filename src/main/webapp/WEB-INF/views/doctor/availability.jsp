<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="My Availability - Doctor CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="availability" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Manage Availability Slots</h1>
                    <p class="page-subtitle">Configure open consultation windows for patients to view and schedule.</p>
                </div>
                <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#addSlotModal">
                    <i class="bi bi-plus-circle me-1"></i>Add Available Slot
                </button>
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
                                <th>Slot ID</th>
                                <th>Date</th>
                                <th>Start Time</th>
                                <th>End Time</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${slots}" var="s">
                                <tr>
                                    <td class="fw-bold font-monospace">#${s.availabilityId}</td>
                                    <td><span class="fw-semibold text-dark">${s.availableDate}</span></td>
                                    <td><span class="badge bg-light text-dark border font-monospace">${s.startTime}</span></td>
                                    <td><span class="badge bg-light text-dark border font-monospace">${s.endTime}</span></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.available}">
                                                <span class="badge-status status-completed">Available</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge-status status-pending">Booked</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/doctor/remove-slot" method="post" class="d-inline"
                                              onsubmit="return confirm('Remove this time slot?');">
                                            <input type="hidden" name="availabilityId" value="${s.availabilityId}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2" title="Remove Slot">
                                                <i class="bi bi-trash"></i> Delete
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty slots}">
                                <tr>
                                    <td colspan="6" class="text-center text-muted py-5">
                                        <i class="bi bi-clock fs-2 text-teal d-block mb-2"></i>
                                        <div class="fw-semibold">No availability slots configured.</div>
                                        <small>Click "Add Available Slot" above to publish open appointment windows.</small>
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

<!-- Add Slot Modal -->
<div class="modal fade" id="addSlotModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/doctor/add-slot" method="post">
                <div class="modal-header bg-teal text-white">
                    <h5 class="modal-title fw-bold"><i class="bi bi-clock-history me-2"></i>Add Availability Slot</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label">Consultation Date <span class="text-danger">*</span></label>
                        <input type="date" name="availableDate" class="form-control" id="slotDate" required>
                    </div>
                    <div class="row g-2 mb-3">
                        <div class="col-6">
                            <label class="form-label">Start Time <span class="text-danger">*</span></label>
                            <input type="time" name="startTime" class="form-control" value="09:00" required>
                        </div>
                        <div class="col-6">
                            <label class="form-label">End Time <span class="text-danger">*</span></label>
                            <input type="time" name="endTime" class="form-control" value="09:30" required>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-teal">Add Open Slot</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    // Set default slot date to tomorrow
    var tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    var dateString = tomorrow.toISOString().split('T')[0];
    var slotDateEl = document.getElementById('slotDate');
    if (slotDateEl) {
        slotDateEl.value = dateString;
        slotDateEl.setAttribute('min', new Date().toISOString().split('T')[0]);
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
