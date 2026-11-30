<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en">
        <jsp:include page="/WEB-INF/views/common/head.jsp">
            <jsp:param name="title" value="CareSync - Healthcare, Connected. Care, Simplified." />
        </jsp:include>

        <body>

    <!-- Public Modern Navigation Bar (Aceternity Glassmorphism) -->
    <nav class="navbar navbar-expand-lg sticky-top py-2 public-navbar">
        <div class="container">
            <a class="navbar-brand fw-extrabold fs-4 d-flex align-items-center gap-2" href="${pageContext.request.contextPath}/">
                <div class="d-flex align-items-center justify-content-center bg-teal text-white rounded-3 p-2" style="width: 38px; height: 38px; box-shadow: 0 4px 10px rgba(13, 148, 136, 0.35);">
                    <i class="bi bi-heart-pulse-fill fs-5"></i>
                </div>
                <span>Care<span class="text-teal">Sync</span></span>
            </a>
            <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
                <i class="bi bi-list fs-2"></i>
            </button>
            <div class="collapse navbar-collapse" id="navMenu">
                <ul class="navbar-nav mx-auto align-items-lg-center gap-1 gap-lg-3 py-2 py-lg-0">
                    <li class="nav-item">
                        <a class="nav-link fw-semibold active" href="#home">Home</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-semibold" href="#features">Services</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-semibold" href="#how-it-works">How It Works</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-semibold" href="#doctors">Specialists</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-semibold" href="#testimonials">Testimonials</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-semibold" href="#feedback">Feedback</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-semibold" href="#contact">Contact</a>
                    </li>
                </ul>
                <div class="d-flex align-items-center gap-3 mt-3 mt-lg-0">
                    <!-- Dark / Light Theme Toggle -->
                    <button type="button" class="theme-toggle" aria-label="Toggle Theme" title="Toggle Light / Dark Mode">
                        <span class="theme-toggle-track">
                            <span class="theme-toggle-icon theme-toggle-sun">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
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
                                    <path d="M12 3a9 9 0 1 0 9 9c0-.46-.04-.92-.1-1.36a5.389 5.389 0 0 1-4.4 2.26 5.403 5.403 0 0 1-3.14-9.8c-.44-.06-.9-.1-1.36-.1z" />
                                    <path d="M19 3l.6 1.4L21 5l-1.4.6L19 7l-.6-1.4L17 5l1.4-.6z" />
                                    <path d="M21 10l.4.9.9.4-.9.4-.4.9-.4-.9-.9-.4.9-.4z" />
                                </svg>
                            </span>
                            <span class="theme-toggle-thumb"></span>
                        </span>
                    </button>

                    <a href="${pageContext.request.contextPath}/login" class="btn btn-signin-header px-3 py-2 rounded-3">
                        <i class="bi bi-box-arrow-in-right me-1"></i>Sign In
                    </a>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-glow-teal px-4 py-2 rounded-3">
                        Get Started <i class="bi bi-arrow-right ms-1"></i>
                    </a>
                </div>
            </div>
        </div>
    </nav>

                <!-- Hero Section (Aceternity Inspired Dot Matrix & Radiant Spotlight) -->
                <section id="home" class="py-5 hero-aceternity-bg position-relative">
                    <div class="hero-spotlight" style="top: -150px; left: 10%;"></div>
                    <div class="hero-spotlight"
                        style="bottom: -150px; right: 5%; background: radial-gradient(circle, rgba(99, 102, 241, 0.12) 0%, rgba(13, 148, 136, 0.08) 40%, transparent 70%);">
                    </div>

                    <div class="container py-lg-5 position-relative z-1">
                        <div class="row align-items-center g-5">
                            <div class="col-lg-6">
                                <div class="shiny-badge mb-3">
                                    <span class="badge bg-teal rounded-pill px-2 py-1" style="font-size: 0.7rem;">NEW
                                        2.0</span>
                                    <span>The Modern Healthcare Management Suite</span>
                                </div>
                                <h1 class="display-4 fw-extrabold text-dark mb-4 lh-sm">
                                    Healthcare, Connected. <br>
                                    <span class="text-teal">Care, Simplified.</span>
                                </h1>
                                <p class="lead text-secondary mb-4" style="font-size: 1.15rem; line-height: 1.7;">
                                    CareSync empowers patients, physicians, and clinic administrators with conflict-free
                                    appointment booking, electronic health records, diagnostic prescriptions, and
                                    automated schedule synchronization.
                                </p>
                                <div class="d-flex flex-wrap gap-3 mb-4">
                                    <a href="${pageContext.request.contextPath}/register"
                                        class="btn btn-glow-teal btn-lg px-4 py-3 fs-6 rounded-3">
                                        <i class="bi bi-person-plus me-2"></i>Get Started Free
                                    </a>
                                    <a href="${pageContext.request.contextPath}/login"
                                        class="btn btn-glass-hero btn-lg px-4 py-3 fs-6 rounded-3">
                                        <i class="bi bi-calendar2-check me-2"></i>Find a Doctor
                                    </a>
                                </div>
                                <div class="d-flex align-items-center gap-4 text-muted small pt-2">
                                    <div class="d-flex align-items-center gap-2">
                                        <i class="bi bi-shield-check text-success fs-5"></i>
                                        <span class="text-secondary fw-medium">Zero Booking Conflicts</span>
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <i class="bi bi-clock-history text-teal fs-5"></i>
                                        <span class="text-secondary fw-medium">24/7 Digital Records</span>
                                    </div>
                                </div>
                            </div>

                            <div class="col-lg-6">
                                <div class="position-relative">
                                    <!-- Dashboard Visual Preview Card -->
                                    <div
                                        class="card card-custom border-0 shadow-lg rounded-4 overflow-hidden position-relative z-1">
                                        <!-- Card Header simulating UI -->
                                        <div
                                            class="p-3 bg-light border-bottom d-flex align-items-center justify-content-between">
                                            <div class="d-flex align-items-center gap-2">
                                                <span class="rounded-circle bg-danger"
                                                    style="width: 10px; height: 10px; display: inline-block;"></span>
                                                <span class="rounded-circle bg-warning"
                                                    style="width: 10px; height: 10px; display: inline-block;"></span>
                                                <span class="rounded-circle bg-success"
                                                    style="width: 10px; height: 10px; display: inline-block;"></span>
                                                <span
                                                    class="ms-2 small text-muted font-monospace">caresync.local/portal</span>
                                            </div>
                                            <span class="badge bg-teal-subtle text-teal fw-bold">Live Node</span>
                                        </div>

                                        <div class="p-4">
                                            <div class="d-flex justify-content-between align-items-center mb-3">
                                                <div>
                                                    <h6 class="fw-bold mb-0">Today's Clinic Overview</h6>
                                                    <small class="text-muted">Real-time patient throughput</small>
                                                </div>
                                                <span
                                                    class="badge bg-success-subtle text-success border border-success-subtle px-2 py-1">Active</span>
                                            </div>

                                            <div class="row g-2 mb-3">
                                                <div class="col-4">
                                                    <div class="p-3 bg-light rounded-3 text-center border">
                                                        <div class="fs-4 fw-bold text-dark">12</div>
                                                        <small class="text-muted" style="font-size: 0.7rem;">Today's
                                                            Visits</small>
                                                    </div>
                                                </div>
                                                <div class="col-4">
                                                    <div
                                                        class="p-3 bg-teal-subtle rounded-3 text-center border border-teal-subtle">
                                                        <div class="fs-4 fw-bold text-teal">98%</div>
                                                        <small class="text-teal"
                                                            style="font-size: 0.7rem;">Confirmed</small>
                                                    </div>
                                                </div>
                                                <div class="col-4">
                                                    <div class="p-3 bg-light rounded-3 text-center border">
                                                        <div class="fs-4 fw-bold text-dark">&lt; 15m</div>
                                                        <small class="text-muted" style="font-size: 0.7rem;">Avg.
                                                            Wait</small>
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="p-3 bg-light rounded-3 border mb-3">
                                                <div class="d-flex justify-content-between align-items-center">
                                                    <div class="d-flex align-items-center gap-2">
                                                        <div class="p-2 bg-teal text-white rounded-circle fs-6">
                                                            <i class="bi bi-person-fill"></i>
                                                        </div>
                                                        <div>
                                                            <div class="fw-bold small">Next Consult: John Doe</div>
                                                            <small class="text-muted">Cardiology &bull; 09:00 AM</small>
                                                        </div>
                                                    </div>
                                                    <span class="badge bg-primary px-2 py-1">CONFIRMED</span>
                                                </div>
                                            </div>

                                            <div
                                                class="p-3 rounded-3 bg-teal-subtle border border-teal-subtle d-flex align-items-center gap-2 small text-teal mb-0">
                                                <i class="bi bi-shield-check fs-5"></i>
                                                <div>
                                                    <strong>Hospital Node Connected:</strong> Real-time clinical
                                                    scheduling and encrypted patient records active.
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Features Section -->
                <section id="features" class="py-5 bg-white border-top">
                    <div class="container py-lg-4">
                        <div class="text-center max-w-xl mx-auto mb-5" style="max-width: 650px;">
                            <span class="badge bg-teal-subtle text-teal fw-bold text-uppercase px-3 py-1 mb-2">Core
                                Services</span>
                            <h2 class="display-6 fw-bold">Built for Comprehensive Clinical Management</h2>
                            <p class="text-secondary">A unified experience engineered for patient convenience, medical
                                accuracy, and administrative visibility.</p>
                        </div>

                        <div class="row g-4">
                            <div class="col-md-6 col-lg-3">
                                <div class="card card-custom h-100 p-4 border">
                                    <div class="stat-icon bg-teal-subtle text-teal mb-3">
                                        <i class="bi bi-calendar2-check-fill fs-3"></i>
                                    </div>
                                    <h5 class="fw-bold mb-2">Easy Appointment Booking</h5>
                                    <p class="text-secondary small mb-0">Browse certified specialists by medical field,
                                        inspect real-time available time slots, and schedule consultations with
                                        immediate confirmation.</p>
                                </div>
                            </div>

                            <div class="col-md-6 col-lg-3">
                                <div class="card card-custom h-100 p-4 border">
                                    <div class="stat-icon bg-primary-subtle text-primary mb-3">
                                        <i class="bi bi-file-earmark-medical-fill fs-3"></i>
                                    </div>
                                    <h5 class="fw-bold mb-2">Digital Medical Records</h5>
                                    <p class="text-secondary small mb-0">Secure electronic health records where doctors
                                        record clinical diagnoses, issue digital prescriptions, and attach personalized
                                        follow-up instructions.</p>
                                </div>
                            </div>

                            <div class="col-md-6 col-lg-3">
                                <div class="card card-custom h-100 p-4 border">
                                    <div class="stat-icon bg-info-subtle text-info mb-3">
                                        <i class="bi bi-person-badge-fill fs-3"></i>
                                    </div>
                                    <h5 class="fw-bold mb-2">Verified Specialists</h5>
                                    <p class="text-secondary small mb-0">Access top medical practitioners across
                                        Cardiology, Dermatology, Pediatrics, and general healthcare with transparent
                                        credentials and fees.</p>
                                </div>
                            </div>

                            <div class="col-md-6 col-lg-3">
                                <div class="card card-custom h-100 p-4 border">
                                    <div class="stat-icon bg-success-subtle text-success mb-3">
                                        <i class="bi bi-shield-lock-fill fs-3"></i>
                                    </div>
                                    <h5 class="fw-bold mb-2">Secure Healthcare Access</h5>
                                    <p class="text-secondary small mb-0">Strict role-based authorization filters
                                        (`AuthFilter`) and BCrypt credential encryption ensure patient data is strictly
                                        accessible only by authorized personnel.</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- How It Works Section -->
                <section id="how-it-works" class="py-5 bg-light border-top">
                    <div class="container py-lg-4">
                        <div class="text-center max-w-xl mx-auto mb-5" style="max-width: 650px;">
                            <span class="badge bg-teal-subtle text-teal fw-bold text-uppercase px-3 py-1 mb-2">Patient
                                Journey</span>
                            <h2 class="display-6 fw-bold">How CareSync Works</h2>
                            <p class="text-secondary">Streamlined in 3 simple steps to connect you with premier medical
                                specialists.</p>
                        </div>

                        <div class="row g-4">
                            <div class="col-md-4">
                                <div class="p-4 bg-white rounded-4 border h-100 position-relative shadow-xs">
                                    <div class="d-inline-flex align-items-center justify-content-center bg-teal text-white rounded-circle fw-bold mb-3"
                                        style="width: 44px; height: 44px; font-size: 1.1rem;">
                                        1
                                    </div>
                                    <h5 class="fw-bold mb-2">Create Your Account</h5>
                                    <p class="text-secondary small mb-0">Register in under a minute with your contact
                                        information, date of birth, and blood group to initiate your electronic patient
                                        profile.</p>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="p-4 bg-white rounded-4 border h-100 position-relative shadow-xs">
                                    <div class="d-inline-flex align-items-center justify-content-center bg-teal text-white rounded-circle fw-bold mb-3"
                                        style="width: 44px; height: 44px; font-size: 1.1rem;">
                                        2
                                    </div>
                                    <h5 class="fw-bold mb-2">Book an Appointment</h5>
                                    <p class="text-secondary small mb-0">Browse our certified medical team, pick your
                                        convenient date and consultation window, and describe your symptoms or visit
                                        reasons.</p>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="p-4 bg-white rounded-4 border h-100 position-relative shadow-xs">
                                    <div class="d-inline-flex align-items-center justify-content-center bg-teal text-white rounded-circle fw-bold mb-3"
                                        style="width: 44px; height: 44px; font-size: 1.1rem;">
                                        3
                                    </div>
                                    <h5 class="fw-bold mb-2">Connect with Your Doctor</h5>
                                    <p class="text-secondary small mb-0">Attend your scheduled appointment, receive
                                        certified clinical diagnoses and digital prescriptions, and review your records
                                        anytime.</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Doctor Specialists Showcase -->
                <section id="doctors" class="py-5 bg-white border-top">
                    <div class="container py-lg-4">
                        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-5">
                            <div>
                                <span
                                    class="badge bg-teal-subtle text-teal fw-bold text-uppercase px-3 py-1 mb-2">Medical
                                    Team</span>
                                <h2 class="display-6 fw-bold mb-0">Meet Our Specialists</h2>
                            </div>
                            <div class="mt-3 mt-md-0">
                                <a href="${pageContext.request.contextPath}/register" class="btn btn-outline-teal">
                                    Schedule a Visit <i class="bi bi-arrow-right ms-1"></i>
                                </a>
                            </div>
                        </div>

                        <div class="row g-4">
                            <c:forEach items="${doctors}" var="doc">
                                <div class="col-md-6 col-lg-4">
                                    <div class="card card-custom h-100 p-4 d-flex flex-column border">
                                        <div class="d-flex align-items-center gap-3 mb-3">
                                            <div class="sidebar-avatar"
                                                style="width: 52px; height: 52px; font-size: 1.25rem;">
                                                ${doc.fullName.substring(0, 1)}
                                            </div>
                                            <div>
                                                <h5 class="fw-bold mb-1">${doc.fullName}</h5>
                                                <span class="badge badge-specialization">
                                                    <i class="bi bi-patch-check-fill me-1"></i>${not empty
                                                    doc.specialization ? doc.specialization : 'General Medicine'}
                                                </span>
                                            </div>
                                        </div>

                                        <div class="small text-muted mb-2">
                                            <i
                                                class="bi bi-mortarboard-fill text-secondary me-1"></i>${doc.qualification}
                                        </div>
                                        <p class="small text-secondary mb-3 flex-grow-1" style="line-height: 1.6;">
                                            ${doc.bio}</p>

                                        <div
                                            class="border-top pt-3 mt-auto d-flex justify-content-between align-items-center">
                                            <div>
                                                <span class="small text-muted d-block">Consultation</span>
                                                <span class="fw-bold text-dark fs-5">$${doc.consultationFee}</span>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/register"
                                                class="btn btn-sm btn-teal px-3 py-2">
                                                Book Visit
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </section>

                <!-- Benefits Section -->
                <section class="py-5 bg-light border-top">
                    <div class="container py-lg-4">
                        <div class="row align-items-center g-5">
                            <div class="col-lg-6">
                                <span class="badge bg-teal-subtle text-teal fw-bold text-uppercase px-3 py-1 mb-2">Why
                                    Choose Us</span>
                                <h2 class="display-6 fw-bold mb-4">A Modern Platform Designed for Better Health Outcomes
                                </h2>
                                <div class="d-grid gap-3">
                                    <div class="d-flex gap-3">
                                        <div class="p-2 bg-teal text-white rounded-3 h-100 mt-1">
                                            <i class="bi bi-check2-circle fs-5"></i>
                                        </div>
                                        <div>
                                            <h6 class="fw-bold mb-1">Concurrency Protected Scheduling</h6>
                                            <p class="text-secondary small mb-0">Built-in database transaction locks
                                                prevent overlapping slots and double-booking mistakes.</p>
                                        </div>
                                    </div>
                                    <div class="d-flex gap-3">
                                        <div class="p-2 bg-teal text-white rounded-3 h-100 mt-1">
                                            <i class="bi bi-bell-fill fs-5"></i>
                                        </div>
                                        <div>
                                            <h6 class="fw-bold mb-1">Automated Background Reminders</h6>
                                            <p class="text-secondary small mb-0">Multithreaded simulation daemon scans
                                                upcoming visits to dispatch alerts prior to consultations.</p>
                                        </div>
                                    </div>
                                    <div class="d-flex gap-3">
                                        <div class="p-2 bg-teal text-white rounded-3 h-100 mt-1">
                                            <i class="bi bi-lock-fill fs-5"></i>
                                        </div>
                                        <div>
                                            <h6 class="fw-bold mb-1">Enterprise Grade Security</h6>
                                            <p class="text-secondary small mb-0">Encrypted user passwords with BCrypt
                                                salt hashing and strict session-based access control.</p>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="col-lg-6">
                                <div class="p-4 p-md-5 bg-teal text-white rounded-4 shadow-elevated">
                                    <h3 class="fw-bold mb-3">Ready to Connect Your Healthcare?</h3>
                                    <p class="text-white-50 mb-4">Join thousands of patients and certified healthcare
                                        specialists. Schedule visits, view electronic health records, and access care
                                        seamlessly.</p>
                                    <div class="d-flex flex-wrap gap-3">
                                        <a href="${pageContext.request.contextPath}/register"
                                            class="btn btn-light text-teal fw-bold px-4 py-2 rounded-3">
                                            <i class="bi bi-person-plus me-1"></i>Register as Patient
                                        </a>
                                        <a href="${pageContext.request.contextPath}/login"
                                            class="btn btn-outline-light px-4 py-2 rounded-3">
                                            <i class="bi bi-box-arrow-in-right me-1"></i>Sign In to Portal
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Testimonials Section -->
                <section id="testimonials" class="py-5 border-top">
                    <div class="container py-lg-4">
                        <div class="text-center max-w-700 mx-auto mb-5">
                            <span class="badge bg-teal-subtle text-teal fw-bold px-3 py-1 rounded-pill mb-2">COMMUNITY
                                EXPERIENCES</span>
                            <h2 class="display-6 fw-extrabold text-dark mb-2">Trusted Care. Real Experiences.</h2>
                            <p class="text-secondary lead fs-6">Discover what patients and healthcare professionals
                                value about a connected healthcare experience.</p>
                        </div>

                        <div class="row g-4">
                            <!-- Testimonial 1 -->
                            <div class="col-md-4">
                                <div class="card card-custom h-100 p-4 border d-flex flex-column">
                                    <div class="d-flex align-items-center gap-1 text-warning mb-3">
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                    </div>
                                    <p class="text-secondary small mb-4 flex-grow-1" style="line-height: 1.7;">
                                        "Scheduling routine cardiology consultations through CareSync eliminated phone
                                        wait times. Being able to access my prescription history and doctor diagnosis
                                        notes directly from home is invaluable."
                                    </p>
                                    <div class="d-flex align-items-center gap-3 pt-3 border-top">
                                        <div class="sidebar-avatar"
                                            style="width: 44px; height: 44px; font-size: 1rem; border: 2px solid var(--primary);">
                                            ER
                                        </div>
                                        <div>
                                            <div class="fw-bold text-dark small">Elena Rostova</div>
                                            <small class="text-muted">Primary Care Patient</small>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- Testimonial 2 -->
                            <div class="col-md-4">
                                <div class="card card-custom h-100 p-4 border d-flex flex-column">
                                    <div class="d-flex align-items-center gap-1 text-warning mb-3">
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                    </div>
                                    <p class="text-secondary small mb-4 flex-grow-1" style="line-height: 1.7;">
                                        "The synchronized scheduling system has streamlined outpatient clinic
                                        throughput. Concurrency locks ensure zero double-bookings, giving physicians
                                        more time to focus on quality patient care."
                                    </p>
                                    <div class="d-flex align-items-center gap-3 pt-3 border-top">
                                        <div class="sidebar-avatar"
                                            style="width: 44px; height: 44px; font-size: 1rem; border: 2px solid #0284c7;">
                                            LM
                                        </div>
                                        <div>
                                            <div class="fw-bold text-dark small">Dr. Leonard McCoy</div>
                                            <small class="text-teal">Chief Medical Officer</small>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- Testimonial 3 -->
                            <div class="col-md-4">
                                <div class="card card-custom h-100 p-4 border d-flex flex-column">
                                    <div class="d-flex align-items-center gap-1 text-warning mb-3">
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                        <i class="bi bi-star-fill"></i>
                                    </div>
                                    <p class="text-secondary small mb-4 flex-grow-1" style="line-height: 1.7;">
                                        "Managing multiple family members' health appointments, digital invoices, and
                                        laboratory reports from a single dashboard provides complete transparency and
                                        peace of mind."
                                    </p>
                                    <div class="d-flex align-items-center gap-3 pt-3 border-top">
                                        <div class="sidebar-avatar"
                                            style="width: 44px; height: 44px; font-size: 1rem; border: 2px solid #8b5cf6;">
                                            DC
                                        </div>
                                        <div>
                                            <div class="fw-bold text-dark small">David Chen</div>
                                            <small class="text-muted">Family Caregiver</small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="text-center mt-4">
                            <small class="text-muted">
                                <i class="bi bi-shield-check text-teal me-1"></i>Illustrative healthcare perspectives
                                reflecting clinical workflow benefits during hospital digital deployment.
                            </small>
                        </div>
                    </div>
                </section>

                <!-- Homepage Feedback Section -->
                <section id="feedback" class="py-5 bg-light border-top">
                    <div class="container py-lg-4">
                        <div class="row justify-content-center">
                            <div class="col-lg-8">
                                <div class="text-center mb-4">
                                    <span
                                        class="badge bg-teal-subtle text-teal fw-bold px-3 py-1 rounded-pill mb-2">COMMUNITY
                                        VOICES</span>
                                    <h2 class="display-6 fw-extrabold text-dark mb-2">Help Us Improve Your Healthcare
                                        Experience</h2>
                                    <p class="text-secondary lead fs-6">Your feedback helps us make healthcare services
                                        more accessible and convenient.</p>
                                </div>

                                <!-- Feedback Submission Alerts -->
                                <c:if test="${param.feedbackSuccess == 'true'}">
                                    <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-4"
                                        role="alert">
                                        <i class="bi bi-check-circle-fill fs-5"></i>
                                        <div>Thank you for your valuable feedback! Your submission has been securely
                                            transmitted to hospital administration.</div>
                                        <button type="button" class="btn-close ms-auto"
                                            data-bs-dismiss="alert"></button>
                                    </div>
                                </c:if>

                                <c:if test="${not empty param.error}">
                                    <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-4"
                                        role="alert">
                                        <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                                        <div>${param.error}</div>
                                        <button type="button" class="btn-close ms-auto"
                                            data-bs-dismiss="alert"></button>
                                    </div>
                                </c:if>

                                <!-- Feedback Form Card -->
                                <div class="card card-custom p-4 p-md-5 border shadow-sm">
                                    <form action="${pageContext.request.contextPath}/feedback" method="post"
                                        id="homepageFeedbackForm">
                                        <!-- Anti-spam Honeypot (hidden from humans) -->
                                        <input type="text" name="website_url" style="display:none !important;"
                                            tabindex="-1" autocomplete="off">

                                        <div class="row g-3 mb-3">
                                            <div class="col-md-6">
                                                <label for="feedbackName" class="form-label small fw-semibold">Your Name
                                                    <span class="text-muted">(Optional)</span></label>
                                                <div class="input-group">
                                                    <span class="input-group-text"><i class="bi bi-person"></i></span>
                                                    <input type="text" class="form-control" id="feedbackName"
                                                        name="name" placeholder="Leave blank for anonymous">
                                                </div>
                                            </div>
                                            <div class="col-md-6">
                                                <label for="feedbackEmail" class="form-label small fw-semibold">Email
                                                    Address <span class="text-muted">(Optional)</span></label>
                                                <div class="input-group">
                                                    <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                                    <input type="email" class="form-control" id="feedbackEmail"
                                                        name="email" placeholder="For follow-up updates">
                                                </div>
                                            </div>
                                        </div>

                                        <div class="row g-3 mb-3">
                                            <div class="col-md-6">
                                                <label for="feedbackCategory"
                                                    class="form-label small fw-semibold">Feedback Category <span
                                                        class="text-danger">*</span></label>
                                                <select class="form-select" id="feedbackCategory" name="category"
                                                    required>
                                                    <option value="Appointment Booking" selected>Appointment Booking
                                                    </option>
                                                    <option value="Doctor Experience">Doctor Experience</option>
                                                    <option value="Website Experience">Website Experience</option>
                                                    <option value="General Feedback">General Feedback</option>
                                                    <option value="Suggestions">Suggestions</option>
                                                </select>
                                            </div>
                                            <div class="col-md-6">
                                                <label for="feedbackRating" class="form-label small fw-semibold">Overall
                                                    Rating <span class="text-danger">*</span></label>
                                                <select class="form-select" id="feedbackRating" name="rating" required>
                                                    <option value="5" selected>★★★★★ - Excellent (5 Stars)</option>
                                                    <option value="4">★★★★☆ - Very Good (4 Stars)</option>
                                                    <option value="3">★★★☆☆ - Good (3 Stars)</option>
                                                    <option value="2">★★☆☆☆ - Fair (2 Stars)</option>
                                                    <option value="1">★☆☆☆☆ - Needs Improvement (1 Star)</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="mb-4">
                                            <label for="feedbackMessage" class="form-label small fw-semibold">Your
                                                Feedback Message <span class="text-danger">*</span></label>
                                            <textarea class="form-control" id="feedbackMessage" name="message" rows="4"
                                                placeholder="Share your experience, suggestions, or ideas for improving our clinical services..."
                                                required></textarea>
                                        </div>

                                        <div
                                            class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
                                            <div class="small text-muted">
                                                <i class="bi bi-lock-fill text-teal me-1"></i>Feedback is reviewed
                                                privately by hospital administration.
                                            </div>
                                            <button type="submit" class="btn btn-teal px-4 py-2 fw-semibold">
                                                <i class="bi bi-send-fill me-2"></i>Submit Feedback
                                            </button>
                                        </div>
                                    </form>
                                </div>

                            </div>
                        </div>
                    </div>
                </section>

                <!-- Comprehensive Modern Hospital Footer -->
                <footer id="contact" class="bg-dark text-white pt-5 pb-4 border-top">
                    <div class="container">
                        <div class="row g-4 mb-4">
                            <div class="col-lg-4">
                                <div class="d-flex align-items-center gap-2 mb-3">
                                    <div class="d-flex align-items-center justify-content-center bg-teal text-white rounded-3 p-2"
                                        style="width: 36px; height: 36px;">
                                        <i class="bi bi-heart-pulse-fill fs-5"></i>
                                    </div>
                                    <span class="fs-4 fw-bold">Care<span class="text-teal">Sync</span></span>
                                </div>
                                <p class="text-secondary small mb-3">
                                    Centralized healthcare management platform uniting patient services, certified
                                    specialists, pharmacy fulfillment, and inpatient admissions.
                                </p>
                                <div class="text-secondary small">
                                    <div><i class="bi bi-geo-alt-fill text-teal me-2"></i>${settings.hospital_address !=
                                        null ? settings.hospital_address : '742 Evergreen Terrace, Medical District'}
                                    </div>
                                    <div class="mt-1"><i
                                            class="bi bi-envelope-fill text-teal me-2"></i>${settings.contact_email !=
                                        null ? settings.contact_email : 'contact@caresync.com'}</div>
                                    <div class="mt-1"><i
                                            class="bi bi-telephone-fill text-teal me-2"></i>${settings.contact_phone !=
                                        null ? settings.contact_phone : '+1 (555) 234-5678'}</div>
                                </div>
                            </div>

                            <div class="col-6 col-lg-2">
                                <h6 class="fw-bold text-white mb-3">Navigation</h6>
                                <ul class="list-unstyled text-secondary small d-grid gap-2">
                                    <li><a href="#home" class="text-secondary text-decoration-none hover-white">Home</a>
                                    </li>
                                    <li><a href="#features"
                                            class="text-secondary text-decoration-none hover-white">Services</a></li>
                                    <li><a href="#how-it-works"
                                            class="text-secondary text-decoration-none hover-white">Workflow</a></li>
                                    <li><a href="#doctors"
                                            class="text-secondary text-decoration-none hover-white">Specialists</a></li>
                                    <li><a href="#testimonials"
                                            class="text-secondary text-decoration-none hover-white">Testimonials</a>
                                    </li>
                                    <li><a href="#feedback"
                                            class="text-secondary text-decoration-none hover-white">Feedback</a></li>
                                </ul>
                            </div>

                            <div class="col-6 col-lg-2">
                                <h6 class="fw-bold text-white mb-3">Portals</h6>
                                <ul class="list-unstyled text-secondary small d-grid gap-2">
                                    <li><a href="${pageContext.request.contextPath}/login"
                                            class="text-secondary text-decoration-none hover-white">Patient Portal</a>
                                    </li>
                                    <li><a href="${pageContext.request.contextPath}/login"
                                            class="text-secondary text-decoration-none hover-white">Doctor Dashboard</a>
                                    </li>
                                    <li><a href="${pageContext.request.contextPath}/login"
                                            class="text-secondary text-decoration-none hover-white">Admin Management</a>
                                    </li>
                                    <li><a href="${pageContext.request.contextPath}/register"
                                            class="text-secondary text-decoration-none hover-white">New Registration</a>
                                    </li>
                                </ul>
                            </div>

                            <div class="col-lg-4">
                                <h6 class="fw-bold text-white mb-3">Enterprise Care Platform</h6>
                                <p class="text-secondary small mb-3">
                                    CareSync is an integrated healthcare management platform engineered with row-level
                                    transaction locks, role-based encryption, and centralized medical record workflows.
                                </p>
                                <div
                                    class="p-3 rounded-3 bg-secondary bg-opacity-10 border border-secondary border-opacity-25 small text-secondary">
                                    <i class="bi bi-shield-check text-teal me-2"></i>Engineered with strict patient
                                    confidentiality standards and enterprise security protocols.
                                </div>
                            </div>
                        </div>

                        <div
                            class="border-top border-secondary border-opacity-25 pt-4 d-flex flex-column flex-md-row justify-content-between align-items-center gap-2 small text-secondary">
                            <div>&copy; 2026 CareSync Healthcare Systems. All rights reserved.</div>
                            <div class="d-flex gap-3">
                                <span>Privacy Policy</span>
                                <span>Terms of Service</span>
                                <span>HIPAA Compliance</span>
                                <span>Security Whitepaper</span>
                            </div>
                        </div>
                    </div>
                </footer>

                <jsp:include page="/WEB-INF/views/common/footer.jsp" />
        </body>

        </html>