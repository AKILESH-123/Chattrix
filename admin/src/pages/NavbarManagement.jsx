import React, { useState, useEffect, useRef } from 'react';
import {
  Plus,
  GripVertical,
  Trash2,
  Pencil,
  Copy,
  Lock,
  CheckCircle2,
  AlertCircle,
  MessageSquare,
  PhoneCall,
  Users,
  Settings,
  Compass,
  Wallet,
  HelpCircle,
  Sparkles,
  UsersRound,
  Gamepad2,
  Save,
  X,
  RefreshCw,
  RotateCcw,
  Eye,
  Rocket,
  Zap,
  List,
  Play,
} from 'lucide-react';
import api from '../services/api';
import { LoadingSkeleton, ErrorState } from '../components/StateFeedback';

const ICON_MAP = {
  chat: MessageSquare,
  call: PhoneCall,
  contacts: Users,
  settings: Settings,
  groups: UsersRound,
  status: Sparkles,
  communities: UsersRound,
  discover: Compass,
  wallet: Wallet,
  help: HelpCircle,
  games: Gamepad2,
};

const ICON_OPTIONS = [
  { value: 'chat', label: 'Chat Bubble' },
  { value: 'call', label: 'Phone Call' },
  { value: 'contacts', label: 'Contacts' },
  { value: 'settings', label: 'Settings' },
  { value: 'groups', label: 'Groups / Users' },
  { value: 'status', label: 'Status' },
  { value: 'communities', label: 'Communities' },
  { value: 'discover', label: 'Discover' },
  { value: 'wallet', label: 'Wallet' },
  { value: 'help', label: 'Help & Support' },
  { value: 'games', label: 'Games' },
];

const DEST_OPTIONS = [
  { value: 'chats', label: '/chats' },
  { value: 'calls', label: '/calls' },
  { value: 'contacts', label: '/contacts' },
  { value: 'settings', label: '/settings' },
  { value: 'groups', label: '/groups' },
  { value: 'status', label: '/status' },
  { value: 'communities', label: '/communities' },
  { value: 'discover', label: '/discover' },
  { value: 'wallet', label: '/wallet' },
  { value: 'help_support', label: '/help-support' },
  { value: 'games', label: '/games' },
];

const DEFAULT_ITEMS = [
  { id: 1, nav_key: 'chats', label: 'Chats', icon: 'chat', destination: 'chats', is_enabled: true, display_order: 0, is_system: true },
  { id: 2, nav_key: 'calls', label: 'Calls', icon: 'call', destination: 'calls', is_enabled: true, display_order: 1, is_system: true },
  { id: 3, nav_key: 'contacts', label: 'Contacts', icon: 'contacts', destination: 'contacts', is_enabled: true, display_order: 2, is_system: true },
  { id: 4, nav_key: 'settings', label: 'Settings', icon: 'settings', destination: 'settings', is_enabled: true, display_order: 3, is_system: true },
];

const ITEM_DESCRIPTIONS = {
  chats: 'Chat with your friends',
  calls: 'Audio & video calls',
  contacts: 'Find your contacts',
  settings: 'App preferences',
  groups: 'Group conversations',
  status: 'Share daily updates',
  communities: 'Join communities',
  discover: 'Explore channels',
  wallet: 'Payments & rewards',
  help_support: 'Help center & support',
  games: 'Mini games & fun',
};

function renderNavIcon(iconKey, className = 'h-4 w-4') {
  const Icon = ICON_MAP[iconKey] || MessageSquare;
  return <Icon className={className} />;
}

