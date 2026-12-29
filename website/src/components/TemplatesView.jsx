import React, { useState } from 'react';
import { ConfirmButton } from './ConfirmButton';

const COLOR_OPTIONS = [
  { name: 'Gold', hex: '#E3B043' },
  { name: 'Rose', hex: '#C0567B' },
  { name: 'Amber', hex: '#D97724' },
  { name: 'Emerald', hex: '#2E7D5B' },
  { name: 'Royal Blue', hex: '#3B6FD8' },
  { name: 'Violet', hex: '#7C4DFF' },
  { name: 'Teal', hex: '#0F766E' },
  { name: 'Crimson', hex: '#B91C1C' },
];
const CATEGORIES = ['General', 'Celebrations & Halls', 'Community & Madrasah', 'Work & Education', 'Custom'];

export function TemplatesView({
  templates,
  activeTemplate,
  meUser,
  isAdmin,
  onSelectTemplate,
  onUseTemplate,
  onSaveTemplate,
  onDeleteTemplate,
  toast,
}) {
  const [builderOpen, setBuilderOpen] = useState(false);
  const [name, setName] = useState('');
  const [category, setCategory] = useState('Celebrations & Halls');
  const [color, setColor] = useState('#C0567B');
  const [description, setDescription] = useState('');
  const [fields, setFields] = useState([]);
  const [newLabel, setNewLabel] = useState('');
  const [newType, setNewType] = useState('text');
  const [newOpts, setNewOpts] = useState('');
  const [newReq, setNewReq] = useState(false);
  const [busy, setBusy] = useState(false);

  const grouped = {};
  for (const t of templates) {
    const cat = t.category || 'General';
    if (!grouped[cat]) grouped[cat] = [];
    grouped[cat].push(t);
  }

  function openNew(cloneFrom) {
    if (cloneFrom) {
      setName(`${cloneFrom.name} (Copy)`);
      setCategory(cloneFrom.category || 'Custom');
      setColor(cloneFrom.color || '#E3B043');
      setDescription(cloneFrom.description || '');
      setFields((cloneFrom.fields || []).map((f) => ({ ...f })));
    } else {
      setName('');
      setCategory('Celebrations & Halls');
      setColor('#C0567B');
      setDescription('');
      setFields([]);
    }
    setNewLabel('');
    setNewType('text');
    setNewOpts('');
    setNewReq(false);
    setBuilderOpen(true);
  }

  function addField() {
    const lbl = newLabel.trim();
    if (!lbl) return toast('Enter a field label.');
    const id = lbl.toLowerCase().replace(/[^a-z0-9]+/g, '_').slice(0, 30) + '_' + fields.length;
    const f = {
      id,
      label: lbl,
      type: newType,
      required: newReq,
      ...(newType === 'select'
        ? { options: newOpts.split(',').map((s) => s.trim()).filter(Boolean) }
        : {}),
    };
    if (newType === 'select' && (!f.options || !f.options.length)) {
      return toast('Enter comma-separated options for the dropdown.');
    }
    setFields([...fields, f]);
    setNewLabel('');
    setNewOpts('');
    setNewReq(false);
  }

  async function saveTemplate(ev) {
    ev.preventDefault();
    if (!name.trim()) return toast('Enter a template name.');
    setBusy(true);
    try {
      const id =
        name
          .trim()
          .toLowerCase()
          .replace(/[^a-z0-9]+/g, '-')
          .replace(/^-|-$/g, '')
          .slice(0, 32) +
        '-' +
        Date.now().toString(36);
      await onSaveTemplate({
        id,
        name: name.trim(),
        category,
        color,
        description: description.trim(),
        fields,
      });
      setBuilderOpen(false);
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="shell" style={{ padding: 0, gap: 18 }}>
      <div className="bar">
        <h2>Event & Booking Templates</h2>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          {activeTemplate && (
            <button className="btn" type="button" onClick={() => onSelectTemplate(null)}>
              Reset theme
            </button>
          )}
          <button className="btn primary" type="button" onClick={() => openNew(null)}>
            + Create custom template
          </button>
        </div>
      </div>
      <p className="hint">
        Click any template to apply its theme and title to the app (just like Google Forms), or click Book to start a reservation with its custom fields.
      </p>

      {builderOpen && (
        <div className="card" style={{ borderColor: color, borderWidth: 2 }}>
          <div className="bar" style={{ marginBottom: 8 }}>
            <h3>Create Personalized Template</h3>
            <span className="pill" style={{ background: color, color: '#fff', borderColor: color }}>
              Live Theme Preview
            </span>
          </div>
          <form className="form" onSubmit={saveTemplate}>
            <label className="grow">
              Template Name
              <input
                type="text"
                maxLength={60}
                placeholder="e.g. Engagement Ceremony / Seminar"
                value={name}
                onChange={(e) => {
                  const val = e.target.value;
                  setName(val);
                  onSelectTemplate({ id: '__draft__', name: val || 'Untitled Template', description, color });
                }}
              />
            </label>
            <label>
              Category
              <select value={category} onChange={(e) => setCategory(e.target.value)}>
                {CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </label>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 6, flex: '1 1 260px' }}>
              <span style={{ fontSize: 12, fontWeight: 600, color: 'var(--muted)' }}>
                Accent Color ({COLOR_OPTIONS.find((c) => c.hex.toLowerCase() === color.toLowerCase())?.name || 'Custom'})
              </span>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
                {COLOR_OPTIONS.map((c) => {
                  const selected = c.hex.toLowerCase() === color.toLowerCase();
                  return (
                    <button
                      key={c.hex}
                      type="button"
                      title={c.name}
                      aria-label={c.name}
                      onClick={() => {
                        setColor(c.hex);
                        onSelectTemplate({
                          id: '__draft__',
                          name: name || 'Untitled Template',
                          description,
                          color: c.hex,
                        });
                      }}
                      style={{
                        width: 28,
                        height: 28,
                        borderRadius: '50%',
                        background: c.hex,
                        border: selected ? '3px solid var(--ink)' : '2px solid rgba(255,255,255,0.45)',
                        boxShadow: selected ? `0 0 0 2px ${c.hex}` : 'none',
                        cursor: 'pointer',
                        padding: 0,
                      }}
                    />
                  );
                })}
                <label
                  title="Pick any custom color"
                  style={{
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: 6,
                    fontSize: 12,
                    cursor: 'pointer',
                    padding: '4px 8px',
                    borderRadius: 8,
                    border: '1px solid var(--line)',
                    background: 'var(--surface)',
                  }}
                >
                  <input
                    type="color"
                    value={color}
                    onChange={(e) => {
                      const val = e.target.value;
                      setColor(val);
                      onSelectTemplate({
                        id: '__draft__',
                        name: name || 'Untitled Template',
                        description,
                        color: val,
                      });
                    }}
                    style={{
                      width: 22,
                      height: 22,
                      border: 'none',
                      padding: 0,
                      background: 'transparent',
                      cursor: 'pointer',
                    }}
                  />
                  <span>Pick</span>
                </label>
              </div>
            </div>
            <label style={{ flex: '1 1 100%' }}>
              Description
              <input
                type="text"
                maxLength={160}
                placeholder="Short description of when to use this template"
                value={description}
                onChange={(e) => {
                  const val = e.target.value;
                  setDescription(val);
                  onSelectTemplate({ id: '__draft__', name: name || 'Untitled Template', description: val, color });
                }}
              />
            </label>

            <div style={{ flex: '1 1 100%', borderTop: '1px solid var(--line)', paddingTop: 10 }}>
              <strong>Custom Form Fields ({fields.length})</strong>
              {fields.map((f, idx) => (
                <div key={f.id} className="item">
                  <span className="grow">
                    <strong>{f.label}</strong> · {f.type}
                    {f.required ? ' · required' : ''}
                    {f.options ? ` (${f.options.join(', ')})` : ''}
                  </span>
                  <button
                    className="btn small danger"
                    type="button"
                    onClick={() => setFields(fields.filter((_, i) => i !== idx))}
                  >
                    Remove
                  </button>
                </div>
              ))}
              <div className="form" style={{ marginTop: 8 }}>
                <label className="grow">
                  Field label
                  <input
                    type="text"
                    placeholder="e.g. Catering style / Guest VIPs"
                    value={newLabel}
                    onChange={(e) => setNewLabel(e.target.value)}
                  />
                </label>
                <label>
                  Type
                  <select value={newType} onChange={(e) => setNewType(e.target.value)}>
                    <option value="text">Text</option>
                    <option value="number">Number</option>
                    <option value="select">Dropdown</option>
                    <option value="checkbox">Checkbox</option>
                  </select>
                </label>
                {newType === 'select' && (
                  <label className="grow">
                    Options (comma separated)
                    <input
                      type="text"
                      placeholder="Veg, Non-Veg, Both"
                      value={newOpts}
                      onChange={(e) => setNewOpts(e.target.value)}
                    />
                  </label>
                )}
                <label className="check" style={{ flex: '0 0 auto' }}>
                  <input
                    type="checkbox"
                    checked={newReq}
                    onChange={(e) => setNewReq(e.target.checked)}
                  />
                  Required
                </label>
                <button className="btn" type="button" onClick={addField}>
                  + Add field
                </button>
              </div>
            </div>

            <div className="actions" style={{ flex: '1 1 100%', marginTop: 8 }}>
              <button className="btn" type="button" onClick={() => setBuilderOpen(false)}>
                Cancel
              </button>
              <button className="btn primary" type="submit" disabled={busy}>
                {busy ? 'Saving…' : 'Save template'}
              </button>
            </div>
          </form>
        </div>
      )}

      <div className="tpl-section">
        <h3>Start a new template</h3>
        <div className="tpl-grid">
          <div
            className="tpl-card"
            onClick={() => openNew(null)}
            style={{
              borderStyle: 'dashed',
              borderWidth: 2,
              borderColor: 'var(--brand)',
              justifyContent: 'center',
              alignItems: 'center',
              minHeight: 168,
            }}
          >
            <div style={{ fontSize: 44, lineHeight: 1, fontWeight: 700, color: 'var(--brand)' }}>+</div>
            <div className="tpl-body" style={{ textAlign: 'center', paddingTop: 6 }}>
              <strong>Create own template</strong>
              <small>Blank form with custom fields & theme color</small>
            </div>
          </div>
        </div>
      </div>

      {Object.entries(grouped).map(([cat, list]) => (
        <div key={cat} className="tpl-section">
          <h3>{cat}</h3>
          <div className="tpl-grid">
            {list.map((t) => {
              const canDel = t.id !== 'blank' && (isAdmin || (t.by && t.by === meUser?.its));
              const isActive = activeTemplate?.id === t.id;
              return (
                <div
                  key={t.id}
                  className="tpl-card"
                  onClick={() => onSelectTemplate(t)}
                  style={
                    isActive
                      ? {
                          borderColor: t.color || 'var(--brand)',
                          borderWidth: 2,
                          boxShadow: `0 0 0 2px ${t.color || 'var(--brand)'}44`,
                        }
                      : undefined
                  }
                >
                  <div className="tpl-preview">
                    <div className="tpl-bar" style={{ background: t.color || 'var(--brand)' }} />
                    <div className="tpl-lines">
                      <span style={{ width: '75%' }} />
                      <span style={{ width: '55%' }} />
                      <span style={{ width: '88%' }} />
                      {(t.fields || []).length > 0 && <span style={{ width: '40%', opacity: 0.6 }} />}
                    </div>
                  </div>
                  <div className="tpl-body">
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 6 }}>
                      <strong>{t.name}</strong>
                      {isActive && (
                        <span
                          className="pill"
                          style={{
                            fontSize: 10,
                            padding: '2px 7px',
                            background: t.color || 'var(--brand)',
                            color: '#fff',
                            borderColor: 'transparent',
                          }}
                        >
                          Active
                        </span>
                      )}
                    </div>
                    <small>{t.description || `${(t.fields || []).length} custom fields`}</small>
                  </div>
                  <div className="tpl-foot" onClick={(e) => e.stopPropagation()}>
                    <button
                      className="btn small primary"
                      type="button"
                      onClick={() => onUseTemplate(t)}
                    >
                      Book
                    </button>
                    <button
                      className="btn small"
                      type="button"
                      onClick={() => openNew(t)}
                      title="Personalize a copy of this template"
                    >
                      Customize
                    </button>
                    {canDel && (
                      <ConfirmButton
                        label="Delete"
                        onConfirm={() => onDeleteTemplate(t.id)}
                      />
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      ))}
    </section>
  );
}
