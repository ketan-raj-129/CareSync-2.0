<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="User Accounts - Admin CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="users" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">User Account Management</h1>
                    <p class="page-subtitle">Control system accounts, onboard new physicians, and toggle login statuses.</p>
                </div>
                <div class="d-flex gap-2">
                    <input type="text" id="tableSearch" class="form-control form-control-sm" placeholder="Filter users..." style="max-width: 200px;">
                    <button class="btn btn-teal" data-bs-toggle="modal" data-bs-target="#newDoctorModal">
                        <i class="bi bi-person-plus-fill me-1"></i>Onboard Doctor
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

            <div class="table-container">
                <div class="table-responsive">
                    <table class="table-custom">
                        <thead>
                            <tr>
                                <th>UID</th>
                                <th>User</th>
                                <th>Email Address</th>
                                <th>Phone</th>
                                <th>Role</th>
                                <th>Account Status</th>
                                <th>Created</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${users}" var="u">
                                <tr>
                                    <td class="fw-bold font-monospace">#${u.userId}</td>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="sidebar-avatar" style="width: 32px; height: 32px; font-size: 0.8rem;">
                                                ${u.fullName.substring(0, 1)}
                                            </div>
                                            <span class="fw-bold text-dark">${u.fullName}</span>
                                        </div>
                                    </td>
                                    <td><span class="text-secondary">${u.email}</span></td>
                                    <td><span class="font-monospace small">${u.phone != null ? u.phone : '-'}</span></td>
                                    <td>
                                        <span class="badge ${u.role == 'ADMIN' ? 'bg-danger' : (u.role == 'DOCTOR' ? 'bg-teal text-white' : 'bg-success')} text-uppercase">
                                            ${u.role}
                                        </span>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.status == 'ACTIVE'}">
                                                <span class="badge-status status-completed">Active</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge-status status-cancelled">Inactive</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><small class="text-muted font-monospace">${u.createdAt}</small></td>
                                    <td>
                                        <div class="d-flex gap-2">
                                            <form action="${pageContext.request.contextPath}/admin/toggle-user" method="post" class="d-inline">
                                                <input type="hidden" name="userId" value="${u.userId}">
                                                <input type="hidden" name="status" value="${u.status}">
                                                <button type="submit" class="btn btn-sm ${u.status == 'ACTIVE' ? 'btn-outline-warning' : 'btn-outline-success'} py-1 px-2">
                                                    ${u.status == 'ACTIVE' ? 'Deactivate' : 'Activate'}
                                                </button>
                                            </form>
                                            <c:if test="${u.role != 'ADMIN'}">
                                                <form action="${pageContext.request.contextPath}/admin/delete-user" method="post" class="d-inline"
                                                      onsubmit="return confirm('Permanently delete user ${u.fullName}?');">
                                                    <input type="hidden" name="userId" value="${u.userId}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger py-1 px-2" title="Delete Account">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

        </main>
    </div>
</div>

<!-- Add Doctor Modal -->
<div class="modal fade" id="newDoctorModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/admin/create-doctor" method="post">
                <div class="modal-header bg-teal text-white">
                    <h5 class="modal-title fw-bold"><i class="bi bi-person-plus me-2"></i>Onboard New Medical Specialist</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Doctor Full Name <span class="text-danger">*</span></label>
                            <input type="text" name="fullName" class="form-control" placeholder="Dr. Full Name" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Email Address <span class="text-danger">*</span></label>
                            <input type="email" name="email" class="form-control" placeholder="doctor@caresync.com" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Password <span class="text-danger">*</span></label>
                            <input type="password" name="password" class="form-control" placeholder="Create temporary password" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Phone Number</label>
                            <input type="text" name="phone" class="form-control" placeholder="+1 555-0100">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Medical Specialization <span class="text-danger">*</span></label>
                            <input type="text" name="specialization" class="form-control" placeholder="e.g. Neurology, Cardiology" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Qualifications & Degrees <span class="text-danger">*</span></label>
                            <input type="text" name="qualification" class="form-control" placeholder="e.g. MD, MBBS, FACC" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Years of Experience</label>
                            <input type="number" name="experience" class="form-control" min="0" value="5">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Consultation Fee ($)</label>
                            <input type="number" step="0.01" name="fee" class="form-control" value="100.00">
                        </div>
                        <div class="col-12">
                            <label class="form-label">Professional Biography</label>
                            <textarea name="bio" class="form-control" rows="3" placeholder="Clinical expertise, hospital background, and practice philosophy..."></textarea>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-teal"><i class="bi bi-save me-1"></i>Create Doctor Account</button>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
