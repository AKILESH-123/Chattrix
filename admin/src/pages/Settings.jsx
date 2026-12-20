import React, { useState, useEffect } from 'react';
import { 
  Save, Shield, Sliders, Bell, PhoneCall, Key, 
  CheckCircle2, AlertCircle, Info, RefreshCw
} from 'lucide-react';
import api from '../services/api';
import { PageHeader } from '../components/PageHeader';
import StatusBadge from '../components/StatusBadge';
import { LoadingSkeleton, ErrorState } from '../components/StateFeedback';

export default function Settings() {
  const [settings, setSettings] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState(null);
  const [successMsg, setSuccessMsg] = useState('');
  const [activeTab, setActiveTab] = useState('general');

  // Load system settings
  const fetchSettings = async () => {
    try {
      setLoading(true);
      setError(null);
      const res = await api.get('/admin/settings');
      if (res.success) {
        setSettings(res.data.settings || []);
      }
    } catch (err) {
      console.error('Failed to fetch settings:', err);
      setError('Unable to retrieve platform configuration settings.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchSettings();
  }, []);

  const handleSettingChange = (key, value) => {
    setSettings((prev) =>
      prev.map((s) => (s.setting_key === key ? { ...s, setting_value: value } : s))
    );
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setSaving(true);
    setSuccessMsg('');
    try {
      const payload = settings.map((s) => ({
        key: s.setting_key,
        value: s.setting_value,
      }));
      await api.put('/admin/settings', { settings: payload });
      setSuccessMsg('System configuration settings persisted successfully.');
      setTimeout(() => setSuccessMsg(''), 4000);
    } catch (err) {
      console.error('Failed to save settings:', err);
      alert(err.message || 'Failed to save settings');
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <div className="space-y-6">
        <LoadingSkeleton rows={6} columns={2} />
      </div>
    );
  }

  if (error && settings.length === 0) {
    return <ErrorState message={error} onRetry={fetchSettings} />;
  }

  const settingMap = {};
  settings.forEach((s) => {
    settingMap[s.setting_key] = s.setting_value;
  });

  const tabs = [
    { id: 'general', label: 'General', icon: Sliders },
    { id: 'auth', label: 'Authentication', icon: Key },
    { id: 'calling', label: 'WebRTC Calling', icon: PhoneCall },
    { id: 'moderation', label: 'Moderation', icon: Shield },
    { id: 'notifications', label: 'Notifications & Alerts', icon: Bell },
  ];

  return (
    <div className="space-y-6 animate-fade-in max-w-5xl">
      <PageHeader
        title="Settings"
        subtitle="Configure real-time platform limits, signaling policies, authentication and security"
        actions={
          <button
            onClick={handleSave}
            disabled={saving}
            className="inline-flex items-center gap-2 px-5 py-2.5 bg-[var(--brand-primary)] hover:bg-[var(--brand-hover)] text-white text-xs font-semibold rounded-xl shadow-md shadow-purple-600/25 transition-all disabled:opacity-50 cursor-pointer"
          >
            <Save className="h-4 w-4" />
            <span>{saving ? 'Saving...' : 'Save Changes'}</span>
          </button>
        }
      />

      {successMsg && (
        <div className="p-4 rounded-xl bg-emerald-50 dark:bg-emerald-950/40 border border-emerald-200 dark:border-emerald-800/40 text-emerald-700 dark:text-emerald-400 text-xs font-medium flex items-center gap-2.5 animate-fade-in">
          <CheckCircle2 className="h-4 w-4 shrink-0" />
          <span>{successMsg}</span>
        </div>
      )}

      {/* Tabs navigation */}
      <div className="flex border-b border-[var(--border-main)] gap-2 overflow-x-auto">
        {tabs.map((tab) => {
          const Icon = tab.icon;
          return (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id)}
              className={`flex items-center gap-2 pb-3 px-3 text-xs font-semibold -mb-px transition-colors cursor-pointer shrink-0 ${
                activeTab === tab.id
                  ? 'border-b-2 border-[var(--brand-primary)] text-[var(--brand-primary)] font-bold'
                  : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
              }`}
            >
              <Icon className="h-4 w-4" />
              <span>{tab.label}</span>
            </button>
          );
        })}
      </div>

      <form onSubmit={handleSave} className="space-y-6">
        {/* Tab 1: GENERAL */}
        {activeTab === 'general' && (
          <div className="glass-card rounded-2xl p-6 space-y-6">
            <div>
              <h3 className="text-base font-semibold text-[var(--text-primary)]">Platform Identity</h3>
              <p className="text-xs text-[var(--text-secondary)] mt-0.5">Global system identification and customer contact</p>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                  Platform Name
                </label>
                <input
                  type="text"
                  value="CHATTRIX"
                  disabled
                  className="w-full px-3.5 py-2.5 bg-[var(--bg-muted)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] cursor-not-allowed opacity-80"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                  Support Email
                </label>
                <input
                  type="email"
                  defaultValue="support@chattrix.app"
                  className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                  Default Platform Language
                </label>
                <select className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]">
                  <option value="en">English (US)</option>
                  <option value="es">Spanish</option>
                  <option value="fr">French</option>
                  <option value="de">German</option>
                </select>
              </div>

              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                  System Timezone
                </label>
                <select className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]">
                  <option value="utc">UTC (Coordinated Universal Time)</option>
                  <option value="ist">IST (UTC +5:30) Asia/Kolkata</option>
                  <option value="est">EST (UTC -5:00) America/New_York</option>
                </select>
              </div>
            </div>
          </div>
        )}

        {/* Tab 2: AUTHENTICATION */}
        {activeTab === 'auth' && (
          <div className="glass-card rounded-2xl p-6 space-y-6">
            <div>
              <h3 className="text-base font-semibold text-[var(--text-primary)]">Authentication & Token Security</h3>
              <p className="text-xs text-[var(--text-secondary)] mt-0.5">Control login validation, token expiration, and security constraints</p>
            </div>

            <div className="space-y-4">
              <div className="flex items-center justify-between p-4 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)]">
                <div>
                  <p className="text-xs font-semibold text-[var(--text-primary)]">Email / Gmail Authentication</p>
                  <p className="text-[11px] text-[var(--text-secondary)]">Allow users to log in with verified email accounts</p>
                </div>
                <StatusBadge status="ACTIVE" size="sm" />
              </div>

              <div className="flex items-center justify-between p-4 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)]">
                <div>
                  <p className="text-xs font-semibold text-[var(--text-primary)]">JWT Access & Refresh Token Service</p>
                  <p className="text-[11px] text-[var(--text-secondary)]">Status of active signing key (never exposed over client admin)</p>
                </div>
                <StatusBadge status="CONFIGURED" size="sm" />
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 pt-2">
                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                    Session Timeout (Minutes)
                  </label>
                  <input
                    type="number"
                    defaultValue="1440"
                    className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
                  />
                </div>

                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                    Password Security Policy
                  </label>
                  <select className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]">
                    <option value="standard">Standard (Min 6 chars)</option>
                    <option value="strict">Strict (Min 8 chars, uppercase + numbers)</option>
                  </select>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Tab 3: CALLING */}
        {activeTab === 'calling' && (
          <div className="glass-card rounded-2xl p-6 space-y-6">
            <div>
              <h3 className="text-base font-semibold text-[var(--text-primary)]">WebRTC Media & Calling Engine</h3>
              <p className="text-xs text-[var(--text-secondary)] mt-0.5">Audio and video streaming, STUN/TURN status, and session limits</p>
            </div>

            <div className="space-y-4">
              <div className="flex items-center justify-between p-4 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)]">
                <div>
                  <p className="text-xs font-semibold text-[var(--text-primary)]">Google STUN Server (stun.l.google.com:19302)</p>
                  <p className="text-[11px] text-[var(--text-secondary)]">Public NAT traversal for peer-to-peer WebRTC connections</p>
                </div>
                <StatusBadge status="CONFIGURED" size="sm" />
              </div>

              <div className="flex items-center justify-between p-4 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)]">
                <div>
                  <p className="text-xs font-semibold text-[var(--text-primary)]">TURN Relay Cluster</p>
                  <p className="text-[11px] text-[var(--text-secondary)]">TURN credentials configured securely on backend without client exposure</p>
                </div>
                <StatusBadge status="CONFIGURED" size="sm" />
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 pt-2">
                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                    Max Call Duration (Seconds)
                  </label>
                  <input
                    type="number"
                    defaultValue="7200"
                    className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
                  />
                  <span className="text-[11px] text-[var(--text-muted)] mt-1 block">2 hours max limit per individual call session</span>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                    Default Video Resolution Cap
                  </label>
                  <select className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]">
                    <option value="720p">720p HD (Balanced bandwidth)</option>
                    <option value="1080p">1080p Full HD</option>
                    <option value="480p">480p SD (Data saver)</option>
                  </select>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Tab 4: MODERATION */}
        {activeTab === 'moderation' && (
          <div className="glass-card rounded-2xl p-6 space-y-6">
            <div>
              <h3 className="text-base font-semibold text-[var(--text-primary)]">Abuse & Auto-Moderation Engine</h3>
              <p className="text-xs text-[var(--text-secondary)] mt-0.5">Threshold policies and automated restriction rules</p>
            </div>

            <div className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                    Auto-Flag Report Threshold
                  </label>
                  <input
                    type="number"
                    defaultValue="3"
                    className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
                  />
                  <span className="text-[11px] text-[var(--text-muted)] mt-1 block">Account flagged for review upon reaching threshold</span>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                    Automatic Suspension Action
                  </label>
                  <select className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]">
                    <option value="manual">Manual admin confirmation only (Recommended)</option>
                    <option value="auto">Automatic session revocation on 5 reports</option>
                  </select>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Tab 5: NOTIFICATIONS */}
        {activeTab === 'notifications' && (
          <div className="glass-card rounded-2xl p-6 space-y-6">
            <div>
              <h3 className="text-base font-semibold text-[var(--text-primary)]">Notifications & System Alerts</h3>
              <p className="text-xs text-[var(--text-secondary)] mt-0.5">Platform email notices and administrative alerts</p>
            </div>

            <div className="space-y-4">
              <label className="flex items-center justify-between p-4 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] cursor-pointer">
                <div>
                  <p className="text-xs font-semibold text-[var(--text-primary)]">Critical Abuse Alerts</p>
                  <p className="text-[11px] text-[var(--text-secondary)]">Receive immediate notice when severe abuse reports are filed</p>
                </div>
                <input type="checkbox" defaultChecked className="h-4 w-4 text-purple-600 rounded" />
              </label>

              <label className="flex items-center justify-between p-4 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] cursor-pointer">
                <div>
                  <p className="text-xs font-semibold text-[var(--text-primary)]">Platform Uptime & STUN Relay Heartbeat</p>
                  <p className="text-[11px] text-[var(--text-secondary)]">Notify when signaling socket experiences connection drops</p>
                </div>
                <input type="checkbox" defaultChecked className="h-4 w-4 text-purple-600 rounded" />
              </label>
            </div>
          </div>
        )}

        {/* Dynamic Database Settings from MySQL (if any exist) */}
        {settings.length > 0 && (
          <div className="glass-card rounded-2xl p-6 space-y-4">
            <h4 className="text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider">
              Persisted Database Parameters ({settings.length})
            </h4>
            <div className="space-y-4">
              {settings.map((s) => (
                <div key={s.setting_key} className="space-y-1.5">
                  <label className="block text-xs font-medium text-[var(--text-secondary)]">
                    {s.setting_key.replace(/_/g, ' ')}
                  </label>
                  <input
                    type="text"
                    value={s.setting_value}
                    onChange={(e) => handleSettingChange(s.setting_key, e.target.value)}
                    className="w-full px-3.5 py-2.5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
                  />
                  {s.description && (
                    <p className="text-[11px] text-[var(--text-muted)]">{s.description}</p>
                  )}
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Save button footer */}
        <div className="flex justify-end pt-4">
          <button
            type="submit"
            disabled={saving}
            className="flex items-center gap-2 px-6 py-2.5 bg-[var(--brand-primary)] hover:bg-[var(--brand-hover)] text-white text-xs font-semibold rounded-xl shadow-md shadow-purple-600/25 transition-all disabled:opacity-50 cursor-pointer"
          >
            <Save className="h-4 w-4" />
            <span>{saving ? 'Persisting...' : 'Save All Settings'}</span>
          </button>
        </div>
      </form>
    </div>
  );
}
