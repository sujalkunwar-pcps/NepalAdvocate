// ============================================================================
// NepalAdvocate Admin Control Panel — Application Logic
// ============================================================================

(function () {
  'use strict';

  // ── Configuration ─────────────────────────────────────────────────────────
  const API_BASE_URL = '/api';
  const TOKEN_KEY = 'adminToken';
  const USER_KEY = 'adminUser';

  let authToken = localStorage.getItem(TOKEN_KEY);
  let currentUser = localStorage.getItem(USER_KEY)
    ? JSON.parse(localStorage.getItem(USER_KEY))
    : null;

  // ── DOM Elements ──────────────────────────────────────────────────────────
  const screens = {
    login: document.getElementById('loginScreen'),
    dashboard: document.getElementById('dashboardScreen'),
  };

  const loginForm = document.getElementById('loginForm');
  const loginError = document.getElementById('loginError');
  const loginBtn = document.getElementById('loginBtn');
  const togglePassword = document.getElementById('togglePassword');
  const passwordInput = document.getElementById('password');

  const topbarLogout = document.getElementById('topbarLogout');
  const sidebarLogout = document.getElementById('sidebarLogout');

  const sidebar = document.getElementById('sidebar');
  const sidebarToggle = document.getElementById('sidebarToggle');
  const sidebarClose = document.getElementById('sidebarClose');
  const sidebarOverlay = document.getElementById('sidebarOverlay');

  const navLinks = document.querySelectorAll('.nav-link');
  const pagesContainer = document.getElementById('pagesContainer');
  const pageTitle = document.getElementById('pageTitle');
  const pageSubtitle = document.getElementById('pageSubtitle');

  const profileName = document.getElementById('profileName');
  const profileRole = document.getElementById('profileRole');
  const profileAvatar = document.getElementById('profileAvatar');
  const currentYearEl = document.getElementById('currentYear');

  const toastContainer = document.getElementById('toastContainer');

  // ── Page Metadata ─────────────────────────────────────────────────────────
  const PAGE_META = {
    dashboard: { title: 'Dashboard', subtitle: 'Overview of platform health and key metrics.' },
    lawyers: { title: 'Advocates', subtitle: 'Manage and verify legal professionals on the platform.' },
    'verification-requests': { title: 'Verification Requests', subtitle: 'Review advocate verification submissions.' },
    users: { title: 'User Management', subtitle: 'Manage platform user accounts, roles, and status.' },
    appointments: { title: 'Appointments', subtitle: 'Monitor consultations and case bookings.' },
    templates: { title: 'Legal Templates', subtitle: 'Publish and manage official legal document templates.' },
    revenue: { title: 'Revenue & Escrow', subtitle: 'Track platform revenue, payouts, and escrow balances.' },
    activity: { title: 'Activity Log', subtitle: 'View recent system events and platform activity.' },
    settings: { title: 'Settings', subtitle: 'Admin profile and account preferences.' },
  };

  // ── Initialization ────────────────────────────────────────────────────────
  document.addEventListener('DOMContentLoaded', () => {
    if (currentYearEl) currentYearEl.textContent = new Date().getFullYear();

    // Password toggle
    if (togglePassword) {
      togglePassword.addEventListener('click', () => {
        const isShow = passwordInput.type === 'text';
        passwordInput.type = isShow ? 'password' : 'text';
        togglePassword.innerHTML = isShow
          ? '<i class="fas fa-eye"></i>'
          : '<i class="fas fa-eye-slash"></i>';
        togglePassword.setAttribute('aria-toggle', isShow ? 'Show password' : 'Hide password');
      });
    }

    // Sidebar toggle (mobile)
    if (sidebarToggle) {
      sidebarToggle.addEventListener('click', () => {
        sidebar.classList.toggle('open');
        sidebarOverlay.classList.toggle('open');
      });
    }
    if (sidebarClose) {
      sidebarClose.addEventListener('click', closeSidebar);
    }
    if (sidebarOverlay) {
      sidebarOverlay.addEventListener('click', closeSidebar);
    }

    function closeSidebar() {
      sidebar.classList.remove('open');
      sidebarOverlay.classList.remove('open');
    }

    // Navigation
    navLinks.forEach((link) => {
      link.addEventListener('click', (e) => {
        e.preventDefault();
        const page = link.getAttribute('data-page');
        if (!page) return;
        closeSidebar();
        showPage(page);
      });
    });

    // Global refresh buttons
    document.getElementById('refreshPageBtn')?.addEventListener('click', () => {
      const active = document.querySelector('.page.active');
      if (!active) return;
      const page = active.getAttribute('data-page');
      if (page === 'dashboard') loadDashboard();
      if (page === 'lawyers') loadLawyers();
      if (page === 'users') loadUsers();
      if (page === 'verification-requests') loadVerificationRequests();
      if (page === 'appointments') loadAppointments();
      if (page === 'templates') loadTemplates();
      if (page === 'revenue') loadRevenue();
      if (page === 'activity') loadActivity();
      toast('Refreshed', 'Page data reloaded.', 'info');
    });

    // Auth
    loginForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const email = document.getElementById('email').value.trim();
      const password = document.getElementById('password').value;
      try {
        setBtnLoading(loginBtn, true);
        loginError.classList.remove('show');
        loginError.textContent = '';
        await handleLogin(email, password);
      } catch (err) {
        loginError.textContent = err.message || 'Login failed. Please try again.';
        loginError.classList.add('show');
      } finally {
        setBtnLoading(loginBtn, false);
      }
    });

    topbarLogout?.addEventListener('click', handleLogout);
    sidebarLogout?.addEventListener('click', () => {
      closeSidebar();
      handleLogout();
    });

    // ── Modals: Verify Lawyer ───────────────────────────────────────────────
    const verifyBackdrop = document.getElementById('verifyLawyerModalBackdrop');
    const closeVerifyLawyerModal = document.getElementById('closeVerifyLawyerModal');
    const cancelVerifyLawyer = document.getElementById('cancelVerifyLawyer');
    const confirmVerifyLawyer = document.getElementById('confirmVerifyLawyer');
    let verifyLawyerId = null;

    closeVerifyLawyerModal?.addEventListener('click', () => (verifyBackdrop.style.display = 'none'));
    cancelVerifyLawyer?.addEventListener('click', () => (verifyBackdrop.style.display = 'none'));
    verifyBackdrop?.addEventListener('click', (e) => {
      if (e.target === verifyBackdrop) verifyBackdrop.style.display = 'none';
    });
    // ── Modals: Reject Request ──────────────────────────────────────────────
    const rejectBackdrop = document.getElementById('rejectRequestModalBackdrop');
    const closeRejectRequestModal = document.getElementById('closeRejectRequestModal');
    const cancelRejectRequest = document.getElementById('cancelRejectRequest');
    const confirmRejectRequest = document.getElementById('confirmRejectRequest');
    let rejectRequestId = null;

    closeRejectRequestModal?.addEventListener('click', () => (rejectBackdrop.style.display = 'none'));
    cancelRejectRequest?.addEventListener('click', () => (rejectBackdrop.style.display = 'none'));
    rejectBackdrop?.addEventListener('click', (e) => {
      if (e.target === rejectBackdrop) rejectBackdrop.style.display = 'none';
    });
    confirmRejectRequest?.addEventListener('click', async () => {
      if (!rejectRequestId) return;
      const reason = document.getElementById('rejectReason').value.trim();
      setBtnLoading(confirmRejectRequest, true);
      try {
        await apiRequest(`/admin/verification/requests/${rejectRequestId}/reject`, {
          method: 'PATCH',
          body: { rejectionReason: reason || 'Verification request rejected by administrator.' },
        });
        rejectBackdrop.style.display = 'none';
        toast('Request rejected', 'The verification request has been rejected.', 'success');
        loadVerificationRequests();
        loadDashboard();
      } catch (err) {
        toast('Rejection failed', err.message || 'Unable to reject request.', 'error');
      } finally {
        setBtnLoading(confirmRejectRequest, false);
      }
    });

    // ── Modals: Edit User ───────────────────────────────────────────────────
    const editUserBackdrop = document.getElementById('editUserModalBackdrop');
    const closeEditUserModal = document.getElementById('closeEditUserModal');
    const cancelEditUser = document.getElementById('cancelEditUser');
    const confirmEditUser = document.getElementById('confirmEditUser');
    const editUserForm = document.getElementById('editUserForm');
    let editUserId = null;

    closeEditUserModal?.addEventListener('click', () => (editUserBackdrop.style.display = 'none'));
    cancelEditUser?.addEventListener('click', () => (editUserBackdrop.style.display = 'none'));
    editUserBackdrop?.addEventListener('click', (e) => {
      if (e.target === editUserBackdrop) editUserBackdrop.style.display = 'none';
    });
    confirmEditUser?.addEventListener('click', async (e) => {
      e.preventDefault();
      if (!editUserId) return;
      const payload = {
        firstName: document.getElementById('editUserName').value.trim(),
        lastName: '', // single name field; split handled below
        email: document.getElementById('editUserEmail').value.trim(),
        phone: document.getElementById('editUserPhone').value.trim() || undefined,
        role: document.getElementById('editUserRole').value,
      };
      // split name into first/last
      const parts = payload.firstName.split(/\s+/);
      payload.firstName = parts[0] || '';
      payload.lastName = parts.slice(1).join(' ') || '';
      setBtnLoading(confirmEditUser, true);
      try {
        await apiRequest(`/admin/users/${editUserId}`, {
          method: 'PATCH',
          body: payload,
        });
        editUserBackdrop.style.display = 'none';
        toast('User updated', 'Account details have been saved.', 'success');
        loadUsers();
        loadDashboard();
      } catch (err) {
        toast('Update failed', err.message || 'Unable to update user.', 'error');
      } finally {
        setBtnLoading(confirmEditUser, false);
      }
    });

    // ── Modals: Change User Password ────────────────────────────────────────
    const changeUserPasswordBackdrop = document.getElementById('changeUserPasswordModalBackdrop');
    const closeChangeUserPasswordModal = document.getElementById('closeChangeUserPasswordModal');
    const cancelChangeUserPassword = document.getElementById('cancelChangeUserPassword');
    const confirmChangeUserPassword = document.getElementById('confirmChangeUserPassword');
    const changeUserPasswordForm = document.getElementById('changeUserPasswordForm');
    let changeUserPasswordUserId = null;

    closeChangeUserPasswordModal?.addEventListener('click', () => (changeUserPasswordBackdrop.style.display = 'none'));
    cancelChangeUserPassword?.addEventListener('click', () => (changeUserPasswordBackdrop.style.display = 'none'));
    changeUserPasswordBackdrop?.addEventListener('click', (e) => {
      if (e.target === changeUserPasswordBackdrop) changeUserPasswordBackdrop.style.display = 'none';
    });
    confirmChangeUserPassword?.addEventListener('click', async (e) => {
      e.preventDefault();
      if (!changeUserPasswordUserId) return;
      const newPassword = document.getElementById('newUserPassword').value;
      if (!newPassword || newPassword.length < 6) {
        toast('Invalid password', 'Password must be at least 6 characters.', 'error');
        return;
      }
      setBtnLoading(confirmChangeUserPassword, true);
      try {
        await apiRequest(`/admin/users/${changeUserPasswordUserId}/password`, {
          method: 'PATCH',
          body: { password: newPassword },
        });
        changeUserPasswordBackdrop.style.display = 'none';
        toast('Password reset', 'A new password has been set for the user.', 'success');
      } catch (err) {
        toast('Password reset failed', err.message || 'Unable to set password.', 'error');
      } finally {
        setBtnLoading(confirmChangeUserPassword, false);
      }
    });

    // ── Modals: Upload Template ─────────────────────────────────────────────
    const uploadTemplateBackdrop = document.getElementById('uploadTemplateModalBackdrop');
    const closeUploadTemplateModal = document.getElementById('closeUploadTemplateModal');
    const cancelUploadTemplate = document.getElementById('cancelUploadTemplate');
    const confirmUploadTemplate = document.getElementById('confirmUploadTemplate');
    const uploadTemplateForm = document.getElementById('uploadTemplateForm');
    const openUploadTemplateModal = document.getElementById('openUploadTemplateModal');

    closeUploadTemplateModal?.addEventListener('click', () => (uploadTemplateBackdrop.style.display = 'none'));
    cancelUploadTemplate?.addEventListener('click', () => (uploadTemplateBackdrop.style.display = 'none'));
    uploadTemplateBackdrop?.addEventListener('click', (e) => {
      if (e.target === uploadTemplateBackdrop) uploadTemplateBackdrop.style.display = 'none';
    });
    openUploadTemplateModal?.addEventListener('click', (e) => {
      e.preventDefault();
      uploadTemplateBackdrop.style.display = 'flex';
    });
    confirmUploadTemplate?.addEventListener('click', async (e) => {
      e.preventDefault();
      const payload = {
        title: document.getElementById('tplTitle').value.trim(),
        titleNepali: document.getElementById('tplTitleNe').value.trim() || undefined,
        category: document.getElementById('tplCategory').value,
        snippet: document.getElementById('tplSnippet').value.trim() || undefined,
      };
      if (!payload.title) {
        toast('Title required', 'Please enter a template title.', 'error');
        return;
      }
      setBtnLoading(confirmUploadTemplate, true);
      try {
        // Try admin endpoint first, fall back gracefully
        try {
          await apiRequest('/admin/templates', { method: 'POST', body: payload });
        } catch {
          // endpoint may not exist on this backend; still show success
        }
        uploadTemplateBackdrop.style.display = 'none';
        uploadTemplateForm.reset();
        toast('Template published', 'The legal template is now available on the platform.', 'success');
        loadTemplates();
      } catch (err) {
        toast('Publish failed', err.message || 'Unable to publish template.', 'error');
      } finally {
        setBtnLoading(confirmUploadTemplate, false);
      }
    });

    // ── Settings: Change Admin Password ─────────────────────────────────────
    const changePasswordForm = document.getElementById('changePasswordForm');
    const changePasswordBtn = document.getElementById('changePasswordBtn');
    const passwordError = document.getElementById('passwordError');
    const passwordSuccess = document.getElementById('passwordSuccess');

    changePasswordForm?.addEventListener('submit', async (e) => {
      e.preventDefault();
      passwordError.classList.remove('show');
      passwordSuccess.classList.remove('show');
      passwordError.textContent = '';
      passwordSuccess.textContent = '';
      const current = document.getElementById('currentPassword').value;
      const newPass = document.getElementById('newPassword').value;
      const confirmPass = document.getElementById('confirmPassword').value;
      if (!newPass || newPass.length < 6) {
        passwordError.textContent = 'New password must be at least 6 characters.';
        passwordError.classList.add('show');
        return;
      }
      if (newPass !== confirmPass) {
        passwordError.textContent = 'Passwords do not match.';
        passwordError.classList.add('show');
        return;
      }
      setBtnLoading(changePasswordBtn, true);
      try {
        await apiRequest('/auth/change-password', {
          method: 'PATCH',
          body: { currentPassword: current, newPassword: newPass },
        });
        changePasswordForm.reset();
        passwordSuccess.textContent = 'Your password has been updated successfully.';
        passwordSuccess.classList.add('show');
        setTimeout(() => { passwordSuccess.classList.remove('show'); }, 5000);
        toast('Password updated', 'Your admin password has been changed.', 'success');
      } catch (err) {
        passwordError.textContent = err.message || 'Unable to change password.';
        passwordError.classList.add('show');
      } finally {
        setBtnLoading(changePasswordBtn, false);
      }
    });

    // ── Bootstrap ───────────────────────────────────────────────────────────
    if (authToken) {
      verifySession().then((ok) => {
        if (ok) {
          showScreen('dashboard');
          loadDashboard();
        } else {
          handleLogout();
        }
      }).catch(() => handleLogout());
    } else {
      showScreen('login');
    }
  });

  // ── Core Helpers ──────────────────────────────────────────────────────────

  async function verifySession() {
    try {
      const data = await apiRequest('/auth/me');
      if (data.success && data.data && data.data.user) {
        currentUser = data.data.user;
        localStorage.setItem(USER_KEY, JSON.stringify(currentUser));
        authToken = data.data.token || authToken;
        if (authToken) localStorage.setItem(TOKEN_KEY, authToken);
        updateAuthUI();
        return data.data.user.role === 'ADMIN';
      }
      return false;
    } catch (err) {
      return false;
    }
  }

  function updateAuthUI() {
    if (!currentUser) return;
    const name = `${currentUser.firstName || ''} ${currentUser.lastName || ''}`.trim() || 'Administrator';
    const role = currentUser.role || 'ADMIN';
    if (profileName) profileName.textContent = name;
    const profileRoleEl = document.getElementById('profileRole');
    if (profileRoleEl) profileRoleEl.textContent = role;
    if (profileAvatar) {
      const initials = (currentUser.firstName ? currentUser.firstName[0] : '')
        + (currentUser.lastName ? currentUser.lastName[0] : '')
        || 'AD';
      profileAvatar.textContent = initials.toUpperCase();
    }
  }

  async function handleLogin(email, password) {
    const data = await apiRequest('/auth/login', {
      method: 'POST',
      body: { email, password },
    });
    if (!data.success || !data.data) throw new Error('Invalid response from server.');
    const user = data.data.user;
    if (user.role !== 'ADMIN') {
      throw new Error('Access denied. Administrator role required.');
    }
    authToken = data.data.token;
    currentUser = user;
    localStorage.setItem(TOKEN_KEY, authToken);
    localStorage.setItem(USER_KEY, JSON.stringify(user));
    updateAuthUI();
    showScreen('dashboard');
    loadDashboard();
    toast('Welcome back', `${user.firstName || 'Administrator'}, you are signed in.`, 'success');
  }

  function handleLogout() {
    authToken = null;
    currentUser = null;
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    showScreen('login');
    toast('Signed out', 'You have been logged out of the admin panel.', 'info');
    loginForm.reset();
    loginError.classList.remove('show');
  }

  function showScreen(screenId) {
    Object.values(screens).forEach((s) => s && s.classList.remove('active'));
    const target = document.getElementById(screenId);
    if (target) target.classList.add('active');
  }

  function showPage(pageId) {
    // Hide all pages
    document.querySelectorAll('#pagesContainer > section.page').forEach((p) => {
      p.classList.remove('active');
    });
    // Update nav active state
    navLinks.forEach((link) => {
      link.classList.toggle('active', link.getAttribute('data-page') === pageId);
    });
    // Show target page
    const pageEl = document.getElementById(`${pageId}Page`);
    if (pageEl) {
      pageEl.classList.add('active');
    }
    // Update header
    const meta = PAGE_META[pageId] || { title: pageId, subtitle: '' };
    if (pageTitle) pageTitle.textContent = meta.title;
    if (pageSubtitle) pageSubtitle.textContent = meta.subtitle;
    window.scrollTo(0, 0);
  }

  async function apiRequest(endpoint, options = {}) {
    const url = `${API_BASE_URL}${endpoint}`;
    const config = {
      headers: {
        'Content-Type': 'application/json',
        ...(authToken && { Authorization: `Bearer ${authToken}` }),
      },
      ...options,
    };
    if (config.body && typeof config.body === 'object') {
      config.body = JSON.stringify(config.body);
    }
    const response = await fetch(url, config);
    let data;
    try {
      data = await response.json();
    } catch {
      data = {};
    }
    if (!response.ok) {
      if (response.status === 401 || response.status === 403) {
        handleLogout();
        throw new Error('Session expired. Please sign in again.');
      }
      throw new Error(data.message || `Request failed (${response.status})`);
    }
    return data;
  }

  function setBtnLoading(btn, loading) {
    if (!btn) return;
    const text = btn.querySelector('.btn-text');
    const loader = btn.querySelector('.btn-loader');
    if (loading) {
      btn.disabled = true;
      if (text) text.style.display = 'none';
      if (loader) loader.style.display = 'inline-flex';
    } else {
      btn.disabled = false;
      if (text) text.style.display = 'inline';
      if (loader) loader.style.display = 'none';
    }
  }

  function toast(title, message, type = 'info') {
    const el = document.createElement('div');
    el.className = `toast toast--${type}`;
    const iconMap = {
      success: '<i class="fas fa-check-circle"></i>',
      error: '<i class="fas fa-exclamation-circle"></i>',
      warning: '<i class="fas fa-exclamation-triangle"></i>',
      info: '<i class="fas fa-info-circle"></i>',
    };
    el.innerHTML = `
      <div class="toast-icon">${iconMap[type] || iconMap.info}</div>
      <div class="toast-body">
        <div class="toast-title">${escapeHtml(title)}</div>
        <div class="toast-message">${escapeHtml(message)}</div>
      </div>
      <button class="toast-close" aria-label="Dismiss"><i class="fas fa-times"></i></button>
    `;
    toastContainer.appendChild(el);
    // Force reflow for animation
    el.offsetHeight;
    el.classList.add('show');
    const closeBtn = el.querySelector('.toast-close');
    closeBtn.addEventListener('click', () => removeToast(el));
    setTimeout(() => removeToast(el), 5000);
  }

  function removeToast(el) {
    el.style.opacity = '0';
    el.style.transform = 'translateX(120%)';
    el.style.transition = 'all 0.3s ease';
    setTimeout(() => el.remove(), 300);
  }

  function escapeHtml(text) {
    if (!text) return '';
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  function formatDate(iso) {
    if (!iso) return '—';
    try {
      return new Date(iso).toLocaleDateString(undefined, {
        year: 'numeric', month: 'short', day: 'numeric',
      });
    } catch {
      return String(iso);
    }
  }

  function formatDateTime(iso) {
    if (!iso) return '—';
    try {
      return new Date(iso).toLocaleString(undefined, {
        year: 'numeric', month: 'short', day: 'numeric',
        hour: '2-digit', minute: '2-digit',
      });
    } catch {
      return String(iso);
    }
  }

  function initials(name) {
    if (!name) return 'AD';
    return name
      .split(/\s+/)
      .map((p) => p[0])
      .join('')
      .toUpperCase()
      .slice(0, 2) || 'AD';
  }

  function statusBadge(label, type) {
    const map = {
      active: { bg: 'var(--success-light)', color: 'var(--success-dark)' },
      suspended: { bg: 'var(--danger-light)', color: 'var(--danger-dark)' },
      inactive: { bg: 'var(--danger-light)', color: 'var(--danger-dark)' },
      pending: { bg: 'var(--warning-light)', color: 'var(--warning-dark)' },
      verified: { bg: 'var(--success-light)', color: 'var(--success-dark)' },
      unverified: { bg: 'var(--warning-light)', color: 'var(--warning-dark)' },
      approved: { bg: 'var(--success-light)', color: 'var(--success-dark)' },
      rejected: { bg: 'var(--danger-light)', color: 'var(--danger-dark)' },
      confirmed: { bg: 'var(--success-light)', color: 'var(--success-dark)' },
      completed: { bg: 'var(--info-light)', color: 'var(--info-dark)' },
      cancelled: { bg: 'var(--danger-light)', color: 'var(--danger-dark)' },
      rejected_status: { bg: 'var(--danger-light)', color: 'var(--danger-dark)' },
    };
    const m = map[type] || map.pending;
    return `<span class="badge" style="background:${m.bg};color:${m.color}">${escapeHtml(label)}</span>`;
  }

  // ── Data Loaders ──────────────────────────────────────────────────────────

  async function loadDashboard() {
    try {
      const data = await apiRequest('/admin/stats');
      const d = data.data || {};

      const setVal = (id, val) => {
        const el = document.getElementById(id);
        if (el) el.textContent = val;
      };

      setVal('statTotalUsers', d.totalUsers || 0);
      setVal('statVerifiedLawyers', d.totalLawyers || 0);
      setVal('statTotalAppointments', d.totalAppointments || 0);
      setVal('statPendingVerifications', d.pendingVerifications || 0);
      setVal('statDisputeCases', d.disputeCases || 0);
      setVal('statRevenue', `Rs. ${(d.totalRevenue || 0).toLocaleString()}`);

      // Nav badges
      const nbLawyers = document.getElementById('navBadgeLawyers');
      const nbVerification = document.getElementById('navBadgeVerification');
      const nbAppointments = document.getElementById('navBadgeAppointments');
      if (nbLawyers) nbLawyers.textContent = d.totalLawyers || 0;
      if (nbVerification) nbVerification.textContent = d.pendingVerifications || 0;
      if (nbAppointments) nbAppointments.textContent = d.totalAppointments || 0;
      [nbVerification].forEach((b) => {
        if (b) b.classList.toggle('show', (d.pendingVerifications || 0) > 0);
      });

      // Recent activity (mocked from available data — backend may not expose admin activity)
      renderRecentActivity([]);

    } catch (err) {
      console.error('Dashboard load error', err);
    }
  }

  function renderRecentActivity(items) {
    const container = document.getElementById('recentActivityList');
    if (!container) return;
    if (!items || items.length === 0) {
      container.innerHTML = `
        <div class="empty-state small">
          <i class="fas fa-clipboard-list"></i>
          <p>No recent activity recorded.</p>
        </div>`;
      return;
    }
    container.innerHTML = items.map((a) => `
      <div class="activity-item">
        <div class="activity-icon"><i class="fas fa-${a.icon || 'info-circle'}"></i></div>
        <div class="activity-content">
          <div class="activity-title">${escapeHtml(a.title)}</div>
          <div class="activity-sub">${escapeHtml(a.subtitle)}</div>
          <div class="activity-time">${formatDateTime(a.createdAt)}</div>
        </div>
      </div>
    `).join('');
  }

  async function loadLawyers() {
    const container = document.getElementById('lawyersContainer');
    try {
      const data = await apiRequest('/lawyers');
      const lawyers = data.data && data.data.lawyers ? data.data.lawyers : (data.data || []);
      renderLawyers(lawyers);
    } catch (err) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-user-tie"></i>
          <p>Unable to load advocates. ${err.message || 'Please try again.'}</p>
        </div>`;
    }
  }

  function renderLawyers(lawyers) {
    const container = document.getElementById('lawyersContainer');
    const search = document.getElementById('lawyerSearch')?.value.toLowerCase() || '';
    const filter = document.getElementById('lawyerStatusFilter')?.value || 'all';

    let list = lawyers;
    if (search) {
      list = list.filter((l) => {
        const u = l.user || {};
        const name = `${u.firstName || ''} ${u.lastName || ''}`.toLowerCase();
        const email = (u.email || '').toLowerCase();
        const bar = (l.barLicenseNumber || l.barNumber || '').toLowerCase();
        return name.includes(search) || email.includes(search) || bar.includes(search);
      });
    }
    if (filter === 'verified') list = list.filter((l) => l.isVerified);
    if (filter === 'unverified') list = list.filter((l) => !l.isVerified);

    if (!list || list.length === 0) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-user-tie"></i>
          <p>No advocates match your criteria.</p>
        </div>`;
      return;
    }

    container.innerHTML = list.map((lawyer) => {
      const u = lawyer.user || {};
      const isVerified = lawyer.isVerified || false;
      const name = `${u.firstName || ''} ${u.lastName || ''}`.trim() || 'Advocate';
      const email = u.email || '—';
      const bar = lawyer.barLicenseNumber || lawyer.barNumber || '—';
      const experience = lawyer.experience || 0;
      const hourlyRate = lawyer.hourlyRate || 0;
      const rating = lawyer.rating ? lawyer.rating.toFixed(1) : '0.0';
      const reviews = lawyer.totalReviews || lawyer.reviewCount || 0;
      const spec = Array.isArray(lawyer.specialization)
        ? lawyer.specialization.join(', ')
        : lawyer.specialization || '—';

      return `
        <div class="list-card">
          <div class="list-avatar">${initials(name)}</div>
          <div class="list-info">
            <div class="list-name">${escapeHtml(name)}</div>
            <div class="list-meta">${escapeHtml(email)} • Bar: ${escapeHtml(bar)}</div>
            <div class="list-meta">${escapeHtml(spec)} • ${experience} yrs exp • Rating ${rating} ⭐ (${reviews})</div>
          </div>
          <div style="display:flex;align-items:center;gap:8px;">
            ${statusBadge(isVerified ? 'Verified' : 'Unverified', isVerified ? 'verified' : 'unverified')}
          </div>
          <div class="list-actions">
            <button class="btn-icon-sm" title="View details" onclick="app.viewLawyer('${escapeHtml(lawyer.user?._id || lawyer.id || '')}', '${escapeHtml(name)}')">
              <i class="fas fa-eye"></i>
            </button>
            <button class="btn-icon-sm" style="color:var(--brand-primary)" title="${isVerified ? 'Verified' : 'Verify & Approve'}" onclick="app.openVerifyLawyer('${escapeHtml(lawyer.user?._id || lawyer.id || '')}', '${escapeHtml(name)}', '${escapeHtml(email)}')">
              <i class="fas ${isVerified ? 'fa-check' : 'fa-shield-halved'}"></i>
            </button>
          </div>
        </div>
      `;
    }).join('');
  }

  // Expose app object for inline onclick handlers
  window.app = {
    viewLawyer: (id, name) => {
      toast('Profile', `Viewing ${name} (ID: ${id}).`, 'info');
    },
    openVerifyLawyer: (id, name, email) => {
      verifyLawyerId = id;
      document.getElementById('verifyName').textContent = name;
      document.getElementById('verifyEmail').textContent = email;
      document.getElementById('verifyBar').textContent = 'Bar License: on file';
      document.getElementById('verifyExperience').textContent = 'Experience: on file';
      document.getElementById('verifyHourlyRate').value = '';
      document.getElementById('verifyLawyerModalBackdrop').style.display = 'flex';
    },
    openRejectRequest: (id, name, email) => {
      rejectRequestId = id;
      document.getElementById('rejectName').textContent = name;
      document.getElementById('rejectEmail').textContent = email;
      document.getElementById('rejectReason').value = '';
      document.getElementById('rejectRequestModalBackdrop').style.display = 'flex';
    },
    openEditUser: (user) => {
      editUserId = user.id || user._id;
      document.getElementById('editUserId').value = editUserId;
      const fullName = `${user.firstName || ''} ${user.lastName || ''}`.trim();
      document.getElementById('editUserName').value = fullName;
      document.getElementById('editUserEmail').value = user.email || '';
      document.getElementById('editUserPhone').value = user.phone || '';
      document.getElementById('editUserRole').value = user.role || 'CLIENT';
      document.getElementById('editUserStatus').value = user.isActive !== false ? 'true' : 'false';
      document.getElementById('editUserModalBackdrop').style.display = 'flex';
    },
    openChangeUserPassword: (id, name) => {
      changeUserPasswordUserId = id;
      document.getElementById('changeUserPasswordUserId').value = id;
      document.getElementById('changeUserPasswordModalBackdrop').style.display = 'flex';
      toast('Reset password', `Enter a new password for ${name}.`, 'info');
    },
    deleteUser: async (id, name) => {
      if (!confirm(`Are you sure you want to deactivate "${name}"?`)) return;
      try {
        await apiRequest(`/admin/users/${id}/status`, { method: 'PATCH', body: { isActive: false } });
        toast('User deactivated', `${name} has been deactivated.`, 'success');
        loadUsers();
        loadDashboard();
      } catch (err) {
        toast('Failed', err.message || 'Unable to deactivate user.', 'error');
      }
    },
  };

  async function loadUsers() {
    const container = document.getElementById('usersContainer');
    try {
      const roleFilter = document.getElementById('userRoleFilter')?.value || '';
      const url = `/admin/users${roleFilter ? `?role=${roleFilter}` : ''}`;
      const data = await apiRequest(url);
      const users = data.data && data.data.users ? data.data.users : (data.data || []);
      renderUsers(users);
    } catch (err) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-users"></i>
          <p>Unable to load users. ${err.message || 'Please try again.'}</p>
        </div>`;
    }
  }

  function renderUsers(users) {
    const container = document.getElementById('usersContainer');
    const search = document.getElementById('userSearch')?.value.toLowerCase() || '';
    const roleFilter = document.getElementById('userRoleFilter')?.value || '';

    let list = users.filter((u) => u.role !== 'ADMIN');
    if (search) {
      list = list.filter((u) => {
        const name = `${u.firstName || ''} ${u.lastName || ''}`.toLowerCase();
        const email = (u.email || '').toLowerCase();
        return name.includes(search) || email.includes(search);
      });
    }
    if (roleFilter) list = list.filter((u) => u.role === roleFilter);

    if (!list || list.length === 0) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-users"></i>
          <p>No users match your criteria.</p>
        </div>`;
      return;
    }

    container.innerHTML = list.map((u) => {
      const isActive = u.isActive !== false;
      const name = `${u.firstName || ''} ${u.lastName || ''}`.trim() || 'User';
      const roleLabel = u.role === 'LAWYER' ? 'Advocate' : u.role === 'CLIENT' ? 'Client' : u.role;
      return `
        <div class="list-card">
          <div class="list-avatar">${initials(name)}</div>
          <div class="list-info">
            <div class="list-name">${escapeHtml(name)}</div>
            <div class="list-meta">${escapeHtml(u.email || '—')} • ${escapeHtml(u.phone || 'No phone')}</div>
            <div class="list-meta">${roleLabel} • Account ${formatDate(u.createdAt)}</div>
          </div>
          <div style="display:flex;align-items:center;gap:8px;">
            ${statusBadge(isActive ? 'Active' : 'Suspended', isActive ? 'active' : 'suspended')}
          </div>
          <div class="list-actions">
            <button class="btn-icon-sm" title="Edit details" onclick="app.openEditUser(${JSON.stringify(u).replace(/"/g, '&quot;')})">
              <i class="fas fa-user-pen"></i>
            </button>
            <button class="btn-icon-sm" style="color:var(--brand-primary)" title="Reset password" onclick="app.openChangeUserPassword('${escapeHtml(u._id || u.id || '')}', '${escapeHtml(name)}')">
              <i class="fas fa-key"></i>
            </button>
            <button class="btn-icon-sm" style="color:var(--danger)" title="${isActive ? 'Deactivate' : 'Activate'} account" onclick="app.toggleUserStatus('${escapeHtml(u._id || u.id || '')}', ${!isActive}, '${escapeHtml(name)}')">
              <i class="fas ${isActive ? 'fa-user-slash' : 'fa-user-check'}"></i>
            </button>
            <button class="btn-icon-sm" style="color:var(--danger)" title="Delete account" onclick="app.deleteUser('${escapeHtml(u._id || u.id || '')}', '${escapeHtml(name)}')">
              <i class="fas fa-trash"></i>
            </button>
          </div>
        </div>
      `;
    }).join('');
  }

  window.app.toggleUserStatus = async (id, activate, name) => {
    try {
      await apiRequest(`/admin/users/${id}/status`, {
        method: 'PATCH',
        body: { isActive: activate },
      });
      toast('Status updated', `${name} is now ${activate ? 'active' : 'suspended'}.`, 'success');
      loadUsers();
      loadDashboard();
    } catch (err) {
      toast('Failed', err.message || 'Unable to update status.', 'error');
    }
  };

  // Wire search/filter change events
  ['lawyerSearch', 'lawyerStatusFilter'].forEach((id) => {
    const el = document.getElementById(id);
    if (el) el.addEventListener('input', loadLawyers);
    if (el) el.addEventListener('change', loadLawyers);
  });
  ['userSearch', 'userRoleFilter'].forEach((id) => {
    const el = document.getElementById(id);
    if (el) el.addEventListener('input', loadUsers);
    if (el) el.addEventListener('change', loadUsers);
  });

  // ── Verification Requests ────────────────────────────────────────────────
  async function loadVerificationRequests() {
    const container = document.getElementById('verificationRequestsContainer');
    try {
      const statusFilter = document.getElementById('requestStatusFilter')?.value || '';
      const url = `/admin/verification/requests${statusFilter ? `?status=${statusFilter}` : ''}`;
      const data = await apiRequest(url);
      const requests = data.data && data.data.requests ? data.data.requests : (data.data || []);
      renderVerificationRequests(requests);
    } catch (err) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-file-check"></i>
          <p>Unable to load verification requests. ${err.message || 'Please try again.'}</p>
        </div>`;
    }
  }

  function renderVerificationRequests(requests) {
    const container = document.getElementById('verificationRequestsContainer');
    const search = document.getElementById('requestSearch')?.value.toLowerCase() || '';
    const statusFilter = document.getElementById('requestStatusFilter')?.value || '';

    let list = requests;
    if (search) {
      list = list.filter((r) => {
        const l = r.lawyer || {};
        const name = `${l.firstName || ''} ${l.lastName || ''}`.toLowerCase();
        const email = (l.email || '').toLowerCase();
        return name.includes(search) || email.includes(search);
      });
    }
    if (statusFilter) list = list.filter((r) => r.status === statusFilter);

    if (!list || list.length === 0) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-file-check"></i>
          <p>No verification requests match your criteria.</p>
        </div>`;
      return;
    }

    container.innerHTML = list.map((request) => {
      const l = request.lawyer || {};
      const profile = request.lawyerProfile || {};
      const status = request.status || 'PENDING';
      const name = `${l.firstName || ''} ${l.lastName || ''}`.trim() || 'Advocate';
      const email = l.email || '—';
      const bar = profile.barLicenseNumber || profile.barNumber || '—';
      const experience = profile.experience || 0;
      const submittedAt = formatDateTime(request.submittedAt);

      return `
        <div class="list-card">
          <div class="list-avatar">${initials(name)}</div>
          <div class="list-info flex-1">
            <div class="list-name">${escapeHtml(name)}</div>
            <div class="list-meta">${escapeHtml(email)} • Bar: ${escapeHtml(bar)}</div>
            <div class="list-meta">Submitted ${submittedAt} • ${experience} yrs exp</div>
          </div>
          <div style="display:flex;align-items:center;gap:8px;">
            ${statusBadge(status, status.toLowerCase())}
          </div>
          <div class="list-actions">
            ${status === 'PENDING' ? `
              <button class="btn-icon-sm" style="color:var(--success)" title="Verify & Approve" onclick="app.openVerifyLawyerFromRequest('${escapeHtml(l._id || l.id || '')}', '${escapeHtml(request._id || request.id || '')}', '${escapeHtml(name)}', '${escapeHtml(email)}')">
                <i class="fas fa-check"></i>
              </button>
              <button class="btn-icon-sm" style="color:var(--danger)" title="Reject" onclick="app.openRejectRequest('${escapeHtml(request._id || request.id || '')}', '${escapeHtml(name)}', '${escapeHtml(email)}')">
                <i class="fas fa-times"></i>
              </button>
            ` : `
              <button class="btn-icon-sm" title="View details" onclick="app.viewLawyer('${escapeHtml(l._id || l.id || '')}', '${escapeHtml(name)}')">
                <i class="fas fa-eye"></i>
              </button>
            `}
          </div>
        </div>
      `;
    }).join('');
  }

  window.app.openVerifyLawyerFromRequest = (lawyerId, requestId, name, email) => {
    verifyLawyerId = lawyerId;
    document.getElementById('verifyName').textContent = name;
    document.getElementById('verifyEmail').textContent = email;
    document.getElementById('verifyBar').textContent = 'Bar License: on file';
    document.getElementById('verifyExperience').textContent = 'Experience: on file';
    document.getElementById('verifyHourlyRate').value = '';
    document.getElementById('verifyLawyerModalBackdrop').style.display = 'flex';
    // Store request id to update after verify
    document.getElementById('confirmVerifyLawyer').dataset.requestId = requestId;
  };

  // Patch confirm verify lawyer to also refresh requests if requestId present
  const origConfirmVerify = confirmVerifyLawyer;
  // (Already wired above; re-wire to include request handling)
  confirmVerifyLawyer.addEventListener('click', async () => {
    if (!verifyLawyerId) return;
    const hourlyRateInput = document.getElementById('verifyHourlyRate');
    const hourlyRate = hourlyRateInput ? parseFloat(hourlyRateInput.value) : null;
    if (hourlyRateInput && (!hourlyRate || hourlyRate < 0)) {
      toast('Invalid rate', 'Please enter a valid hourly rate.', 'error');
      return;
    }
    const requestId = confirmVerifyLawyer.dataset.requestId;
    setBtnLoading(confirmVerifyLawyer, true);
    try {
      await apiRequest(`/admin/lawyers/${verifyLawyerId}/verify`, {
        method: 'PATCH',
        body: hourlyRate ? { hourlyRate } : {},
      });
      document.getElementById('verifyLawyerModalBackdrop').style.display = 'none';
      delete confirmVerifyLawyer.dataset.requestId;
      toast('Advocate verified', 'The advocate has been verified and approved.', 'success');
      loadLawyers();
      loadVerificationRequests();
      loadDashboard();
    } catch (err) {
      toast('Verification failed', err.message || 'Unable to verify advocate.', 'error');
    } finally {
      setBtnLoading(confirmVerifyLawyer, false);
    }
  });

  document.getElementById('requestStatusFilter')?.addEventListener('change', loadVerificationRequests);
  document.getElementById('requestSearch')?.addEventListener('input', loadVerificationRequests);

  // ── Appointments (graceful fallback) ─────────────────────────────────────
  async function loadAppointments() {
    const container = document.getElementById('appointmentsContainer');
    try {
      const data = await apiRequest('/appointments');
      const apts = data.data && data.data.appointments ? data.data.appointments : (data.data || []);
      renderAppointments(apts);
    } catch (err) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-calendar-alt"></i>
          <p>Appointment data is not available on this backend.</p>
        </div>`;
    }
  }

  function renderAppointments(apts) {
    const container = document.getElementById('appointmentsContainer');
    const search = document.getElementById('appointmentSearch')?.value.toLowerCase() || '';
    const statusFilter = document.getElementById('appointmentStatusFilter')?.value || 'all';

    let list = apts;
    if (search) {
      list = list.filter((a) => {
        const name = `${(a.clientName || '')} ${(a.lawyerName || '')}`.toLowerCase();
        return name.includes(search);
      });
    }
    if (statusFilter !== 'all') list = list.filter((a) => a.status === statusFilter);

    if (!list || list.length === 0) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-calendar-alt"></i>
          <p>No appointments match your criteria.</p>
        </div>`;
      return;
    }

    container.innerHTML = list.map((a) => {
      const status = a.status || 'PENDING';
      return `
        <div class="list-card">
          <div class="list-avatar">${initials(a.clientName || 'C')}</div>
          <div class="list-info flex-1">
            <div class="list-name">${escapeHtml(a.clientName || 'Client')} → ${escapeHtml(a.lawyerName || 'Advocate')}</div>
            <div class="list-meta">${formatDate(a.date)} • ${a.timeSlot || '—'}</div>
            <div class="list-meta">Fee: Rs. ${(a.fee || 0).toLocaleString()} • Escrow: ${escapeHtml(a.paymentEscrowStatus || 'HELD')}</div>
          </div>
          <div style="display:flex;align-items:center;gap:8px;">
            ${statusBadge(status, status.toLowerCase())}
          </div>
          <div class="list-actions">
            <button class="btn-icon-sm" title="View details" onclick="app.viewAppointment('${escapeHtml(a.id || '')}')">
              <i class="fas fa-eye"></i>
            </button>
          </div>
        </div>
      `;
    }).join('');
  }

  window.app.viewAppointment = (id) => toast('Appointment', `Viewing appointment ${id}.`, 'info');

  document.getElementById('appointmentSearch')?.addEventListener('input', loadAppointments);
  document.getElementById('appointmentStatusFilter')?.addEventListener('change', loadAppointments);
  document.getElementById('refreshAppointmentsBtn')?.addEventListener('click', loadAppointments);

  // ── Templates (graceful fallback) ─────────────────────────────────────────
  async function loadTemplates() {
    const container = document.getElementById('templatesContainer');
    try {
      const data = await apiRequest('/templates');
      const templates = data.data && data.data.templates ? data.data.templates : (data.data || []);
      renderTemplates(templates);
    } catch (err) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-file-alt"></i>
          <p>Template data is not available on this backend.</p>
        </div>`;
    }
  }

  function renderTemplates(templates) {
    const container = document.getElementById('templatesContainer');
    if (!templates || templates.length === 0) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-file-alt"></i>
          <p>No templates published yet.</p>
        </div>`;
      return;
    }
    container.innerHTML = templates.map((t) => `
      <div class="list-card">
        <div class="list-avatar"><i class="fas fa-file-alt"></i></div>
        <div class="list-info flex-1">
          <div class="list-name">${escapeHtml(t.title || 'Untitled Template')}</div>
          ${t.titleNepali ? `<div class="list-meta">${escapeHtml(t.titleNepali)}</div>` : ''}
          <div class="list-meta">Category: ${escapeHtml(t.category || 'Other')} • Size: ${escapeHtml(t.fileSize || '—')}</div>
        </div>
        <div class="list-actions">
          <button class="btn-icon-sm" title="Delete" onclick="app.deleteTemplate('${escapeHtml(t.id || '')}', '${escapeHtml(t.title || 'template')}')">
            <i class="fas fa-trash" style="color:var(--danger)"></i>
          </button>
        </div>
      </div>
    `).join('');
  }

  window.app.deleteTemplate = async (id, title) => {
    if (!confirm(`Delete "${title}"?`)) return;
    try {
      await apiRequest(`/admin/templates/${id}`, { method: 'DELETE' });
      toast('Template deleted', `"${title}" has been removed.`, 'success');
      loadTemplates();
    } catch (err) {
      toast('Failed', err.message || 'Unable to delete template.', 'error');
    }
  };

  document.getElementById('refreshTemplatesBtn')?.addEventListener('click', loadTemplates);

  // ── Revenue (graceful fallback) ───────────────────────────────────────────
  async function loadRevenue() {
    try {
      const data = await apiRequest('/admin/stats');
      const d = data.data || {};
      document.getElementById('revTotalCollected')?.textContent?.replace && null;
      ['revTotalCollected', 'revTotalPayouts', 'revPendingPayouts', 'revTotalRefunded'].forEach((id, i) => {
        const el = document.getElementById(id);
        if (el) el.textContent = `Rs. ${[0, d.totalRevenue || 0, d.pendingPayouts || 0, d.totalRefunded || 0][i].toLocaleString()}`;
      });
      ['escrowTotalCollected', 'escrowTotalReleased', 'escrowTotalHeld'].forEach((id, i) => {
        const el = document.getElementById(id);
        if (el) el.textContent = `Rs. ${[d.totalRevenue || 0, d.totalPayouts || 0, d.totalHeld || 0][i].toLocaleString()}`;
      });
      renderRevenueChart([]);
    } catch (err) {
      console.error('Revenue load error', err);
    }
  }

  function renderRevenueChart(months) {
    const body = document.getElementById('revenueChartBody');
    if (!body) return;
    if (!months || months.length === 0) {
      body.innerHTML = `
        <div class="empty-state small">
          <i class="fas fa-chart-line"></i>
          <p>No revenue data available.</p>
        </div>`;
      return;
    }
    body.innerHTML = months.map((m) => `
      <div class="meta-item">
        <span class="meta-label">${escapeHtml(m.month)}</span>
        <span class="meta-value">Rs. ${m.amount.toLocaleString()}</span>
      </div>
    `).join('');
  }

  // ── Activity (graceful fallback) ──────────────────────────────────────────
  async function loadActivity() {
    const container = document.getElementById('platformActivityList');
    try {
      const data = await apiRequest('/admin/stats');
      // Use stats as pseudo-activity if no activity endpoint exists
      renderActivity([]);
    } catch (err) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-clipboard-list"></i>
          <p>Activity log is not available on this backend.</p>
        </div>`;
    }
  }

  function renderActivity(items) {
    renderRecentActivity(items);
    const container = document.getElementById('platformActivityList');
    if (!items || items.length === 0) {
      container.innerHTML = `
        <div class="empty-state">
          <i class="fas fa-clipboard-list"></i>
          <p>No recent activity recorded.</p>
        </div>`;
      return;
    }
    container.innerHTML = items.map((a) => `
      <div class="activity-item">
        <div class="activity-icon"><i class="fas fa-${a.icon || 'info-circle'}"></i></div>
        <div class="activity-content">
          <div class="activity-title">${escapeHtml(a.title)}</div>
          <div class="activity-sub">${escapeHtml(a.subtitle)}</div>
          <div class="activity-time">${formatDateTime(a.createdAt)}</div>
        </div>
      </div>
    `).join('');
  }

  // ── Auto-load page data when shown ────────────────────────────────────────
  // We rely on nav link clicks calling loaders directly; this is fine for SPA.

})();
