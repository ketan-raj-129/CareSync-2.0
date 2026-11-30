<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="Patient Registration - CareSync" />
</jsp:include>
<body style="min-height: 100vh; background-color: var(--bg-app);">

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-lg-9 col-xl-8">

            <!-- Brand header -->
            <div class="text-center mb-4">
                <a href="${pageContext.request.contextPath}/" class="d-inline-flex align-items-center gap-2 text-dark text-decoration-none">
                    <div class="d-flex align-items-center justify-content-center bg-teal text-white rounded-3 p-2" style="width: 40px; height: 40px;">
                        <i class="bi bi-heart-pulse-fill fs-5"></i>
                    </div>
                    <span class="fs-3 fw-extrabold">Care<span class="text-teal">Sync</span></span>
                </a>
                <h3 class="fw-bold mt-2 mb-1">Create Your Patient Account</h3>
                <p class="text-secondary small">Register to book online appointments and access your electronic medical records.</p>
            </div>

            <!-- Registration Card -->
            <div class="card card-custom p-4 p-md-5 border">
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-4" role="alert">
                        <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                        <div>${errorMessage}</div>
                        <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/register" method="post" id="registerForm">
                    <!-- Section 1: Account Access -->
                    <div class="d-flex align-items-center gap-2 mb-3 pb-2 border-bottom">
                        <span class="badge bg-teal rounded-circle p-2" style="width: 24px; height: 24px; display: inline-flex; align-items: center; justify-content: center; font-size: 0.75rem;">1</span>
                        <h6 class="fw-bold text-teal text-uppercase mb-0 tracking-wide" style="font-size: 0.85rem;">Account Credentials</h6>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-md-6">
                            <label for="fullName" class="form-label">Full Name <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-person"></i></span>
                                <input type="text" class="form-control" id="fullName" name="fullName"
                                       placeholder="e.g. John Doe" value="${fullName != null ? fullName : ''}" required>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label for="email" class="form-label">Email Address <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                <input type="email" class="form-control" id="email" name="email"
                                       placeholder="john.doe@example.com" value="${email != null ? email : ''}" required>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label for="password" class="form-label">Password <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                <input type="password" class="form-control" id="regPassword" name="password"
                                       placeholder="Minimum 6 characters" required>
                                <button class="btn btn-outline-secondary toggle-password" type="button" data-target="regPassword">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label for="phone" class="form-label">Phone Number</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-telephone"></i></span>
                                <input type="text" class="form-control" id="phone" name="phone"
                                       placeholder="+1 555-0199" value="${phone != null ? phone : ''}">
                            </div>
                        </div>
                    </div>

                    <!-- Section 2: Health Profile -->
                    <div class="d-flex align-items-center gap-2 mb-3 pb-2 border-bottom">
                        <span class="badge bg-teal rounded-circle p-2" style="width: 24px; height: 24px; display: inline-flex; align-items: center; justify-content: center; font-size: 0.75rem;">2</span>
                        <h6 class="fw-bold text-teal text-uppercase mb-0 tracking-wide" style="font-size: 0.85rem;">Medical Profile Details</h6>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-md-4">
                            <label for="dob" class="form-label">Date of Birth</label>
                            <input type="date" class="form-control" id="dob" name="dob" value="${dob != null ? dob : ''}">
                        </div>

                        <div class="col-md-4">
                            <label for="gender" class="form-label">Gender</label>
                            <select class="form-select" id="gender" name="gender">
                                <option value="">Select Gender</option>
                                <option value="Male" ${gender == 'Male' ? 'selected' : ''}>Male</option>
                                <option value="Female" ${gender == 'Female' ? 'selected' : ''}>Female</option>
                                <option value="Other" ${gender == 'Other' ? 'selected' : ''}>Other</option>
                            </select>
                        </div>

                        <div class="col-md-4">
                            <label for="bloodGroup" class="form-label">Blood Group</label>
                            <select class="form-select" id="bloodGroup" name="bloodGroup">
                                <option value="">Select Blood Group</option>
                                <option value="A+" ${bloodGroup == 'A+' ? 'selected' : ''}>A+</option>
                                <option value="A-" ${bloodGroup == 'A-' ? 'selected' : ''}>A-</option>
                                <option value="B+" ${bloodGroup == 'B+' ? 'selected' : ''}>B+</option>
                                <option value="B-" ${bloodGroup == 'B-' ? 'selected' : ''}>B-</option>
                                <option value="AB+" ${bloodGroup == 'AB+' ? 'selected' : ''}>AB+</option>
                                <option value="AB-" ${bloodGroup == 'AB-' ? 'selected' : ''}>AB-</option>
                                <option value="O+" ${bloodGroup == 'O+' ? 'selected' : ''}>O+</option>
                                <option value="O-" ${bloodGroup == 'O-' ? 'selected' : ''}>O-</option>
                            </select>
                        </div>

                        <div class="col-12">
                            <label for="address" class="form-label">Residential Address</label>
                            <textarea class="form-control" id="address" name="address" rows="2"
                                      placeholder="Street Address, City, State, Postal Code">${address != null ? address : ''}</textarea>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-teal w-100 py-3 fs-6 fw-semibold">
                        <i class="bi bi-person-check-fill me-2"></i>Complete Registration
                    </button>
                </form>

                <div class="text-center mt-3 pt-3 border-top">
                    <p class="text-secondary small mb-0">Already registered?
                        <a href="${pageContext.request.contextPath}/login" class="text-teal fw-bold text-decoration-none">Sign in to your account</a>
                    </p>
                </div>
            </div>

        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
</body>
</html>
