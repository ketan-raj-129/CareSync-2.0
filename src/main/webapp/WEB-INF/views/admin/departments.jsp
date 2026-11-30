<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Clinical Departments - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="departments" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Hospital Clinical Departments</h1>
                    <p class="page-subtitle">Configure medical specialties, department heads, building locations, and contact extensions.</p>
                </div>
                <div>
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#addDeptModal">
                        <i class="bi bi-plus-circle me-1"></i>Add Department
                    </button>
                </div>
            </div>

            <c:if test="${not empty param.success}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-1"></i>${param.success}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Code</th>
                                    <th>Department Name</th>
                                    <th>Head Physician</th>
                                    <th>Campus Location</th>
                                    <th>Extension</th>
                                    <th>Status</th>
                                    <th>Description</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="d" items="${departments}">
                                    <tr>
                                        <td><span class="badge bg-teal-subtle text-teal fw-bold fs-6">${d.code}</span></td>
                                        <td class="fw-bold text-dark">${d.name}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty d.headDoctorName}">
                                                    <span class="fw-semibold text-primary"><i class="bi bi-person-badge me-1"></i>Dr. ${d.headDoctorName}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-muted fst-italic">Unassigned</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td><i class="bi bi-geo-alt text-muted me-1"></i>${d.location}</td>
                                        <td><span class="text-secondary small">${d.phone}</span></td>
                                        <td>
                                            <span class="badge ${d.status == 'ACTIVE' ? 'bg-success' : 'bg-secondary'}">${d.status}</span>
                                        </td>
                                        <td class="small text-secondary text-truncate" style="max-width: 280px;">${d.description}</td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- Add Department Modal -->
            <div class="modal fade" id="addDeptModal" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <form method="post" action="${pageContext.request.contextPath}/admin/departments/save">
                            <div class="modal-header">
                                <h5 class="modal-title"><i class="bi bi-diagram-3 text-teal me-2"></i>Create Clinical Department</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="row g-3">
                                    <div class="col-md-8">
                                        <label class="form-label">Department Name *</label>
                                        <input type="text" name="name" class="form-control" required placeholder="e.g. Oncology & Hematology">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">Code *</label>
                                        <input type="text" name="code" class="form-control" required placeholder="e.g. ONCO">
                                    </div>
                                    <div class="col-12">
                                        <label class="form-label">Head Physician</label>
                                        <select name="headDoctorId" class="form-select">
                                            <option value="">-- Select Specialist --</option>
                                            <c:forEach var="doc" items="${doctors}">
                                                <option value="${doc.doctorId}">Dr. ${doc.fullName} (${doc.specialization})</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Location / Building Wing</label>
                                        <input type="text" name="location" class="form-control" placeholder="e.g. Building C, 3rd Floor">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Phone Ext.</label>
                                        <input type="text" name="phone" class="form-control" placeholder="e.g. Ext. 401">
                                    </div>
                                    <div class="col-12">
                                        <label class="form-label">Scope & Description</label>
                                        <textarea name="description" class="form-control" rows="2" placeholder="e.g. Diagnosis, staging, and therapeutic interventions for neoplastic disorders."></textarea>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-teal">Create Department</button>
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
