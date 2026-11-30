<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="System Settings - Admin CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="settings" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Hospital Configuration</h1>
                    <p class="page-subtitle">Configure medical facility branding, public contact details, and appointment parameters.</p>
                </div>
            </div>

            <c:if test="${param.success != null}">
                <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-4" role="alert">
                    <i class="bi bi-check-circle-fill fs-5"></i>
                    <div>${param.success}</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="row">
                <div class="col-lg-8">
                    <div class="card card-custom p-4 border">
                        <form action="${pageContext.request.contextPath}/admin/settings" method="post">
                            <h5 class="fw-bold text-teal mb-3 pb-2 border-bottom">Medical Center Identity</h5>

                            <div class="mb-3">
                                <label class="form-label">Medical Center / Hospital Name <span class="text-danger">*</span></label>
                                <input type="text" name="hospital_name" class="form-control"
                                       value="${settings.hospital_name != null ? settings.hospital_name : 'CareSync Medical Center'}" required>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label class="form-label">Official Contact Email <span class="text-danger">*</span></label>
                                    <input type="email" name="contact_email" class="form-control"
                                           value="${settings.contact_email != null ? settings.contact_email : 'contact@caresync.com'}" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Emergency / Contact Phone <span class="text-danger">*</span></label>
                                    <input type="text" name="contact_phone" class="form-control"
                                           value="${settings.contact_phone != null ? settings.contact_phone : '+1 (555) 234-5678'}" required>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label">Hospital Physical Address <span class="text-danger">*</span></label>
                                <textarea name="hospital_address" class="form-control" rows="2" required>${settings.hospital_address != null ? settings.hospital_address : '742 Evergreen Terrace, Medical District'}</textarea>
                            </div>

                            <h5 class="fw-bold text-teal mb-3 pb-2 border-bottom mt-4">Consultation Defaults</h5>
                            <div class="mb-4">
                                <label class="form-label">Default Consultation Duration (Minutes)</label>
                                <input type="number" name="appointment_duration" class="form-control" style="max-width: 200px;"
                                       value="${settings.appointment_duration != null ? settings.appointment_duration : '30'}" required>
                            </div>

                            <button type="submit" class="btn btn-teal px-4 py-2">
                                <i class="bi bi-save me-1"></i>Save Configuration Changes
                            </button>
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
