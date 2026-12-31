import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import { ThemeProvider } from './context/ThemeContext';
import Layout from './components/Layout';
import Login from './pages/Login';
import Home from './pages/Home';
import Dashboard from './pages/Dashboard';
import Users from './pages/Users';
import UserProfile from './pages/UserProfile';
import NewRegistrations from './pages/NewRegistrations';
import VerifiedUsers from './pages/VerifiedUsers';
import SuspendedUsers from './pages/SuspendedUsers';
import Conversations from './pages/Conversations';
import Calls from './pages/Calls';
import Reports from './pages/Reports';
import Settings from './pages/Settings';
import NavbarManagement from './pages/NavbarManagement';
import FestivalSettings from './pages/FestivalSettings';
import ComingSoon from './pages/ComingSoon';
import DatabaseHealth from './pages/DatabaseHealth';

const ProtectedRoute = ({ children }) => {
  const { isAuthenticated, loading } = useAuth();

  if (loading) {
    return (
      <div className="min-h-screen bg-[var(--bg-main)] flex items-center justify-center text-[var(--text-secondary)]">
        <div className="flex items-center gap-3">
          <div className="h-6 w-6 border-2 border-[var(--brand-primary)] border-t-transparent rounded-full animate-spin" />
          <span>Verifying admin session...</span>
        </div>
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Home />;
  }

  return children;
};

export default function App() {
  return (
    <ThemeProvider>
      <AuthProvider>
        <BrowserRouter>
          <Routes>
            <Route path="/home" element={<Home />} />
            <Route path="/login" element={<Login />} />
            <Route
              path="/"
              element={
                <ProtectedRoute>
                  <Layout />
                </ProtectedRoute>
              }
            >
              <Route index element={<Dashboard />} />
              <Route path="users" element={<Users />} />
              <Route path="users/:id" element={<UserProfile />} />
              <Route path="calls" element={<Calls />} />
              <Route path="reports" element={<Reports />} />
              <Route path="settings" element={<Settings />} />
              <Route path="admin/navbar-settings" element={<NavbarManagement />} />
              <Route path="navbar-settings" element={<NavbarManagement />} />
              <Route path="admin/festival-settings" element={<FestivalSettings />} />
              <Route path="festival-settings" element={<FestivalSettings />} />
              <Route path="analytics" element={<ComingSoon group="Main Dashboard" title="Analytics & Insights" description="Deep-dive user growth, engagement cohorts, and messaging trends." />} />
              <Route path="live-activity" element={<ComingSoon group="Main Dashboard" title="Live Activity" description="Real-time stream of registrations, sessions, and system events." />} />
              <Route path="users/new" element={<NewRegistrations />} />
              <Route path="users/verified" element={<VerifiedUsers />} />
              <Route path="users/suspended" element={<SuspendedUsers />} />
              <Route path="conversations" element={<Conversations />} />
              <Route path="messages/analytics" element={<ComingSoon group="Communication" title="Message Analytics" description="Volume, delivery rates, and type distribution across all chats." />} />
              <Route path="calls/video" element={<Calls />} />
              <Route path="media/images" element={<ComingSoon group="Content & Media" title="Image Management" description="Uploaded image metadata and storage health diagnostics." />} />
              <Route path="media/files" element={<ComingSoon group="Content & Media" title="File Management" description="Document attachments, sizes, and retention policies." />} />
              <Route path="media/storage" element={<ComingSoon group="Content & Media" title="Storage Analytics" description="Platform storage consumption per user and file type." />} />
              <Route path="moderation" element={<Reports />} />
              <Route path="moderation/blocked" element={<ComingSoon group="Trust & Moderation" title="Blocked Accounts" description="Review blocked and restricted user accounts." />} />
              <Route path="notifications" element={<ComingSoon group="Notifications & Support" title="Notification Center" description="Manage system notifications and delivery status." />} />
              <Route path="announcements" element={<ComingSoon group="Notifications & Support" title="Announcements" description="Broadcast announcements to all or selected users." />} />
              <Route path="support" element={<ComingSoon group="Notifications & Support" title="Support Tickets" description="Track and resolve user support requests and feedback." />} />
              <Route path="administrators" element={<ComingSoon group="Administration" title="Admin Users" description="Manage administrator accounts and access." />} />
              <Route path="roles" element={<ComingSoon group="Administration" title="Roles & Permissions" description="Configure granular RBAC permissions for Super Admin, Admin, Moderator, and Support." />} />
              <Route path="audit-logs" element={<ComingSoon group="Administration" title="Audit Logs" description="Immutable history of all administrative actions." />} />
              <Route path="system/server" element={<ComingSoon group="System Management" title="Server Monitoring" description="Render backend uptime, response times, and health checks." />} />
              <Route path="system/database" element={<DatabaseHealth />} />
              <Route path="system/socket" element={<ComingSoon group="System Management" title="Socket.IO Monitor" description="Real-time WebSocket connection and event monitoring." />} />
              <Route path="system/errors" element={<ComingSoon group="System Management" title="Error Logs" description="Recent backend exceptions and failure diagnostics." />} />
              <Route path="settings/security" element={<Settings />} />
              <Route path="settings/about" element={<ComingSoon group="Configuration" title="Application Info" description="Chattrix Command Center 2.0 version and environment overview." />} />
            </Route>
            {/* Fallback */}
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </BrowserRouter>
      </AuthProvider>
    </ThemeProvider>
  );
}
