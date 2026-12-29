import React from 'react';

export function HeaderBanner({ meUser, isAdmin, isHead, onSignOut }) {
  const roleLabel = !meUser
    ? 'Not signed in'
    : `${meUser.name ? `${meUser.name} · ` : ''}${
        isAdmin ? 'Admin' : isHead ? `Head · ${meUser.dept}` : `Coordinator${meUser.dept ? ` · ${meUser.dept}` : ''}`
      }`;

  return (
    <header className="top">
      <div className="brand">
        <img className="logo" src="/logo.svg" alt="Madrasah Hamidiyah Marol logo" />
        <div>
          <h1>Madrasah Hamidiyah Meeting Room Booking App</h1>
          <p>Pick a template or free slot to book a room or hall for any event.</p>
        </div>
      </div>
      <span className="role">{roleLabel}</span>
      {meUser && (
        <button className="btn" id="signout" type="button" onClick={onSignOut}>
          Sign out
        </button>
      )}
    </header>
  );
}

export function SectionTabs({ tab, setTab, isAdmin, pendingCount }) {
  const tabs = [
    { id: 'schedule', label: 'Schedule' },
    { id: 'templates', label: 'Templates' },
    { id: 'requests', label: 'My requests' },
    { id: 'approvals', label: 'Approvals', badge: pendingCount },
    ...(isAdmin ? [{ id: 'admin', label: 'Admin' }] : []),
  ];

  return (
    <nav className="tabs" aria-label="Sections">
      {tabs.map((t) => {
        const on = tab === t.id;
        return (
          <button
            key={t.id}
            className={`tab${on ? ' on' : ''}`}
            type="button"
            aria-current={on ? 'page' : 'false'}
            onClick={() => setTab(t.id)}
          >
            {t.label}
            {t.badge > 0 && <span className="badge">{t.badge}</span>}
          </button>
        );
      })}
    </nav>
  );
}
