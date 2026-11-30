<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="My Health Records - Patient CareSync" />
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
                    <h1 class="page-title">Electronic Medical Records</h1>
                    <p class="page-subtitle">View clinical diagnoses, issued prescriptions, and physician recommendations.</p>
                </div>
            </div>

            <div class="row g-4">
                <c:forEach items="${records}" var="r">
                    <div class="col-lg-6">
                        <div class="card card-custom p-4 h-100 border">
                            <div class="d-flex justify-content-between align-items-start mb-3 pb-3 border-bottom">
                                <div class="d-flex align-items-center gap-3">
                                    <div class="sidebar-avatar" style="width: 42px; height: 42px; font-size: 1rem;">
                                        ${r.doctorName.substring(0, 1)}
                                    </div>
                                    <div>
                                        <h5 class="fw-bold mb-0 text-dark">${r.doctorName}</h5>
                                        <span class="badge bg-teal-subtle text-teal border border-teal-subtle">${r.doctorSpecialization}</span>
                                    </div>
                                </div>
                                <span class="badge bg-light text-muted border font-monospace">${r.createdAt}</span>
                            </div>

                            <div class="mb-3">
                                <div class="text-secondary small fw-bold text-uppercase mb-1">Diagnosis</div>
                                <div class="p-2 bg-light rounded-2 fw-semibold text-dark border">${r.diagnosis}</div>
                            </div>

                            <div class="mb-3">
                                <div class="text-secondary small fw-bold text-uppercase mb-1">Prescription & Medication</div>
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
                            <i class="bi bi-clipboard2-pulse fs-1 text-teal mb-2"></i>
                            <h5 class="fw-bold text-dark">No Medical Records Found</h5>
                            <p class="small mb-0">Completed consultations with diagnoses and prescriptions will appear here.</p>
                        </div>
                    </div>
                </c:if>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