function NavbarPreviewStage({ items, activeKey, onSelectKey, enlarged = false }) {
  const enabled = items.filter((i) => i.is_enabled);
  const snowflakes = [
    { left: '12%', top: '24%', size: 12 },
    { left: '24%', top: '16%', size: 14 },
    { left: '36%', top: '34%', size: 10 },
    { left: '53%', top: '18%', size: 13 },
    { left: '61%', top: '30%', size: 9 },
    { left: '70%', top: '14%', size: 14 },
    { left: '84%', top: '22%', size: 11 },
  ];

  return (
    <div
      className={`relative rounded-2xl bg-gradient-to-b from-[#F1EFFD] to-[#EAE6FB] border border-[#E2DCF6] overflow-hidden ${
        enlarged ? 'px-6 pt-16 pb-7' : 'px-5 pt-10 pb-4'
      }`}
    >
      {/* Subtle blue snowflakes matching reference */}
      {snowflakes.map((sf, idx) => (
        <span
          key={idx}
          className="pointer-events-none select-none absolute text-[#60A5FA]/70 leading-none"
          style={{ left: sf.left, top: sf.top, fontSize: `${sf.size}px` }}
        >
          ❄
        </span>
      ))}

      {/* Decorative pine trees, gift boxes & Santa right above the white pill */}
      <div className="pointer-events-none select-none flex items-end justify-between max-w-2xl mx-auto px-6 -mb-1 relative z-0">
        <div className="flex items-end gap-1">
          <svg width="38" height="48" viewBox="0 0 36 52" fill="none">
            <rect x="15.5" y="42" width="5" height="9" fill="#78350F" />
            <polygon points="4,42 32,42 18,26" fill="#16A34A" />
            <polygon points="7,32 29,32 18,17" fill="#15803D" />
            <polygon points="10,23 26,23 18,10" fill="#16A34A" />
            <circle cx="18" cy="8" r="4" fill="#FDE047" />
          </svg>
          <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
            <rect width="14" height="14" rx="2" fill="#F59E0B" />
            <rect x="5.8" width="2.4" height="14" fill="#EF4444" />
            <rect y="5.8" width="14" height="2.4" fill="#EF4444" />
          </svg>
          <svg width="11" height="11" viewBox="0 0 14 14" fill="none">
            <rect width="14" height="14" rx="2" fill="#7047EB" />
            <rect x="5.8" width="2.4" height="14" fill="#E9D5FF" />
            <rect y="5.8" width="14" height="2.4" fill="#E9D5FF" />
          </svg>
        </div>

        <div className="flex items-end" style={{ animation: 'chattrix-preview-bounce 0.6s ease-in-out infinite' }}>
          <svg width="92" height="50" viewBox="-68 -48 96 50" fill="none">
            <path d="M-58,-18 L-22,-18 L-22,-6 Q-40,-3 -54,-8 Z" fill="#DC2626" />
            <path d="M-60,-2 L-20,-2 Q-15,-2 -16,-7" stroke="#F59E0B" strokeWidth="2.2" strokeLinecap="round" />
            <rect x="-50" y="-28" width="10" height="10" rx="2" fill="#7047EB" />
            <rect x="-46" y="-28" width="2" height="10" fill="#FDE047" />
            <rect x="-38" y="-26" width="9" height="9" rx="2" fill="#10B981" />
            <line x1="-22" y1="-16" x2="-4" y2="-20" stroke="#B45309" strokeWidth="1.4" />
            <circle cx="-5" cy="-25" r="7.5" fill="#92400E" />
            <rect x="-2" y="-7" width="7" height="6" rx="2.5" fill="#1F2937" />
            <rect x="4" y="-7" width="7" height="6" rx="2.5" fill="#1F2937" />
            <rect x="-4" y="-24" width="16" height="18" rx="6" fill="#DC2626" />
            <rect x="-4" y="-14" width="16" height="3" fill="#111827" />
            <rect x="3" y="-14.5" width="4" height="4" fill="#FBBF24" />
            <circle cx="5" cy="-29" r="6.2" fill="#FED7AA" />
            <circle cx="7" cy="-26" r="5" fill="#FFFFFF" />
            <path d="M-1,-33 L10,-33 L1,-43 Z" fill="#DC2626" />
            <rect x="-2" y="-34" width="14" height="3.2" rx="1.6" fill="#FFFFFF" />
            <circle cx="0" cy="-43" r="2.5" fill="#FFFFFF" />
          </svg>
        </div>

        <div className="flex items-end gap-1">
          <svg width="13" height="13" viewBox="0 0 14 14" fill="none">
            <rect width="14" height="14" rx="2" fill="#10B981" />
            <rect x="5.8" width="2.4" height="14" fill="#FDE047" />
            <rect y="5.8" width="14" height="2.4" fill="#FDE047" />
          </svg>
          <svg width="36" height="46" viewBox="0 0 36 52" fill="none">
            <rect x="15.5" y="42" width="5" height="9" fill="#78350F" />
            <polygon points="4,42 32,42 18,26" fill="#16A34A" />
            <polygon points="7,32 29,32 18,17" fill="#15803D" />
            <polygon points="10,23 26,23 18,10" fill="#16A34A" />
            <circle cx="18" cy="8" r="4" fill="#FDE047" />
          </svg>
        </div>
      </div>

      {/* Pure white floating pill bottom navbar (always light like reference) */}
      <div className="relative z-10 max-w-3xl mx-auto h-[68px] px-3 py-1.5 rounded-full bg-white shadow-[0_8px_28px_rgba(112,71,235,0.12)] border border-black/[0.04] flex items-center justify-between gap-1 overflow-x-auto">
        {enabled.length === 0 ? (
          <span className="text-xs text-[#64748B] mx-auto">No enabled navigation items</span>
        ) : (
          enabled.map((it) => {
            const isActive = activeKey === it.nav_key;
            return (
              <button
                key={it.id ?? it.nav_key}
                type="button"
                onClick={() => onSelectKey(it.nav_key)}
                className={`flex flex-col items-center justify-center gap-0.5 rounded-full transition-all duration-200 cursor-pointer shrink-0 ${
                  isActive
                    ? 'px-8 py-2 bg-[#EFEAFF] text-[#7047EB]'
                    : 'px-6 py-2 text-[#64748B] hover:bg-[#F5F3FF]'
                }`}
              >
                {renderNavIcon(it.icon, 'h-5 w-5')}
                <span className={`text-[11px] leading-tight ${isActive ? 'font-bold' : 'font-medium'} whitespace-nowrap`}>
                  {it.label}
                </span>
              </button>
            );
          })
        )}
      </div>

      <style>{`
        @keyframes chattrix-preview-bounce {
          0%, 100% { transform: translateY(0px); }
          50% { transform: translateY(-2.5px); }
        }
      `}</style>
    </div>
  );
}

