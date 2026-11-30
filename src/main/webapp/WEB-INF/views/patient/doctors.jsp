<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Find Specialists - Patient CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="doctors" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Find Certified Specialists</h1>
                    <p class="page-subtitle">Browse physician credentials, medical specializations, and consult fees.</p>
                </div>
                <div>
                    <input type="text" id="tableSearch" class="form-control form-control-sm" placeholder="Search doctor, specialty..." style="max-width: 250px;">
                </div>
            </div>

            <!-- Specialist Cards Grid -->
            <div class="row g-4">
                <c:forEach items="${doctors}" var="doc">
                    <div class="col-md-6 col-xl-4">
                        <div class="card card-custom h-100 p-4 border d-flex flex-column">
                            <div class="d-flex align-items-center gap-3 mb-3">
                                <div class="sidebar-avatar" style="width: 52px; height: 52px; font-size: 1.25rem;">
                                    ${doc.fullName.substring(0, 1)}
                                </div>
                                <div>
                                    <h5 class="fw-bold mb-1 text-dark">${doc.fullName}</h5>
                                    <span class="badge badge-specialization">
                                        <i class="bi bi-patch-check-fill me-1"></i>${not empty doc.specialization ? doc.specialization : 'General Medicine'}
                                    </span>
                                </div>
                            </div>

                            <div class="small text-muted mb-2">
                                <i class="bi bi-mortarboard-fill text-secondary me-1"></i>${doc.qualification}
                            </div>
                            <p class="small text-secondary mb-3 flex-grow-1" style="line-height: 1.6;">${doc.bio}</p>

                            <div class="border-top pt-3 mt-auto">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <span class="small text-muted"><i class="bi bi-award text-teal me-1"></i>${doc.experienceYears} Years Exp.</span>
                                    <div>
                                        <span class="small text-muted d-block text-end" style="font-size: 0.72rem;">Fee</span>
                                        <span class="fw-bold text-dark fs-5">$${doc.consultationFee}</span>
                                    </div>
                                </div>
                                <a href="${pageContext.request.contextPath}/patient/book?doctorId=${doc.doctorId}" class="btn btn-teal w-100 py-2">
                                    <i class="bi bi-calendar-plus me-1"></i>Book Appointment
                                </a>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>

        </main>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
