<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en">
        <jsp:include page="/WEB-INF/views/common/head.jsp">
            <jsp:param name="title" value="Sign In - CareSync Healthcare" />
        </jsp:include>

        <body style="min-height: 100vh;">

            <div class="container-fluid p-0">
                <div class="row g-0" style="min-height: 100vh;">
                    <!-- Left Side: Modern Split-Screen Healthcare Visual Branding -->
                    <div class="col-lg-5 d-none d-lg-flex flex-column justify-content-between p-5 text-white position-relative overflow-hidden"
                        style="background: linear-gradient(145deg, #090d16 0%, #0d9488 100%);">

                        <!-- Decorative floating circle shapes -->
                        <div class="position-absolute"
                            style="width: 400px; height: 400px; border-radius: 50%; background: radial-gradient(circle, rgba(45, 212, 191, 0.15) 0%, transparent 70%); top: -100px; right: -100px; pointer-events: none;">
                        </div>
                        <div class="position-absolute"
                            style="width: 300px; height: 300px; border-radius: 50%; background: radial-gradient(circle, rgba(2, 132, 199, 0.15) 0%, transparent 70%); bottom: -50px; left: -50px; pointer-events: none;">
                        </div>

                        <!-- Top Brand -->
                        <div class="position-relative z-1 d-flex justify-content-between align-items-center">
                            <a href="${pageContext.request.contextPath}/"
                                class="d-inline-flex align-items-center gap-2 text-white text-decoration-none">
                                <div class="d-flex align-items-center justify-content-center bg-white text-teal rounded-3 p-2"
                                    style="width: 40px; height: 40px;">
                                    <i class="bi bi-heart-pulse-fill fs-5"></i>
                                </div>
                                <span class="fs-4 fw-extrabold tracking-tight">Care<span
                                        class="text-teal-light">Sync</span></span>
                            </a>
                        </div>

                        <!-- Center Content -->
                        <div class="position-relative z-1 my-auto py-5">
                            <span class="badge rounded-pill px-3 py-1 mb-3 fw-semibold"
                                style="background: rgba(255, 255, 255, 0.2) !important; color: #ffffff !important; border: 1px solid rgba(255, 255, 255, 0.35) !important; font-size: 0.85rem; letter-spacing: 0.02em;">
                                <i class="bi bi-shield-check me-1"></i> Next-Gen Patient Care
                            </span>
                            <h1 class="display-5 fw-extrabold mb-3 leading-tight"
                                style="color: #ffffff !important; text-shadow: 0 2px 4px rgba(0,0,0,0.25);">Accessible
                                healthcare for everyone.</h1>
                            <p class="lead mb-4"
                                style="color: rgba(255, 255, 255, 0.9) !important; font-size: 1.05rem; line-height: 1.7;">
                                Sign in to seamlessly book appointments with certified specialists, view medical
                                diagnoses, and manage health records securely.
                            </p>

                            <!-- Feature Mini Cards -->
                            <div class="d-grid gap-3" style="max-width: 420px;">
                                <div class="p-3 rounded-3 d-flex align-items-center gap-3"
                                    style="background: rgba(255, 255, 255, 0.15) !important; border: 1px solid rgba(255, 255, 255, 0.25) !important; backdrop-filter: blur(8px);">
                                    <div class="p-2 bg-white rounded-2 d-flex align-items-center justify-content-center"
                                        style="width: 40px; height: 40px; color: #0d9488;">
                                        <i class="bi bi-shield-check fs-5"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold small" style="color: #ffffff !important;">Enterprise Data
                                            Security</div>
                                        <small style="color: rgba(255, 255, 255, 0.82) !important;">BCrypt encrypted
                                            passwords &amp; role-based isolation</small>
                                    </div>
                                </div>

                                <div class="p-3 rounded-3 d-flex align-items-center gap-3"
                                    style="background: rgba(255, 255, 255, 0.15) !important; border: 1px solid rgba(255, 255, 255, 0.25) !important; backdrop-filter: blur(8px);">
                                    <div class="p-2 bg-white rounded-2 d-flex align-items-center justify-content-center"
                                        style="width: 40px; height: 40px; color: #0d9488;">
                                        <i class="bi bi-calendar-heart fs-5"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold small" style="color: #ffffff !important;">Conflict-Free
                                            Scheduling</div>
                                        <small style="color: rgba(255, 255, 255, 0.82) !important;">Row-level locked
                                            transactions for zero overlapping bookings</small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Bottom Footnote -->
                        <div class="position-relative z-1 small border-top border-white border-opacity-10 pt-3"
                            style="color: rgba(255, 255, 255, 0.75) !important;">
                            &copy; 2026 CareSync Healthcare Systems. All rights reserved.
                        </div>
                    </div>

                    <!-- Right Side: Clean Modern Form -->
                    <div class="col-lg-7 d-flex flex-column justify-content-center p-4 p-md-5 bg-white">
                        <div class="w-100 mx-auto" style="max-width: 480px;">

                            <!-- Mobile brand header -->
                            <div class="d-lg-none mb-4 text-center">
                                <a href="${pageContext.request.contextPath}/"
                                    class="d-inline-flex align-items-center gap-2 text-dark text-decoration-none">
                                    <div class="d-flex align-items-center justify-content-center bg-teal text-white rounded-3 p-2"
                                        style="width: 38px; height: 38px;">
                                        <i class="bi bi-heart-pulse-fill fs-5"></i>
                                    </div>
                                    <span class="fs-4 fw-extrabold">Care<span class="text-teal">Sync</span></span>
                                </a>
                            </div>

                            <!-- Top nav bar in form -->
                            <div class="d-flex justify-content-between align-items-center mb-4">
                                <a href="${pageContext.request.contextPath}/"
                                    class="text-decoration-none text-muted small d-inline-flex align-items-center gap-1">
                                    <i class="bi bi-arrow-left"></i> Back to Home
                                </a>
                                <!-- Dark / Light Theme Toggle -->
                                <button type="button" class="theme-toggle" aria-label="Toggle Theme"
                                    title="Toggle Light / Dark Mode">
                                    <span class="theme-toggle-track">
                                        <span class="theme-toggle-icon theme-toggle-sun">
                                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none"
                                                    stroke="currentColor" stroke-width="2.5" stroke-linecap="round"
                                                    stroke-linejoin="round">
                                                    <circle cx="12" cy="12" r="4.5"></circle>
                                                    <line x1="12" y1="1.5" x2="12" y2="4"></line>
                                                    <line x1="12" y1="20" x2="12" y2="22.5"></line>
                                                    <line x1="4.5" y1="4.5" x2="6.3" y2="6.3"></line>
                                                    <line x1="17.7" y1="17.7" x2="19.5" y2="19.5"></line>
                                                    <line x1="1.5" y1="12" x2="4" y2="12"></line>
                                                    <line x1="20" y1="12" x2="22.5" y2="12"></line>
                                                    <line x1="4.5" y1="19.5" x2="6.3" y2="17.7"></line>
                                                    <line x1="17.7" y1="6.3" x2="19.5" y2="4.5"></line>
                                                </svg>
                                        </span>
                                        <span class="theme-toggle-icon theme-toggle-moon">
                                                <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor">
                                                    <path
                                                        d="M12 3a9 9 0 1 0 9 9c0-.46-.04-.92-.1-1.36a5.389 5.389 0 0 1-4.4 2.26 5.403 5.403 0 0 1-3.14-9.8c-.44-.06-.9-.1-1.36-.1z" />
                                                    <path d="M19 3l.6 1.4L21 5l-1.4.6L19 7l-.6-1.4L17 5l1.4-.6z" />
                                                    <path d="M21 10l.4.9.9.4-.9.4-.4.9-.4-.9-.9-.4.9-.4z" />
                                                </svg>
                                        </span>
                                        <span class="theme-toggle-thumb"></span>
                                    </span>
                                </button>
                            </div>

                            <div class="mb-4">
                                <h2 class="fw-extrabold text-dark mb-1">Welcome back</h2>
                                <p class="text-secondary small">Sign in to your role-based dashboard to continue.</p>
                            </div>

                            <!-- Alerts -->
                            <c:if test="${not empty errorMessage}">
                                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2"
                                    role="alert">
                                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                                    <div>${errorMessage}</div>
                                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                                </div>
                            </c:if>

                            <c:if test="${param.error != null}">
                                <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center gap-2"
                                    role="alert">
                                    <i class="bi bi-shield-exclamation fs-5"></i>
                                    <div>${param.error}</div>
                                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                                </div>
                            </c:if>

                            <c:if test="${param.registered == 'true'}">
                                <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2"
                                    role="alert">
                                    <i class="bi bi-check-circle-fill fs-5"></i>
                                    <div>Registration successful! You may now sign in.</div>
                                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                                </div>
                            </c:if>

                            <c:if test="${param.logout == 'true'}">
                                <div class="alert alert-info alert-dismissible fade show d-flex align-items-center gap-2"
                                    role="alert">
                                    <i class="bi bi-info-circle-fill fs-5"></i>
                                    <div>You have been safely signed out.</div>
                                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                                </div>
                            </c:if>

                            <form action="${pageContext.request.contextPath}/login" method="post" id="loginForm"
                                class="mb-4">
                                <div class="mb-3">
                                    <label for="email" class="form-label">Email Address</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                        <input type="email" class="form-control" id="email" name="email"
                                            placeholder="name@example.com"
                                            value="${enteredEmail != null ? enteredEmail : ''}" required
                                            autocomplete="email">
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <label for="password" class="form-label">Password</label>
                                    </div>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                        <input type="password" class="form-control" id="password" name="password"
                                            placeholder="Enter your password" required autocomplete="current-password">
                                        <button class="btn btn-outline-secondary toggle-password" type="button"
                                            data-target="password" title="Toggle password visibility">
                                            <i class="bi bi-eye"></i>
                                        </button>
                                    </div>
                                </div>

                                <div class="d-flex justify-content-between align-items-center mb-4">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" id="rememberMe" checked>
                                        <label class="form-check-label small text-secondary" for="rememberMe">
                                            Remember me on this device
                                        </label>
                                    </div>
                                </div>

                                <button type="submit" class="btn btn-teal w-100 py-2 fs-6 fw-semibold">
                                    <i class="bi bi-box-arrow-in-right me-2"></i>Sign In to Account
                                </button>
                            </form>

                            <div class="text-center mb-4">
                                <p class="text-secondary small mb-0">Don't have a patient account?
                                    <a href="${pageContext.request.contextPath}/register"
                                        class="text-teal fw-bold text-decoration-none">Create an account &rarr;</a>
                                </p>
                            </div>

                            <div class="p-3 rounded-3 bg-light border text-center text-muted small mt-2">
                                <i class="bi bi-shield-lock-fill text-teal me-1"></i>
                                Protected by multi-factor authentication and role-based data isolation.
                            </div>

                        </div>
                    </div>
                </div>
            </div>

            <jsp:include page="/WEB-INF/views/common/footer.jsp" />
        </body>

        </html>