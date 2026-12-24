import React, { useState, useEffect } from 'react';
import {
  Plus,
  GripVertical,
  Trash2,
  Pencil,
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
  Save,
  X,
  RefreshCw,
} from 'lucide-react';
import api from '../services/api';
import { PageHeader } from '../components/PageHeader';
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
};

const ICON_OPTIONS = [
  { value: 'chat', label: 'Chat Bubble' },
  { value: 'call', label: 'Phone Call' },
  { value: 'contacts', label: 'Contacts' },
  { value: 'settings', label: 'Settings' },
  { value: 'groups', label: 'Groups' },
  { value: 'status', label: 'Status' },
  { value: 'communities', label: 'Communities' },
  { value: 'discover', label: 'Discover' },
  { value: 'wallet', label: 'Wallet' },
  { value: 'help', label: 'Help & Support' },
];

const DEST_OPTIONS = [
  { value: 'chats', label: 'Chats (Core)' },
  { value: 'calls', label: 'Calls (Core)' },
  { value: 'contacts', label: 'Contacts (Core)' },
  { value: 'settings', label: 'Settings (Core)' },
  { value: 'groups', label: 'Groups (Coming Soon)' },
  { value: 'status', label: 'Status (Coming Soon)' },
  { value: 'communities', label: 'Communities (Coming Soon)' },
  { value: 'discover', label: 'Discover (Coming Soon)' },
  { value: 'wallet', label: 'Wallet (Coming Soon)' },
  { value: 'help_support', label: 'Help & Support (Coming Soon)' },
];

function renderNavIcon(iconKey, className = 'h-4 w-4') {
  const Icon = ICON_MAP[iconKey] || MessageSquare;
  return <Icon className={className} />;
}