export default function NavbarManagement() {
  const addFormRef = useRef(null);
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [filter, setFilter] = useState('all');
  const [orderDirty, setOrderDirty] = useState(false);
  const [savingOrder, setSavingOrder] = useState(false);
  const [publishing, setPublishing] = useState(false);
  const [resetting, setResetting] = useState(false);
  const [toast, setToast] = useState(null);
  const [dragIndex, setDragIndex] = useState(null);
  const [previewActiveKey, setPreviewActiveKey] = useState('chats');
  const [previewModalOpen, setPreviewModalOpen] = useState(false);

  // Inline Add Form state
  const [addForm, setAddForm] = useState({
    label: '',
    nav_key: '',
    icon: 'groups',
    destination: 'groups',
    display_order: 5,
    is_enabled: true,
  });
  const [addSaving, setAddSaving] = useState(false);

  // Edit Modal state
  const [editItem, setEditItem] = useState(null);
  const [editForm, setEditForm] = useState({
    label: '',
    icon: 'chat',
    destination: 'chats',
    is_enabled: true,
  });
  const [editSaving, setEditSaving] = useState(false);

  const showToast = (type, message) => {
    setToast({ type, message });
    setTimeout(() => setToast(null), 3500);
  };

  const fetchItems = async () => {
    try {
      setLoading(true);
      setError(null);
      const res = await api.get('/admin/navbar');
      if (res.success) {
        const list = res.data.items || [];
        setItems(list);
        setOrderDirty(false);
        setAddForm((f) => ({ ...f, display_order: list.length + 1 }));
        const firstEnabled = list.find((i) => i.is_enabled);
        if (firstEnabled) setPreviewActiveKey(firstEnabled.nav_key);
      }
    } catch (err) {
      setItems((prev) => (prev.length > 0 ? prev : DEFAULT_ITEMS));
      setAddForm((f) => ({ ...f, display_order: 5 }));
      setError('Backend endpoint /api/v1/admin/navbar is not deployed on Render yet — showing default preview items. Push backend changes to sync live with TiDB.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchItems();
  }, []);

  const handleToggle = async (item) => {
    if (item.is_system && item.is_enabled) {
      if (!window.confirm(`"${item.label}" is a core navigation item. Disable it in the mobile app?`)) {
        return;
      }
    }
    const nextEnabled = !item.is_enabled;
    setItems((prev) =>
      prev.map((i) => (i.id === item.id ? { ...i, is_enabled: nextEnabled } : i))
    );
    try {
      await api.put(`/admin/navbar/${item.id}`, { is_enabled: nextEnabled });
      showToast('success', `"${item.label}" ${nextEnabled ? 'enabled' : 'disabled'} & synced.`);
    } catch (err) {
      setItems((prev) =>
        prev.map((i) => (i.id === item.id ? { ...i, is_enabled: !nextEnabled } : i))
      );
      showToast('error', err.message || 'Failed to update status.');
    }
  };

  const handleDragStart = (idx) => setDragIndex(idx);
  const handleDragOver = (e) => e.preventDefault();
  const handleDrop = (dropIdx) => {
    if (dragIndex === null || dragIndex === dropIdx) return;
    setItems((prev) => {
      const updated = [...prev];
      const [moved] = updated.splice(dragIndex, 1);
      updated.splice(dropIdx, 0, moved);
      return updated.map((it, i) => ({ ...it, display_order: i }));
    });
    setDragIndex(null);
    setOrderDirty(true);
  };

  const handleSaveOrder = async () => {
    setSavingOrder(true);
    try {
      const order = items.map((it, i) => ({ id: it.id, display_order: i }));
      const res = await api.put('/admin/navbar/reorder', { order });
      if (res.success) {
        setItems(res.data.items || items);
        setOrderDirty(false);
        showToast('success', 'Order saved and published to mobile apps!');
      }
    } catch (err) {
      showToast('error', err.message || 'Failed to save order.');
    } finally {
      setSavingOrder(false);
    }
  };

  const handleAddSubmit = async (e) => {
    e.preventDefault();
    const label = addForm.label.trim();
    const key = addForm.nav_key.trim().toLowerCase().replace(/[^a-z0-9_]/g, '_');
    if (!label || !key) {
      showToast('error', 'Label and unique Key are required.');
      return;
    }
    setAddSaving(true);
    try {
      const res = await api.post('/admin/navbar', {
        nav_key: key,
        label,
        icon: addForm.icon,
        destination: addForm.destination,
        is_enabled: addForm.is_enabled,
        display_order: Math.max(0, Number(addForm.display_order) - 1),
      });
      if (res.success) {
        const nextList = [...items, res.data.item].sort((a, b) => a.display_order - b.display_order);
        setItems(nextList);
        setAddForm({
          label: '',
          nav_key: '',
          icon: 'groups',
          destination: 'groups',
          display_order: nextList.length + 1,
          is_enabled: true,
        });
        showToast('success', `"${label}" added to navbar & published!`);
      }
    } catch (err) {
      showToast('error', err.message || 'Failed to add navigation item.');
    } finally {
      setAddSaving(false);
    }
  };

  const handleDuplicate = (item) => {
    setAddForm({
      label: `${item.label} Copy`,
      nav_key: `${item.nav_key}_copy`,
      icon: item.icon,
      destination: item.destination,
      display_order: items.length + 1,
      is_enabled: false,
    });
    addFormRef.current?.scrollIntoView({ behavior: 'smooth', block: 'center' });
    showToast('success', 'Duplicated into the Add form — edit key & click Add Item.');
  };

  const openEditModal = (item) => {
    setEditItem(item);
    setEditForm({
      label: item.label,
      icon: item.icon,
      destination: item.destination,
      is_enabled: item.is_enabled,
    });
  };

  const handleEditSave = async (e) => {
    e.preventDefault();
    if (!editForm.label.trim()) {
      showToast('error', 'Label cannot be empty.');
      return;
    }
    setEditSaving(true);
    try {
      const res = await api.put(`/admin/navbar/${editItem.id}`, {
        label: editForm.label.trim(),
        icon: editForm.icon,
        destination: editForm.destination,
        is_enabled: editForm.is_enabled,
      });
      if (res.success) {
        setItems((prev) =>
          prev.map((i) => (i.id === editItem.id ? res.data.item : i))
        );
        setEditItem(null);
        showToast('success', `"${editForm.label.trim()}" updated & published!`);
      }
    } catch (err) {
      showToast('error', err.message || 'Failed to save changes.');
    } finally {
      setEditSaving(false);
    }
  };

  const handleDelete = async (item) => {
    if (item.is_system) return;
    if (!window.confirm(`Permanently delete "${item.label}"?`)) return;
    try {
      await api.delete(`/admin/navbar/${item.id}`);
      setItems((prev) => prev.filter((i) => i.id !== item.id));
      showToast('success', `"${item.label}" deleted.`);
    } catch (err) {
      showToast('error', err.message || 'Failed to delete item.');
    }
  };

  const handleResetDefaults = async () => {
    if (!window.confirm('Reset the mobile navbar to default items (Chats, Calls, Contacts, Settings)?')) return;
    setResetting(true);
    try {
      const res = await api.post('/admin/navbar/reset');
      if (res.success) {
        setItems(res.data.items || []);
        setOrderDirty(false);
        showToast('success', 'Navbar reset to default items & published!');
      }
    } catch (err) {
      showToast('error', err.message || 'Failed to reset navbar.');
    } finally {
      setResetting(false);
    }
  };

  const handlePublishChanges = async () => {
    setPublishing(true);
    try {
      if (orderDirty) {
        const order = items.map((it, i) => ({ id: it.id, display_order: i }));
        await api.put('/admin/navbar/reorder', { order });
        setOrderDirty(false);
      }
      await api.post('/admin/navbar/publish');
      showToast('success', 'Published! Connected mobile apps updated in real time.');
    } catch (err) {
      showToast('error', err.message || 'Failed to publish changes.');
    } finally {
      setPublishing(false);
    }
  };

  const visibleItems = items.filter((i) => {
    if (filter === 'enabled') return i.is_enabled;
    if (filter === 'disabled') return !i.is_enabled;
    return true;
  });

  if (loading) {
    return <LoadingSkeleton rows={5} columns={5} />;
  }

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <div className="h-11 w-11 rounded-2xl bg-[#7047EB] text-white flex items-center justify-center shadow-md shadow-purple-600/25 shrink-0">
            <Settings className="h-5 w-5" />
          </div>
          <div>
            <h1 className="text-2xl font-extrabold tracking-tight text-[var(--text-primary)]">
              Navbar Management
            </h1>
            <p className="text-xs text-[var(--text-secondary)]">
              Dynamically control the Chattrix mobile app bottom navigation bar without releasing a new APK.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2.5">
          <button
            type="button"
            onClick={fetchItems}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl border border-[var(--border-main)] bg-[var(--bg-card)] text-xs font-semibold text-[var(--text-primary)] hover:bg-[var(--bg-muted)] cursor-pointer shadow-xs"
          >
            <RefreshCw className="h-3.5 w-3.5" />
            Refresh
          </button>
          <button
            type="button"
            onClick={() => addFormRef.current?.scrollIntoView({ behavior: 'smooth', block: 'center' })}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold shadow-md shadow-purple-600/25 cursor-pointer"
          >
            <Plus className="h-4 w-4" />
            Add Navigation Item
          </button>
        </div>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl border bg-amber-50 dark:bg-amber-950/40 border-amber-200 dark:border-amber-800/40 text-amber-800 dark:text-amber-300 text-xs font-medium flex items-center gap-2.5">
          <AlertCircle className="h-4 w-4 shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {toast && (
        <div
          className={`p-3.5 rounded-xl border text-xs font-medium flex items-center gap-2.5 ${
            toast.type === 'success'
              ? 'bg-emerald-50 dark:bg-emerald-950/40 border-emerald-200 dark:border-emerald-800/40 text-emerald-700 dark:text-emerald-400'
              : 'bg-rose-50 dark:bg-rose-950/40 border-rose-200 dark:border-rose-800/40 text-rose-700 dark:text-rose-400'
          }`}
        >
          {toast.type === 'success' ? (
            <CheckCircle2 className="h-4 w-4 shrink-0" />
          ) : (
            <AlertCircle className="h-4 w-4 shrink-0" />
          )}
          <span>{toast.message}</span>
        </div>
      )}

      {/* Live Mobile Navbar Preview */}
      <div className="bg-[var(--bg-card)] rounded-2xl border border-[var(--border-main)] shadow-sm p-5 space-y-4">
        <div className="flex items-center justify-between gap-2">
          <div className="flex items-center gap-2.5">
            <div className="h-7 w-7 rounded-lg bg-[#7047EB]/15 text-[#7047EB] flex items-center justify-center">
              <Play className="h-3.5 w-3.5 fill-current" />
            </div>
            <div>
              <h2 className="text-sm font-bold text-[var(--text-primary)]">
                Live Mobile Navbar Preview
              </h2>
              <p className="text-[11px] text-[var(--text-secondary)]">
                This is how the navigation bar will appear in the Chattrix app
              </p>
            </div>
          </div>
          <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-50 dark:bg-emerald-950/40 border border-emerald-200/70 dark:border-emerald-800/40 text-emerald-700 dark:text-emerald-400 text-[11px] font-semibold">
            <span className={`h-2 w-2 rounded-full ${orderDirty ? 'bg-amber-500' : 'bg-emerald-500'}`} />
            {orderDirty ? 'Pending Changes' : 'Real-time Preview'}
          </span>
        </div>

        <NavbarPreviewStage
          items={items}
          activeKey={previewActiveKey}
          onSelectKey={setPreviewActiveKey}
        />
      </div>

      {/* Navigation Items Table */}
      <div className="bg-[var(--bg-card)] rounded-2xl border border-[var(--border-main)] shadow-sm overflow-hidden">
        <div className="px-5 py-4 border-b border-[var(--border-main)] flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <List className="h-4.5 w-4.5 text-[#7047EB]" />
            <div>
              <h2 className="text-sm font-bold text-[var(--text-primary)]">
                Navigation Items ({items.length})
              </h2>
              <p className="text-[11px] text-[var(--text-secondary)]">
                Manage, enable or disable navigation items and customize their order
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2.5">
            <select
              value={filter}
              onChange={(e) => setFilter(e.target.value)}
              className="px-3 py-1.5 rounded-xl border border-[var(--border-main)] bg-[var(--bg-muted)] text-xs font-medium text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
            >
              <option value="all">All Items</option>
              <option value="enabled">Enabled Only</option>
              <option value="disabled">Disabled Only</option>
            </select>
            <button
              type="button"
              onClick={handleSaveOrder}
              disabled={savingOrder}
              className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold shadow-sm cursor-pointer disabled:opacity-60"
            >
              <Save className="h-3.5 w-3.5" />
              {savingOrder ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-[var(--border-main)] bg-[var(--bg-muted)]/50 text-[11px] font-semibold uppercase tracking-wider text-[var(--text-secondary)]">
                <th className="py-3 px-4 w-10"></th>
                <th className="py-3 px-3 w-16">Order</th>
                <th className="py-3 px-3 w-16">Icon</th>
                <th className="py-3 px-3">Label</th>
                <th className="py-3 px-3">Key</th>
                <th className="py-3 px-3">Destination</th>
                <th className="py-3 px-3">Status</th>
                <th className="py-3 px-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[var(--border-main)]">
              {visibleItems.map((item, idx) => (
                <tr
                  key={item.id}
                  draggable
                  onDragStart={() => handleDragStart(idx)}
                  onDragOver={handleDragOver}
                  onDrop={() => handleDrop(idx)}
                  className={`transition-colors hover:bg-[var(--bg-muted)]/40 ${
                    dragIndex === idx ? 'opacity-50' : ''
                  }`}
                >
                  <td className="py-3.5 px-4 text-[var(--text-secondary)] cursor-grab active:cursor-grabbing">
                    <GripVertical className="h-4 w-4" />
                  </td>
                  <td className="py-3.5 px-3">
                    <span className="inline-flex h-8 w-8 items-center justify-center rounded-full bg-[#EFEAFF] text-[#5B32D6] text-xs font-extrabold border border-[#E0D6FF]">
                      {idx + 1}
                    </span>
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="h-9 w-9 rounded-xl bg-[#F3EFFF] text-[#6C3CE9] border border-[#E4DBFF] flex items-center justify-center">
                      {renderNavIcon(item.icon, 'h-4.5 w-4.5')}
                    </div>
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="flex items-center gap-1.5">
                      <span className="text-xs font-bold text-[var(--text-primary)]">
                        {item.label}
                      </span>
                      {item.is_system && (
                        <Lock className="h-3 w-3 text-[#7047EB]/60" title="Core system item" />
                      )}
                    </div>
                    <span className="text-[11px] text-[var(--text-secondary)]">
                      {ITEM_DESCRIPTIONS[item.destination] || 'Mobile screen'}
                    </span>
                  </td>
                  <td className="py-3.5 px-3">
                    <span className="px-2.5 py-1 rounded-lg bg-[var(--bg-muted)] border border-[var(--border-main)] font-mono text-[11px] text-[var(--text-secondary)]">
                      {item.nav_key}
                    </span>
                  </td>
                  <td className="py-3.5 px-3 text-xs font-mono text-[var(--text-secondary)]">
                    /{item.destination.replace('_', '-')}
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="flex items-center gap-2.5">
                      <button
                        type="button"
                        onClick={() => handleToggle(item)}
                        className={`relative inline-flex h-6 w-11 items-center rounded-full transition-colors cursor-pointer ${
                          item.is_enabled ? 'bg-[#7047EB]' : 'bg-slate-300 dark:bg-slate-700'
                        }`}
                        aria-label={`Toggle ${item.label}`}
                      >
                        <span
                          className={`inline-block h-4 w-4 transform rounded-full bg-white transition-transform ${
                            item.is_enabled ? 'translate-x-6' : 'translate-x-1'
                          }`}
                        />
                      </button>
                      <span
                        className={`inline-flex items-center gap-1 text-[11px] font-semibold ${
                          item.is_enabled
                            ? 'text-emerald-600 dark:text-emerald-400'
                            : 'text-[var(--text-secondary)]'
                        }`}
                      >
                        <span
                          className={`h-1.5 w-1.5 rounded-full ${
                            item.is_enabled ? 'bg-emerald-500' : 'bg-slate-400'
                          }`}
                        />
                        {item.is_enabled ? 'Enabled' : 'Disabled'}
                      </span>
                    </div>
                  </td>
                  <td className="py-3.5 px-4 text-right">
                    <div className="inline-flex items-center gap-1">
                      <button
                        type="button"
                        onClick={() => openEditModal(item)}
                        className="p-2 rounded-lg text-[var(--text-secondary)] hover:text-[#7047EB] hover:bg-purple-50 dark:hover:bg-purple-950/40 cursor-pointer"
                        title="Edit"
                      >
                        <Pencil className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => handleDuplicate(item)}
                        className="p-2 rounded-lg text-[var(--text-secondary)] hover:text-[#7047EB] hover:bg-purple-50 dark:hover:bg-purple-950/40 cursor-pointer"
                        title="Duplicate"
                      >
                        <Copy className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => handleDelete(item)}
                        disabled={item.is_system}
                        className="p-2 rounded-lg text-[var(--text-secondary)] hover:text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-950/40 disabled:opacity-30 disabled:cursor-not-allowed cursor-pointer"
                        title={item.is_system ? 'Core item cannot be deleted' : 'Delete'}
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Bottom 2-Column Row: Add New Navigation Item + Quick Actions */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        {/* Inline Add New Navigation Item */}
        <form
          ref={addFormRef}
          onSubmit={handleAddSubmit}
          className="lg:col-span-2 bg-[var(--bg-card)] rounded-2xl border border-[var(--border-main)] shadow-sm p-5 space-y-4"
        >
          <div className="flex items-center gap-2.5">
            <div className="h-7 w-7 rounded-full bg-[#7047EB] text-white flex items-center justify-center">
              <Plus className="h-4 w-4" />
            </div>
            <div>
              <h3 className="text-sm font-bold text-[var(--text-primary)]">
                Add New Navigation Item
              </h3>
              <p className="text-[11px] text-[var(--text-secondary)]">
                Create a new item for the bottom navigation
              </p>
            </div>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-3 items-end">
            <div>
              <label className="block text-[11px] font-semibold text-[var(--text-primary)] mb-1">
                Label *
              </label>
              <input
                type="text"
                value={addForm.label}
                onChange={(e) => setAddForm((f) => ({ ...f, label: e.target.value }))}
                placeholder="e.g. Groups"
                className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
              />
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-[var(--text-primary)] mb-1">
                Key *
              </label>
              <input
                type="text"
                value={addForm.nav_key}
                onChange={(e) => setAddForm((f) => ({ ...f, nav_key: e.target.value }))}
                placeholder="e.g. groups"
                className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs font-mono text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
              />
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-[var(--text-primary)] mb-1">
                Icon *
              </label>
              <select
                value={addForm.icon}
                onChange={(e) => setAddForm((f) => ({ ...f, icon: e.target.value }))}
                className="w-full px-2.5 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
              >
                {ICON_OPTIONS.map((o) => (
                  <option key={o.value} value={o.value}>{o.label}</option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-[var(--text-primary)] mb-1">
                Destination *
              </label>
              <select
                value={addForm.destination}
                onChange={(e) => setAddForm((f) => ({ ...f, destination: e.target.value }))}
                className="w-full px-2.5 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
              >
                {DEST_OPTIONS.map((o) => (
                  <option key={o.value} value={o.value}>{o.label}</option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-[var(--text-primary)] mb-1">
                Order
              </label>
              <input
                type="number"
                min="1"
                value={addForm.display_order}
                onChange={(e) => setAddForm((f) => ({ ...f, display_order: e.target.value }))}
                className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
              />
            </div>

            <div className="flex flex-col items-start">
              <label className="block text-[11px] font-semibold text-[var(--text-primary)] mb-2">
                Enabled
              </label>
              <button
                type="button"
                onClick={() => setAddForm((f) => ({ ...f, is_enabled: !f.is_enabled }))}
                className={`relative inline-flex h-6 w-11 items-center rounded-full transition-colors cursor-pointer ${
                  addForm.is_enabled ? 'bg-[#7047EB]' : 'bg-slate-300 dark:bg-slate-700'
                }`}
              >
                <span
                  className={`inline-block h-4 w-4 transform rounded-full bg-white transition-transform ${
                    addForm.is_enabled ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
          </div>

          <div className="flex items-center justify-between pt-2">
            <button
              type="button"
              onClick={() =>
                setAddForm({
                  label: '',
                  nav_key: '',
                  icon: 'groups',
                  destination: 'groups',
                  display_order: items.length + 1,
                  is_enabled: true,
                })
              }
              className="px-4 py-2 rounded-xl border border-[var(--border-main)] text-xs font-semibold text-[var(--text-secondary)] hover:bg-[var(--bg-muted)] cursor-pointer"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={addSaving}
              className="inline-flex items-center gap-1.5 px-5 py-2 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold shadow-sm cursor-pointer disabled:opacity-60"
            >
              <Plus className="h-4 w-4" />
              {addSaving ? 'Adding...' : 'Add Item'}
            </button>
          </div>
        </form>

        {/* Quick Actions */}
        <div className="bg-[var(--bg-card)] rounded-2xl border border-[var(--border-main)] shadow-sm p-5 space-y-4">
          <div className="flex items-center gap-2.5">
            <Zap className="h-4.5 w-4.5 text-[#7047EB]" />
            <div>
              <h3 className="text-sm font-bold text-[var(--text-primary)]">Quick Actions</h3>
              <p className="text-[11px] text-[var(--text-secondary)]">
                Manage your navbar settings
              </p>
            </div>
          </div>

          <div className="grid grid-cols-3 gap-2.5">
            <button
              type="button"
              onClick={handleResetDefaults}
              disabled={resetting}
              className="flex flex-col items-center justify-center text-center gap-1.5 p-3 rounded-xl border border-[var(--border-main)] bg-[var(--bg-muted)]/60 hover:bg-[var(--bg-muted)] text-[var(--text-primary)] cursor-pointer disabled:opacity-60"
            >
              <RotateCcw className="h-4 w-4 text-[#7047EB]" />
              <span className="text-[11px] font-bold leading-tight">
                {resetting ? 'Resetting...' : 'Reset to Default'}
              </span>
              <span className="text-[9.5px] text-[var(--text-secondary)] leading-tight">
                Restore defaults
              </span>
            </button>

            <button
              type="button"
              onClick={() => setPreviewModalOpen(true)}
              className="flex flex-col items-center justify-center text-center gap-1.5 p-3 rounded-xl border border-[var(--border-main)] bg-[var(--bg-muted)]/60 hover:bg-[var(--bg-muted)] text-[var(--text-primary)] cursor-pointer"
            >
              <Eye className="h-4 w-4 text-[#7047EB]" />
              <span className="text-[11px] font-bold leading-tight">Preview Changes</span>
              <span className="text-[9.5px] text-[var(--text-secondary)] leading-tight">
                See live preview
              </span>
            </button>

            <button
              type="button"
              onClick={handlePublishChanges}
              disabled={publishing}
              className="flex flex-col items-center justify-center text-center gap-1.5 p-3 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white shadow-md shadow-purple-600/25 cursor-pointer disabled:opacity-60"
            >
              <Rocket className="h-4 w-4" />
              <span className="text-[11px] font-bold leading-tight">
                {publishing ? 'Publishing...' : 'Publish Changes'}
              </span>
              <span className="text-[9.5px] text-purple-100 leading-tight">
                Apply to app
              </span>
            </button>
          </div>
        </div>
      </div>

      {/* Edit Modal */}
      {editItem && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/60 backdrop-blur-xs p-4">
          <div className="w-full max-w-md rounded-2xl bg-[var(--bg-card)] border border-[var(--border-main)] shadow-2xl overflow-hidden">
            <div className="px-6 py-4 border-b border-[var(--border-main)] flex items-center justify-between">
              <h3 className="text-sm font-bold text-[var(--text-primary)]">
                Edit &ldquo;{editItem.label}&rdquo;
              </h3>
              <button
                type="button"
                onClick={() => setEditItem(null)}
                className="p-1 text-[var(--text-secondary)] hover:text-[var(--text-primary)] cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            <form onSubmit={handleEditSave} className="p-6 space-y-4">
              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                  Label
                </label>
                <input
                  type="text"
                  value={editForm.label}
                  onChange={(e) => setEditForm((f) => ({ ...f, label: e.target.value }))}
                  className="w-full px-3.5 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                    Icon
                  </label>
                  <select
                    value={editForm.icon}
                    onChange={(e) => setEditForm((f) => ({ ...f, icon: e.target.value }))}
                    className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)]"
                  >
                    {ICON_OPTIONS.map((o) => (
                      <option key={o.value} value={o.value}>{o.label}</option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                    Destination
                  </label>
                  <select
                    value={editForm.destination}
                    onChange={(e) => setEditForm((f) => ({ ...f, destination: e.target.value }))}
                    className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)]"
                  >
                    {DEST_OPTIONS.map((o) => (
                      <option key={o.value} value={o.value}>{o.label}</option>
                    ))}
                  </select>
                </div>
              </div>
              <label className="flex items-center gap-2 text-xs text-[var(--text-primary)] cursor-pointer">
                <input
                  type="checkbox"
                  checked={editForm.is_enabled}
                  onChange={(e) => setEditForm((f) => ({ ...f, is_enabled: e.target.checked }))}
                  className="h-4 w-4 accent-[#7047EB]"
                />
                <span>Enabled in mobile navbar</span>
              </label>
              <div className="flex justify-end gap-2 pt-3 border-t border-[var(--border-main)]">
                <button
                  type="button"
                  onClick={() => setEditItem(null)}
                  className="px-4 py-2 rounded-xl border border-[var(--border-main)] text-xs font-semibold text-[var(--text-secondary)] cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={editSaving}
                  className="px-4 py-2 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold cursor-pointer disabled:opacity-60"
                >
                  {editSaving ? 'Saving...' : 'Save Changes'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Enlarged Preview Modal */}
      {previewModalOpen && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/60 backdrop-blur-xs p-4">
          <div className="w-full max-w-3xl rounded-2xl bg-[var(--bg-card)] border border-[var(--border-main)] shadow-2xl overflow-hidden">
            <div className="px-6 py-4 border-b border-[var(--border-main)] flex items-center justify-between">
              <h3 className="text-sm font-bold text-[var(--text-primary)]">
                Enlarged Mobile Navbar Preview
              </h3>
              <button
                type="button"
                onClick={() => setPreviewModalOpen(false)}
                className="p-1 text-[var(--text-secondary)] hover:text-[var(--text-primary)] cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            <div className="p-6">
              <NavbarPreviewStage
                items={items}
                activeKey={previewActiveKey}
                onSelectKey={setPreviewActiveKey}
                enlarged
              />
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
