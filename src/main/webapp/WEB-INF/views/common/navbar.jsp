<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <div class="top-navbar">
            <div class="d-flex align-items-center gap-3">
                <!-- Mobile Sidebar Toggle -->
                <button class="btn btn-sm btn-ghost d-lg-none p-1 fs-5" id="sidebarToggle" type="button"
                    aria-label="Toggle Navigation">
                    <i class="bi bi-list fs-4"></i>
                </button>

                <div class="d-none d-sm-block">
                    <div class="d-flex align-items-center gap-2 text-muted small">
                        <span class="fw-semibold">CareSync</span>
                        <span class="opacity-50">/</span>
                        <span
                            class="badge ${sessionScope.userRole == 'ADMIN' ? 'bg-danger-subtle text-danger border border-danger-subtle' : (sessionScope.userRole == 'DOCTOR' ? 'bg-teal-subtle text-teal border border-teal-subtle' : 'bg-primary-subtle text-primary-emphasis border border-primary-subtle')} text-uppercase px-2 py-1"
                            style="font-size: 0.72rem; letter-spacing: 0.04em;">
                            ${sessionScope.userRole} PORTAL
                        </span>
                    </div>
                </div>
            </div>

            <!-- Center Command Search Bar (Aceternity Inspired) -->
            <div class="header-search-bar d-none d-lg-block mx-auto">
                <i class="bi bi-search header-search-icon"></i>
                <input type="text" class="header-search-input" id="globalHeaderSearch"
                    placeholder="Search patients, records, staff..." autocomplete="off">
                <kbd class="header-search-kbd">⌘K</kbd>
            </div>

            <div class="d-flex align-items-center gap-2 gap-md-3">
                <!-- Live System Status Badge with Pulse Radar -->
                <div class="d-none d-md-flex align-items-center gap-2 px-3 py-1 bg-light rounded-pill border">
                    <span class="pulse-radar-dot"></span>
                    <span class="text-secondary small fw-medium" style="font-size: 0.78rem;">Live Hospital Node</span>
                </div>

                <!-- Notification Bell with Dropdown Preview -->
                <div class="dropdown">
                    <button class="header-icon-btn" type="button" data-bs-toggle="dropdown" aria-expanded="false"
                        title="System Notifications">
                        <i class="bi bi-bell fs-5"></i>
                        <span class="header-icon-badge"></span>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end shadow-lg border p-2 mt-2" style="width: 290px;">
                        <li class="px-2 py-1 pb-2 border-bottom d-flex justify-content-between align-items-center">
                            <span class="fw-bold small text-dark">Recent Notifications</span>
                            <span class="badge bg-teal-subtle text-teal" style="font-size: 0.65rem;">Live</span>
                        </li>
                        <li class="p-2 border-bottom">
                            <div class="d-flex align-items-start gap-2">
                                <i class="bi bi-check-circle-fill text-success mt-1"></i>
                                <div class="small">
                                    <div class="fw-semibold text-dark">Database Synced</div>
                                    <span class="text-muted" style="font-size: 0.72rem;">MySQL hospital ledger
                                        active</span>
                                </div>
                            </div>
                        </li>
                        <li class="p-2 border-bottom">
                            <div class="d-flex align-items-start gap-2">
                                <i class="bi bi-shield-lock-fill text-teal mt-1"></i>
                                <div class="small">
                                    <div class="fw-semibold text-dark">Security Guard Active</div>
                                    <span class="text-muted" style="font-size: 0.72rem;">Zero overlapping locks
                                        engaged</span>
                                </div>
                            </div>
                        </li>
                        <li class="pt-2 text-center">
                            <a href="${pageContext.request.contextPath}/admin/audit-logs"
                                class="text-teal small text-decoration-none fw-semibold">
                                View Audit Log &rarr;
                            </a>
                        </li>
                    </ul>
                </div>

                <!-- Dark / Light Theme Toggle -->
                <button type="button" class="theme-toggle" aria-label="Toggle Theme" title="Toggle Light / Dark Mode">
                    <span class="theme-toggle-track">
                        <span class="theme-toggle-icon theme-toggle-sun">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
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

                <!-- User Profile Dropdown Pill -->
                <div class="dropdown">
                    <a href="#"
                        class="d-flex align-items-center gap-2 text-decoration-none dropdown-toggle p-1 pe-2 rounded-pill border bg-light"
                        data-bs-toggle="dropdown">
                        <div class="sidebar-avatar"
                            style="width: 32px; height: 32px; font-size: 0.85rem; border: 2px solid var(--primary);">
                            ${sessionScope.userName != null ? sessionScope.userName.substring(0, 1) : 'U'}
                        </div>
                        <div class="d-none d-md-block text-start lh-1">
                            <div class="fw-bold small text-dark">${sessionScope.userName}</div>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end shadow-lg border-0 py-2 mt-2">
                        <li class="px-3 py-2 border-bottom">
                            <div class="fw-bold text-dark">${sessionScope.userName}</div>
                            <small class="text-muted">${sessionScope.userRole} Account</small>
                        </li>
                        <c:if test="${sessionScope.userRole == 'PATIENT'}">
                            <li><a class="dropdown-item py-2"
                                    href="${pageContext.request.contextPath}/patient/profile"><i
                                        class="bi bi-person me-2 text-muted"></i>My Profile</a></li>
                        </c:if>
                        <c:if test="${sessionScope.userRole == 'DOCTOR'}">
                            <li><a class="dropdown-item py-2"
                                    href="${pageContext.request.contextPath}/doctor/availability"><i
                                        class="bi bi-clock me-2 text-muted"></i>Availability</a></li>
                        </c:if>
                        <c:if test="${sessionScope.userRole == 'ADMIN'}">
                            <li><a class="dropdown-item py-2"
                                    href="${pageContext.request.contextPath}/admin/settings"><i
                                        class="bi bi-gear me-2 text-muted"></i>Settings</a></li>
                        </c:if>
                        <li>
                            <hr class="dropdown-divider">
                        </li>
                        <li>
                            <a class="dropdown-item py-2 text-danger" href="${pageContext.request.contextPath}/logout">
                                <i class="bi bi-box-arrow-right me-2"></i>Sign Out
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
        </div>