export default function NavbarManagement() {
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [savingOrder, setSavingOrder] = useState(false);
  const [orderDirty, setOrderDirty] = useState(false);
  const [toast, setToast] = useState(null);
  const [dragIndex, setDragIndex] = useState(null);
  const [previewActiveKey, setPreviewActiveKey] = useState('chats');

  // Add/Edit Modal
  const [modalOpen, setModalOpen] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [form, setForm] = useState({
    nav_key: '',
    label: '',
    icon: 'groups',
    destination: 'groups',
    is_enabled: true,
  });
  const [formSaving, setFormSaving] = useState(false);
  const [formError, setFormError] = useState('');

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
        const firstEnabled = list.find((i) => i.is_enabled);
        if (firstEnabled) setPreviewActiveKey(firstEnabled.nav_key);
      }
    } catch (err) {
      setError(err.message || 'Failed to load navbar configuration.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchItems();
  }, []);

  const handleToggle = async (item) => {
    const nextEnabled = !item.is_enabled;
    // Optimistic update
    setItems((prev) =>
      prev.map((i) => (i.id === item.id ? { ...i, is_enabled: nextEnabled } : i))
    );
    try {
      await api.put(`/admin/navbar/${item.id}`, { is_enabled: nextEnabled });
      showToast('success', `"${item.label}" ${nextEnabled ? 'enabled' : 'disabled'} & published.`);
    } catch (err) {
      // Revert
      setItems((prev) =>
        prev.map((i) => (i.id === item.id ? { ...i, is_enabled: !nextEnabled } : i))
      );
      showToast('error', err.message || 'Failed to update item status.');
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

  const handlePublishOrder = async () => {
    setSavingOrder(true);
    try {
      const order = items.map((it, i) => ({ id: it.id, display_order: i }));
      const res = await api.put('/admin/navbar/reorder', { order });
      if (res.success) {
        setItems(res.data.items || items);
        setOrderDirty(false);
        showToast('success', 'Navbar order saved and published to mobile apps!');
      }
    } catch (err) {
      showToast('error', err.message || 'Failed to publish navbar order.');
    } finally {
      setSavingOrder(false);
    }
  };

  const openAddModal = () => {
    setEditingItem(null);
    setForm({
      nav_key: '',
      label: '',
      icon: 'groups',
      destination: 'groups',
      is_enabled: true,
    });
    setFormError('');
    setModalOpen(true);
  };

  const openEditModal = (item) => {
    setEditingItem(item);
    setForm({
      nav_key: item.nav_key,
      label: item.label,
      icon: item.icon,
      destination: item.destination,
      is_enabled: item.is_enabled,
    });
    setFormError('');
    setModalOpen(true);
  };

  const handleSaveForm = async (e) => {
    e.preventDefault();
    setFormError('');
    if (!form.label.trim()) {
      setFormError('Label is required.');
      return;
    }
    if (!editingItem && !form.nav_key.trim()) {
      setFormError('Unique navigation key is required.');
      return;
    }
    setFormSaving(true);
    try {
      if (editingItem) {
        const res = await api.put(`/admin/navbar/${editingItem.id}`, {
          label: form.label.trim(),
          icon: form.icon,
          destination: form.destination,
          is_enabled: form.is_enabled,
        });
        if (res.success) {
          setItems((prev) =>
            prev.map((i) => (i.id === editingItem.id ? res.data.item : i))
          );
          showToast('success', `"${form.label.trim()}" updated & published.`);
          setModalOpen(false);
        }
      } else {
        const res = await api.post('/admin/navbar', {
          nav_key: form.nav_key.trim().toLowerCase().replace(/[^a-z0-9_]/g, '_'),
          label: form.label.trim(),
          icon: form.icon,
          destination: form.destination,
          is_enabled: form.is_enabled,
          display_order: items.length,
        });
        if (res.success) {
          setItems((prev) => [...prev, res.data.item]);
          showToast('success', `"${form.label.trim()}" added & published.`);
          setModalOpen(false);
        }
      }
    } catch (err) {
      setFormError(err.message || 'Operation failed.');
    } finally {
      setFormSaving(false);
    }
  };

  const handleDelete = async (item) => {
    if (item.is_system) return;
    if (!window.confirm(`Permanently delete "${item.label}" from the mobile navbar?`)) return;
    try {
      await api.delete(`/admin/navbar/${item.id}`);
      setItems((prev) => prev.filter((i) => i.id !== item.id));
      showToast('success', `"${item.label}" deleted.`);
    } catch (err) {
      showToast('error', err.message || 'Failed to delete item.');
    }
  };

  const enabledItems = items.filter((i) => i.is_enabled);

  if (loading) {
    return <LoadingSkeleton rows={5} columns={4} />;
  }

  if (error && items.length === 0) {
    return <ErrorState message={error} onRetry={fetchItems} />;
  }

  return (
    <div className="space-y-6 animate-fade-in max-w-6xl">
      <PageHeader
        title="Navbar Management"
        subtitle="Dynamically control the Chattrix mobile app bottom navigation bar without releasing a new APK"
        actions={
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={fetchItems}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl border border-[var(--border-main)] bg-[var(--bg-card)] text-xs font-semibold text-[var(--text-primary)] hover:bg-[var(--bg-muted)] cursor-pointer"
            >
              <RefreshCw className="h-3.5 w-3.5" />
              Refresh
            </button>
            {orderDirty && (
              <button
                type="button"
                onClick={handlePublishOrder}
                disabled={savingOrder}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-semibold shadow-sm cursor-pointer disabled:opacity-60"
              >
                <Save className="h-3.5 w-3.5" />
                {savingOrder ? 'Publishing...' : 'Publish Order'}
              </button>
            )}
            <button
              type="button"
              onClick={openAddModal}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold shadow-md shadow-purple-600/25 cursor-pointer"
            >
              <Plus className="h-4 w-4" />
              Add Item
            </button>
          </div>
        }
      />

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

      {/* Live Mobile Bottom Navbar Preview */}
      <div className="glass-card rounded-2xl p-6 space-y-4">
        <div className="flex items-center justify-between">
          <div>
            <h3 className="text-sm font-semibold text-[var(--text-primary)]">
              Live Mobile Navbar Preview
            </h3>
            <p className="text-xs text-[var(--text-secondary)]">
              Tap an item below to preview the expanding active pill state ({enabledItems.length} visible)
            </p>
          </div>
          <span className="text-[11px] font-semibold px-2.5 py-1 rounded-full bg-purple-100 dark:bg-purple-950/50 text-[#7047EB]">
            Real-time sync
          </span>
        </div>

        <div className="flex justify-center py-4 bg-[var(--bg-muted)] rounded-2xl border border-[var(--border-main)] px-4">
          <div className="w-full max-w-md h-16 px-2 py-1.5 rounded-full bg-white dark:bg-[#202127] shadow-lg shadow-purple-500/10 border border-black/5 dark:border-white/10 flex items-center justify-between gap-1 overflow-x-auto">
            {enabledItems.length === 0 ? (
              <span className="text-xs text-[var(--text-secondary)] mx-auto">
                No enabled items
              </span>
            ) : (
              enabledItems.map((it) => {
                const isActive = previewActiveKey === it.nav_key;
                return (
                  <button
                    key={it.id}
                    type="button"
                    onClick={() => setPreviewActiveKey(it.nav_key)}
                    className={`flex items-center justify-center gap-1.5 rounded-full transition-all duration-200 cursor-pointer shrink-0 ${
                      isActive
                        ? 'px-4 py-2.5 bg-[#7652F5]/12 dark:bg-[#34343D] text-[#7652F5] dark:text-white'
                        : 'px-3 py-2.5 text-[#8E929B] dark:text-[#9CA3AF] hover:bg-black/5 dark:hover:bg-white/5'
                    }`}
                  >
                    {renderNavIcon(it.icon, 'h-4.5 w-4.5')}
                    {isActive && (
                      <span className="text-xs font-bold whitespace-nowrap">{it.label}</span>
                    )}
                  </button>
                );
              })
            )}
          </div>
        </div>
      </div>

      {/* Drag & Drop Configuration Table */}
      <div className="glass-card rounded-2xl overflow-hidden">
        <div className="px-6 py-4 border-b border-[var(--border-main)] flex items-center justify-between">
          <div>
            <h3 className="text-sm font-semibold text-[var(--text-primary)]">
              Navigation Items ({items.length})
            </h3>
            <p className="text-xs text-[var(--text-secondary)]">
              Drag rows using the handle to reorder, then click &ldquo;Publish Order&rdquo;
            </p>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-[var(--border-main)] bg-[var(--bg-muted)]/60 text-[11px] font-semibold uppercase tracking-wider text-[var(--text-secondary)]">
                <th className="py-3 px-4 w-10"></th>
                <th className="py-3 px-4">Item</th>
                <th className="py-3 px-4">Key</th>
                <th className="py-3 px-4">Destination</th>
                <th className="py-3 px-4">Status</th>
                <th className="py-3 px-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[var(--border-main)]">
              {items.map((item, idx) => (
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
                  <td className="py-3.5 px-4">
                    <div className="flex items-center gap-3">
                      <div className="h-9 w-9 rounded-xl bg-purple-100 dark:bg-purple-950/50 text-[#7047EB] flex items-center justify-center shrink-0">
                        {renderNavIcon(item.icon, 'h-4 w-4')}
                      </div>
                      <div>
                        <div className="flex items-center gap-1.5">
                          <span className="text-xs font-semibold text-[var(--text-primary)]">
                            {item.label}
                          </span>
                          {item.is_system && (
                            <span
                              title="System item (protected from deletion)"
                              className="inline-flex items-center gap-0.5 text-[10px] font-semibold px-1.5 py-0.5 rounded bg-slate-200/70 dark:bg-slate-800 text-slate-600 dark:text-slate-300"
                            >
                              <Lock className="h-2.5 w-2.5" />
                              Core
                            </span>
                          )}
                        </div>
                        <span className="text-[11px] text-[var(--text-secondary)]">
                          Order #{idx + 1}
                        </span>
                      </div>
                    </div>
                  </td>
                  <td className="py-3.5 px-4 font-mono text-xs text-[var(--text-secondary)]">
                    {item.nav_key}
                  </td>
                  <td className="py-3.5 px-4 text-xs text-[var(--text-secondary)]">
                    {item.destination}
                  </td>
                  <td className="py-3.5 px-4">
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
                  </td>
                  <td className="py-3.5 px-4 text-right">
                    <div className="inline-flex items-center gap-1">
                      <button
                        type="button"
                        onClick={() => openEditModal(item)}
                        className="p-2 rounded-lg text-[var(--text-secondary)] hover:text-[#7047EB] hover:bg-purple-50 dark:hover:bg-purple-950/40 cursor-pointer"
                        title="Edit item"
                      >
                        <Pencil className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => handleDelete(item)}
                        disabled={item.is_system}
                        className="p-2 rounded-lg text-[var(--text-secondary)] hover:text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-950/40 disabled:opacity-30 disabled:cursor-not-allowed cursor-pointer"
                        title={item.is_system ? 'System item cannot be deleted' : 'Delete item'}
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

      {/* Add / Edit Modal */}
      {modalOpen && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/60 backdrop-blur-xs p-4">
          <div className="w-full max-w-md rounded-2xl bg-[var(--bg-card)] border border-[var(--border-main)] shadow-2xl overflow-hidden">
            <div className="px-6 py-4 border-b border-[var(--border-main)] flex items-center justify-between">
              <h3 className="text-sm font-bold text-[var(--text-primary)]">
                {editingItem ? 'Edit Navigation Item' : 'Add Navigation Item'}
              </h3>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                className="p-1 text-[var(--text-secondary)] hover:text-[var(--text-primary)] cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <form onSubmit={handleSaveForm} className="p-6 space-y-4">
              {formError && (
                <div className="p-3 rounded-xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200 dark:border-rose-800/40 text-rose-700 dark:text-rose-400 text-xs">
                  {formError}
                </div>
              )}

              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                  Navigation Label
                </label>
                <input
                  type="text"
                  value={form.label}
                  onChange={(e) => setForm((f) => ({ ...f, label: e.target.value }))}
                  placeholder="e.g. Groups"
                  className="w-full px-3.5 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                  Unique Navigation Key
                </label>
                <input
                  type="text"
                  value={form.nav_key}
                  disabled={!!editingItem}
                  onChange={(e) => setForm((f) => ({ ...f, nav_key: e.target.value }))}
                  placeholder="e.g. groups"
                  className="w-full px-3.5 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs font-mono text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB] disabled:opacity-60"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                    Icon
                  </label>
                  <select
                    value={form.icon}
                    onChange={(e) => setForm((f) => ({ ...f, icon: e.target.value }))}
                    className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
                  >
                    {ICON_OPTIONS.map((o) => (
                      <option key={o.value} value={o.value}>
                        {o.label}
                      </option>
                    ))}
                  </select>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-[var(--text-primary)] mb-1.5">
                    Destination Screen
                  </label>
                  <select
                    value={form.destination}
                    onChange={(e) => setForm((f) => ({ ...f, destination: e.target.value }))}
                    className="w-full px-3 py-2 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[#7047EB]"
                  >
                    {DEST_OPTIONS.map((o) => (
                      <option key={o.value} value={o.value}>
                        {o.label}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              <label className="flex items-center gap-2.5 text-xs text-[var(--text-primary)] cursor-pointer pt-1">
                <input
                  type="checkbox"
                  checked={form.is_enabled}
                  onChange={(e) => setForm((f) => ({ ...f, is_enabled: e.target.checked }))}
                  className="h-4 w-4 accent-[#7047EB] rounded"
                />
                <span>Enabled and visible in the mobile app</span>
              </label>

              <div className="flex justify-end gap-2 pt-3 border-t border-[var(--border-main)]">
                <button
                  type="button"
                  onClick={() => setModalOpen(false)}
                  className="px-4 py-2 rounded-xl border border-[var(--border-main)] text-xs font-semibold text-[var(--text-secondary)] hover:bg-[var(--bg-muted)] cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={formSaving}
                  className="px-4 py-2 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold cursor-pointer disabled:opacity-60"
                >
                  {formSaving ? 'Saving...' : editingItem ? 'Save Changes' : 'Add & Publish'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
