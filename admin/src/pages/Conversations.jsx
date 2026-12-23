import React, { useState, useEffect, useCallback, useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  MessagesSquare,
  MessageSquare,
  Users,
  Activity,
  RefreshCw,
  Download,
  Lock,
  ExternalLink,
  Clock,
} from 'lucide-react';
import api from '../services/api';
import Avatar from '../components/Avatar';
import StatusBadge from '../components/StatusBadge';
import StatCard from '../components/StatCard';
import { PageHeader, SearchBar, FilterSelect } from '../components/PageHeader';
import { LoadingSkeleton, EmptyState, ErrorState } from '../components/StateFeedback';

export default function Conversations() {
  const navigate = useNavigate();
  const [conversations, setConversations] = useState([]);
  const [selectedId, setSelectedId] = useState(null);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);
  const [search, setSearch] = useState('');
  const [typeFilter, setTypeFilter] = useState('');

  const fetchConversations = useCallback(async (isManual = false) => {
    if (isManual) setRefreshing(true);
    try {
      const res = await api.get('/admin/conversations', {
        params: {
          search: search || undefined,
          type: typeFilter || undefined,
        },
      });
      const payload = res?.data?.data || res?.data;
      const list = payload?.conversations || [];
      setConversations(list);
      setSelectedId((prev) => (prev && list.some((c) => c.id === prev) ? prev : list[0]?.id || null));
      setError(null);
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Failed to load conversations.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, [search, typeFilter]);

  useEffect(() => {
    fetchConversations(false);
  }, [fetchConversations]);

  const stats = useMemo(() => {
    const todayStr = new Date().toDateString();
    let direct = 0;
    let group = 0;
    let activeToday = 0;
    for (const c of conversations) {
      if (c.conversation_type === 'GROUP') group++;
      else direct++;
      const lastAt = c.last_message_at || c.updated_at;
      if (lastAt && new Date(lastAt).toDateString() === todayStr) activeToday++;
    }
    return { total: conversations.length, direct, group, activeToday };
  }, [conversations]);

  const selected = useMemo(
    () => conversations.find((c) => c.id === selectedId) || null,
    [conversations, selectedId]
  );

  const exportCsv = () => {
    const rows = [
      ['ID', 'Type', 'Name', 'Members', 'Messages', 'Last Activity', 'Created At'],
      ...conversations.map((c) => [
        c.id,
        c.conversation_type,
        `"${(c.name || '').replace(/"/g, '""')}"`,
        c.member_count ?? 0,
        c.message_count ?? 0,
        c.last_message_at || c.updated_at || '',
        c.created_at || '',
      ]),
    ];
    const blob = new Blob([rows.map((r) => r.join(',')).join('\n')], {
      type: 'text/csv;charset=utf-8;',
    });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `chattrix-conversations-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  const getTitle = (conv) => {
    if (conv.conversation_type === 'GROUP') return conv.name || `Group #${conv.id}`;
    const names = (conv.participants || []).map((p) => p.full_name || p.username || p.email);
    return names.length > 0 ? names.join(' & ') : `Conversation #${conv.id}`;
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Conversations"
        subtitle="Monitor conversation metadata across Chattrix with privacy-safe defaults."
        icon={MessagesSquare}
        actions={
          <>
            <button
              type="button"
              onClick={() => fetchConversations(true)}
              disabled={refreshing}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[#8050F5] hover:bg-[#6C3CE9] text-white transition-colors disabled:opacity-60 cursor-pointer"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${refreshing ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            <button
              type="button"
              onClick={exportCsv}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[var(--bg-card)] border border-[var(--border-main)] hover:bg-[var(--bg-hover)] text-[var(--text-primary)] transition-colors cursor-pointer"
            >
              <Download className="h-3.5 w-3.5" />
              Export CSV
            </button>
          </>
        }
      />

      {/* 4 Live KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Total Conversations"
          value={stats.total}
          subtitle="Direct & group chats"
          icon={MessagesSquare}
          color="purple"
        />
        <StatCard
          title="Direct Chats"
          value={stats.direct}
          subtitle="1-on-1 conversations"
          icon={MessageSquare}
          color="indigo"
        />
        <StatCard
          title="Group Chats"
          value={stats.group}
          subtitle="Multi-member groups"
          icon={Users}
          color="emerald"
        />
        <StatCard
          title="Active Today"
          value={stats.activeToday}
          subtitle="Messages sent today"
          icon={Activity}
          color="amber"
        />
      </div>

      {/* Search & Filter */}
      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-4 flex flex-col md:flex-row md:items-center justify-between gap-3">
        <SearchBar
          value={search}
          onChange={setSearch}
          placeholder="Search by participant name, email, or conversation ID..."
          className="w-full md:w-96"
        />
        <FilterSelect
          label="Type"
          value={typeFilter}
          onChange={setTypeFilter}
          options={[
            { label: 'All Types', value: '' },
            { label: 'Direct Chats', value: 'DIRECT' },
            { label: 'Group Chats', value: 'GROUP' },
          ]}
        />
      </div>

      {/* Two-Column Conversation Management Layout */}
      {loading ? (
        <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-4">
          <LoadingSkeleton rows={6} columns={4} />
        </div>
      ) : error ? (
        <ErrorState message={error} onRetry={() => fetchConversations(true)} />
      ) : conversations.length === 0 ? (
        <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl">
          <EmptyState
            icon={MessagesSquare}
            title="No conversations found"
            description="No conversations match your current search or filter."
          />
        </div>
      ) : (
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-start">
          {/* Left: Conversation List */}
          <div className="lg:col-span-5 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl overflow-hidden">
            <div className="px-4 py-3 border-b border-[var(--border-main)] text-xs font-semibold text-[var(--text-muted)]">
              {conversations.length} Conversation{conversations.length === 1 ? '' : 's'}
            </div>
            <div className="divide-y divide-[var(--border-light)] max-h-[560px] overflow-y-auto">
              {conversations.map((c) => {
                const active = c.id === selectedId;
                const firstParticipant = c.participants?.[0];
                return (
                  <button
                    key={c.id}
                    type="button"
                    onClick={() => setSelectedId(c.id)}
                    className={`w-full text-left px-4 py-3.5 flex items-center gap-3 transition-colors cursor-pointer ${
                      active
                        ? 'bg-[var(--brand-light)] border-l-4 border-[#7047EB]'
                        : 'hover:bg-[var(--bg-hover)]'
                    }`}
                  >
                    <Avatar
                      src={c.conversation_type === 'GROUP' ? c.group_image : firstParticipant?.profile_image}
                      name={getTitle(c)}
                      size="md"
                    />
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center justify-between gap-2">
                        <p className="text-xs font-bold text-[var(--text-primary)] truncate">
                          {getTitle(c)}
                        </p>
                        <span className="shrink-0 text-[10px] font-semibold px-2 py-0.5 rounded-full bg-[var(--bg-muted)] text-[var(--text-secondary)]">
                          {c.conversation_type}
                        </span>
                      </div>
                      <p className="text-[11px] text-[var(--text-muted)] mt-0.5">
                        {c.message_count ?? 0} messages • {c.member_count ?? 0} members
                      </p>
                    </div>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Right: Conversation Metadata & Participants */}
          <div className="lg:col-span-7 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-6 space-y-5">
            {selected && (
              <>
                <div className="flex items-start justify-between gap-3 border-b border-[var(--border-light)] pb-4">
                  <div>
                    <h2 className="text-lg font-bold text-[var(--text-primary)]">
                      {getTitle(selected)}
                    </h2>
                    <p className="text-xs text-[var(--text-muted)] mt-0.5">
                      Conversation ID: #{selected.id} • {selected.conversation_type}
                    </p>
                  </div>
                  <StatusBadge status="ACTIVE" />
                </div>

                {/* Privacy Notice */}
                <div className="p-3.5 rounded-xl bg-[var(--brand-light)] border border-[var(--brand-border)] flex items-start gap-2.5 text-xs text-[var(--text-primary)]">
                  <Lock className="h-4 w-4 shrink-0 text-[var(--brand-primary)] mt-0.5" />
                  <p>
                    <strong>Privacy Protected:</strong> Private message contents are hidden by default. Only conversation metadata and participant details are displayed here.
                  </p>
                </div>

                {/* Metadata Grid */}
                <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 text-xs">
                  <div className="rounded-xl bg-[var(--bg-muted)] p-3">
                    <p className="text-[var(--text-muted)]">Messages</p>
                    <p className="text-lg font-bold text-[var(--text-primary)] mt-0.5 tabular-nums">
                      {selected.message_count ?? 0}
                    </p>
                  </div>
                  <div className="rounded-xl bg-[var(--bg-muted)] p-3">
                    <p className="text-[var(--text-muted)]">Members</p>
                    <p className="text-lg font-bold text-[var(--text-primary)] mt-0.5 tabular-nums">
                      {selected.member_count ?? 0}
                    </p>
                  </div>
                  <div className="rounded-xl bg-[var(--bg-muted)] p-3 col-span-2">
                    <p className="text-[var(--text-muted)] inline-flex items-center gap-1">
                      <Clock className="h-3 w-3" /> Last Activity
                    </p>
                    <p className="text-xs font-bold text-[var(--text-primary)] mt-1">
                      {selected.last_message_at
                        ? new Date(selected.last_message_at).toLocaleString()
                        : 'No messages yet'}
                    </p>
                  </div>
                </div>

                {/* Participants */}
                <div>
                  <h3 className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)] mb-3">
                    Participants ({selected.participants?.length || 0})
                  </h3>
                  <div className="divide-y divide-[var(--border-light)] border border-[var(--border-main)] rounded-xl overflow-hidden">
                    {(selected.participants || []).map((p) => (
                      <div
                        key={p.user_id}
                        className="px-4 py-3 flex items-center justify-between gap-3 bg-[var(--bg-card)] hover:bg-[var(--bg-hover)]"
                      >
                        <div className="flex items-center gap-3 min-w-0">
                          <Avatar
                            src={p.profile_image}
                            name={p.full_name || p.email}
                            email={p.email}
                            size="sm"
                          />
                          <div className="min-w-0">
                            <p className="text-xs font-semibold text-[var(--text-primary)] truncate">
                              {p.full_name || p.username || 'User'}
                            </p>
                            <p className="text-[11px] text-[var(--text-muted)] truncate">{p.email}</p>
                          </div>
                        </div>
                        <button
                          type="button"
                          onClick={() => navigate(`/users/${p.user_id}`)}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-[11px] font-semibold text-[var(--brand-primary)] bg-[var(--brand-light)] hover:opacity-90 cursor-pointer shrink-0"
                        >
                          View Profile <ExternalLink className="h-3 w-3" />
                        </button>
                      </div>
                    ))}
                  </div>
                </div>
              </>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
