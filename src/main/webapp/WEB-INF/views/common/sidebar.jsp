<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!-- Mobile Sidebar Overlay -->
<div class="sidebar-overlay" id="sidebarOverlay"></div>

<aside class="sidebar">
    <!-- Brand -->
    <div class="brand">
        <div class="d-flex align-items-center justify-content-center bg-teal text-white rounded-3 p-2" style="width: 36px; height: 36px;">
            <i class="bi bi-heart-pulse-fill fs-5"></i>
        </div>
        <span>Care<span class="text-teal">Sync</span></span>
        <span class="brand-badge ms-auto">${sessionScope.userRole}</span>
    </div>

    <!-- Navigation Menu -->
    <div class="sidebar-menu">
        <div class="sidebar-section-title">Navigation</div>
        <c:choose>
            <%-- ADMIN NAVIGATION --%>
            <c:when test="${sessionScope.userRole == 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                    <i class="bi bi-grid-1x2-fill"></i>
                    <span>Overview</span>
                </a>
                <a href="${pageContext.request.contextPath}/admin/departments" class="nav-link ${param.active == 'departments' ? 'active' : ''}">
                    <i class="bi bi-diagram-3-fill"></i>
                    <span>Departments</span>
                </a>
                <a href="${pageContext.request.contextPath}/admin/users" class="nav-link ${param.active == 'users' ? 'active' : ''}">
                    <i class="bi bi-people-fill"></i>
                    <span>User Accounts</span>
                </a>
                <a href="${pageContext.request.contextPath}/admin/appointments" class="nav-link ${param.active == 'appointments' ? 'active' : ''}">
                    <i class="bi bi-calendar2-check-fill"></i>
                    <span>Appointments</span>
                </a>
                <div class="sidebar-section-title mt-3">Hospital Facilities</div>
                <a href="${pageContext.request.contextPath}/admissions/dashboard" class="nav-link ${param.active == 'admissions' ? 'active' : ''}">
                    <i class="bi bi-hospital-fill"></i>
                    <span>Wards & Admissions</span>
                </a>
                <a href="${pageContext.request.contextPath}/billing/dashboard" class="nav-link ${param.active == 'billing' ? 'active' : ''}">
                    <i class="bi bi-receipt"></i>
                    <span>Invoices & Billing</span>
                </a>
                <a href="${pageContext.request.contextPath}/pharmacy/medicines" class="nav-link ${param.active == 'medicines' ? 'active' : ''}">
                    <i class="bi bi-capsule-pill"></i>
                    <span>Pharmacy Inventory</span>
                </a>
                <a href="${pageContext.request.contextPath}/laboratory/orders" class="nav-link ${param.active == 'lab_orders' ? 'active' : ''}">
                    <i class="bi bi-virus"></i>
                    <span>Lab Test Orders</span>
                </a>
                <div class="sidebar-section-title mt-3">Audit & Config</div>
                <a href="${pageContext.request.contextPath}/admin/audit-logs" class="nav-link ${param.active == 'audit_logs' ? 'active' : ''}">
                    <i class="bi bi-shield-check"></i>
                    <span>Security Audit Logs</span>
                </a>
                <a href="${pageContext.request.contextPath}/admin/feedback" class="nav-link ${param.active == 'feedback' ? 'active' : ''}">
                    <i class="bi bi-chat-square-heart"></i>
                    <span>Patient Feedback</span>
                </a>
                <a href="${pageContext.request.contextPath}/admin/settings" class="nav-link ${param.active == 'settings' ? 'active' : ''}">
                    <i class="bi bi-sliders2"></i>
                    <span>System Settings</span>
                </a>
            </c:when>

            <%-- DOCTOR NAVIGATION --%>
            <c:when test="${sessionScope.userRole == 'DOCTOR'}">
                <a href="${pageContext.request.contextPath}/doctor/dashboard" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                    <i class="bi bi-grid-1x2-fill"></i>
                    <span>Dashboard</span>
                </a>
                <a href="${pageContext.request.contextPath}/doctor/appointments" class="nav-link ${param.active == 'appointments' ? 'active' : ''}">
                    <i class="bi bi-calendar2-week-fill"></i>
                    <span>My Consultations</span>
                </a>
                <a href="${pageContext.request.contextPath}/doctor/availability" class="nav-link ${param.active == 'availability' ? 'active' : ''}">
                    <i class="bi bi-clock-history"></i>
                    <span>Schedule & Slots</span>
                </a>
                <div class="sidebar-section-title mt-4">Clinical Data</div>
                <a href="${pageContext.request.contextPath}/doctor/records" class="nav-link ${param.active == 'records' ? 'active' : ''}">
                    <i class="bi bi-file-earmark-medical-fill"></i>
                    <span>Medical Records</span>
                </a>
                <a href="${pageContext.request.contextPath}/doctor/lab-orders" class="nav-link ${param.active == 'lab_orders' ? 'active' : ''}">
                    <i class="bi bi-eyedropper"></i>
                    <span>Lab Orders</span>
                </a>
            </c:when>

            <%-- PATIENT NAVIGATION --%>
            <c:when test="${sessionScope.userRole == 'PATIENT'}">
                <a href="${pageContext.request.contextPath}/patient/dashboard" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                    <i class="bi bi-grid-1x2-fill"></i>
                    <span>Dashboard</span>
                </a>
                <a href="${pageContext.request.contextPath}/patient/doctors" class="nav-link ${param.active == 'doctors' ? 'active' : ''}">
                    <i class="bi bi-search-heart"></i>
                    <span>Find Specialists</span>
                </a>
                <a href="${pageContext.request.contextPath}/patient/book" class="nav-link ${param.active == 'book' ? 'active' : ''}">
                    <i class="bi bi-plus-circle-fill"></i>
                    <span>Book Appointment</span>
                </a>
                <a href="${pageContext.request.contextPath}/patient/appointments" class="nav-link ${param.active == 'appointments' ? 'active' : ''}">
                    <i class="bi bi-calendar-event-fill"></i>
                    <span>My Appointments</span>
                </a>
                <div class="sidebar-section-title mt-4">Personal Health</div>
                <a href="${pageContext.request.contextPath}/patient/records" class="nav-link ${param.active == 'records' ? 'active' : ''}">
                    <i class="bi bi-clipboard2-pulse-fill"></i>
                    <span>Prescriptions & Rx</span>
                </a>
                <a href="${pageContext.request.contextPath}/patient/lab-reports" class="nav-link ${param.active == 'lab_reports' ? 'active' : ''}">
                    <i class="bi bi-file-earmark-bar-graph"></i>
                    <span>Lab Reports</span>
                </a>
                <a href="${pageContext.request.contextPath}/patient/invoices" class="nav-link ${param.active == 'invoices' ? 'active' : ''}">
                    <i class="bi bi-receipt"></i>
                    <span>Invoices & Payments</span>
                </a>
                <a href="${pageContext.request.contextPath}/patient/profile" class="nav-link ${param.active == 'profile' ? 'active' : ''}">
                    <i class="bi bi-person-circle"></i>
                    <span>Profile & Health Info</span>
                </a>
            </c:when>

            <%-- PHARMACIST NAVIGATION --%>
            <c:when test="${sessionScope.userRole == 'PHARMACIST'}">
                <a href="${pageContext.request.contextPath}/pharmacy/dashboard" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                    <i class="bi bi-grid-1x2-fill"></i>
                    <span>Pharmacy Overview</span>
                </a>
                <a href="${pageContext.request.contextPath}/pharmacy/medicines" class="nav-link ${param.active == 'medicines' ? 'active' : ''}">
                    <i class="bi bi-capsule-pill"></i>
                    <span>Medicine Inventory</span>
                </a>
                <a href="${pageContext.request.contextPath}/pharmacy/prescriptions" class="nav-link ${param.active == 'prescriptions' ? 'active' : ''}">
                    <i class="bi bi-prescription2"></i>
                    <span>Prescriptions & Dispensing</span>
                </a>
            </c:when>

            <%-- LAB TECHNICIAN NAVIGATION --%>
            <c:when test="${sessionScope.userRole == 'LAB_TECHNICIAN'}">
                <a href="${pageContext.request.contextPath}/laboratory/dashboard" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                    <i class="bi bi-grid-1x2-fill"></i>
                    <span>Laboratory Overview</span>
                </a>
                <a href="${pageContext.request.contextPath}/laboratory/orders" class="nav-link ${param.active == 'orders' ? 'active' : ''}">
                    <i class="bi bi-eyedropper"></i>
                    <span>Test Orders & Results</span>
                </a>
            </c:when>

            <%-- RECEPTIONIST NAVIGATION --%>
            <c:when test="${sessionScope.userRole == 'RECEPTIONIST'}">
                <a href="${pageContext.request.contextPath}/billing/dashboard" class="nav-link ${param.active == 'billing' ? 'active' : ''}">
                    <i class="bi bi-receipt"></i>
                    <span>Billing & Invoices</span>
                </a>
                <a href="${pageContext.request.contextPath}/admissions/dashboard" class="nav-link ${param.active == 'admissions' ? 'active' : ''}">
                    <i class="bi bi-hospital-fill"></i>
                    <span>Inpatient Admissions</span>
                </a>
                <a href="${pageContext.request.contextPath}/admissions/wards" class="nav-link ${param.active == 'wards' ? 'active' : ''}">
                    <i class="bi bi-layout-split"></i>
                    <span>Ward & Bed Layout</span>
                </a>
            </c:when>
        </c:choose>
    </div>

    <!-- Sidebar Footer with User Details -->
    <div class="sidebar-footer">
        <div class="sidebar-user-card">
            <div class="sidebar-avatar">
                ${sessionScope.userName != null ? sessionScope.userName.substring(0, 1) : 'U'}
            </div>
            <div class="flex-grow-1 overflow-hidden">
                <div class="text-white text-truncate fw-semibold small">${sessionScope.userName}</div>
                <div class="text-secondary small text-uppercase" style="font-size: 0.68rem;">${sessionScope.userRole}</div>
            </div>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-sm btn-ghost p-1 text-secondary" title="Sign Out">
                <i class="bi bi-box-arrow-right fs-5"></i>
            </a>
        </div>
    </div>
</aside>
