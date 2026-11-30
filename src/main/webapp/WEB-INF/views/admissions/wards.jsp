<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Ward & Bed Layout - CareSync" />
</jsp:include>
<body>

<div class="dashboard-wrapper">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp">
        <jsp:param name="active" value="wards" />
    </jsp:include>

    <div class="main-wrapper">
        <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

        <main class="content-area">
            <div class="page-header">
                <div>
                    <h1 class="page-title">Hospital Floor & Bed Census</h1>
                    <p class="page-subtitle">Visual floor layout, intensive care units, and bed occupancy allocation.</p>
                </div>
                <div>
                    <a href="${pageContext.request.contextPath}/admissions/dashboard" class="btn btn-teal">
                        <i class="bi bi-person-plus me-1"></i>Admission Console
                    </a>
                </div>
            </div>

            <div class="row g-4">
                <c:forEach var="w" items="${wards}">
                    <div class="col-lg-6">
                        <div class="card border-0 shadow-sm rounded-4 h-100">
                            <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                                <div>
                                    <h5 class="fw-bold mb-0 text-dark">${w.name}</h5>
                                    <small class="text-muted">Floor ${w.floorNumber} &bull; ${w.wardType} &bull; $<fmt:formatNumber value="${w.dailyRate}" minFractionDigits="2" maxFractionDigits="2" />/day</small>
                                </div>
                                <span class="badge ${w.availableBeds > 0 ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'} fw-bold fs-6">
                                    ${w.availableBeds} / ${w.totalBeds} Beds Vacant
                                </span>
                            </div>
                            <div class="card-body">
                                <div class="row g-2">
                                    <c:forEach var="b" items="${w.beds}">
                                        <div class="col-6 col-sm-4">
                                            <div class="p-3 rounded-3 border text-center ${b.status == 'AVAILABLE' ? 'bg-light border-success-subtle' : 'bg-danger-subtle border-danger-subtle'}">
                                                <i class="bi bi-hospital fs-4 ${b.status == 'AVAILABLE' ? 'text-success' : 'text-danger'}"></i>
                                                <div class="fw-bold text-dark mt-1">${b.bedNumber}</div>
                                                <span class="badge ${b.statusBadgeClass} mt-1">${b.status}</span>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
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
