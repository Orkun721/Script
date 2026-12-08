import { useEffect, useMemo, useState } from 'react';
import { Check, Crosshair, MapPin, Move, Navigation, Plus, Save, Store, Trash2 } from 'lucide-react';
import { Badge, Button, Empty, Field, Input, ItemImage, Panel, cx } from '../components/ui';
import { Icon } from '../components/Icon';
import { fetchNui } from '../lib/nui';
import { money, t, useUI } from '../lib/store';
import type { AdminBusiness, CreatorData, Vec3 } from '../lib/types';

type Tab = 'general' | 'menu' | 'stations';

interface Draft {
  id?: number;
  name: string;
  label: string;
  job: string;
  preset: string;
  menu: string[];
  blip: { enabled: boolean; sprite: number; color: number; scale: number; coords?: Vec3 };
}

function toDraft(b?: AdminBusiness, data?: CreatorData): Draft {
  if (!b) {
    const preset = data?.presets.find((p) => p.id === 'burger') ?? data?.presets[0];
    return {
      name: '',
      label: '',
      job: data?.jobs[0]?.name ?? '',
      preset: preset?.id ?? 'custom',
      menu: preset ? [...preset.recipes] : [],
      blip: { enabled: true, sprite: preset?.blip.sprite ?? 106, color: preset?.blip.color ?? 47, scale: 0.8 },
    };
  }
  return {
    id: b.id,
    name: b.name,
    label: b.label,
    job: b.job,
    preset: b.preset,
    menu: Array.isArray(b.menu) ? [...b.menu] : [],
    blip: {
      enabled: !!b.blip?.enabled,
      sprite: b.blip?.sprite ?? 106,
      color: b.blip?.color ?? 47,
      scale: b.blip?.scale ?? 0.8,
      coords: b.blip?.coords,
    },
  };
}

async function action(name: string, payload: unknown) {
  const res = await fetchNui<{ ok: boolean; id?: number; data?: CreatorData }>('creator:action', { action: name, payload });
  if (res?.data) {
    const current = useUI.getState().data as CreatorData;
    useUI.getState().update({ ...res.data, selectedId: current?.selectedId });
  }
  return res;
}

function fmt(v?: Vec3) {
  if (!v) return '—';
  return `${v.x.toFixed(1)}, ${v.y.toFixed(1)}, ${v.z.toFixed(1)}`;
}

export default function Creator() {
  const data = useUI((s) => s.data) as CreatorData;
  const [selectedId, setSelectedId] = useState<number | 'new' | null>(data.selectedId ?? data.businesses[0]?.id ?? null);
  const selected = typeof selectedId === 'number' ? data.businesses.find((b) => b.id === selectedId) : undefined;
  const [draft, setDraft] = useState<Draft>(() => toDraft(selected, data));
  const [tab, setTab] = useState<Tab>('general');
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [balance, setBalance] = useState('');

  useEffect(() => {
    setDraft(toDraft(selectedId === 'new' ? undefined : selected, data));
    setConfirmDelete(false);
    setBalance('');
    if (typeof selectedId === 'number') fetchNui('creator:select', { id: selectedId });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [selectedId]);

  const recipesByCategory = useMemo(() => {
    const groups: Record<string, CreatorData['recipes']> = {};
    for (const r of data.recipes) (groups[r.category] ??= []).push(r);
    return groups;
  }, [data.recipes]);

  const stationLabel = (type: string) => data.stationTypes.find((s) => s.id === type);

  const save = async () => {
    const res = await action('saveBusiness', draft);
    if (res?.ok && res.id) {
      setSelectedId(res.id);
      useUI.setState((s) => ({ data: { ...s.data, selectedId: res.id } }));
    }
  };

  const applyPreset = (id: string) => {
    const p = data.presets.find((x) => x.id === id);
    if (!p) return;
    setDraft((d) => ({ ...d, preset: id, menu: [...p.recipes], blip: { ...d.blip, sprite: p.blip.sprite, color: p.blip.color } }));
  };

  const toggleRecipe = (id: string) =>
    setDraft((d) => ({ ...d, menu: d.menu.includes(id) ? d.menu.filter((x) => x !== id) : [...d.menu, id] }));

  const place = (type: string, stationId?: number) => {
    if (!selected) return;
    useUI.getState().close();
    fetchNui('creator:place', { businessId: selected.id, type, stationId });
  };

  const teleport = (coords?: Vec3) => {
    if (!coords) return;
    useUI.getState().close();
    fetchNui('creator:teleport', { coords });
  };

  const useMyCoords = async () => {
    const c = await fetchNui<Vec3>('creator:myCoords');
    if (c) setDraft((d) => ({ ...d, blip: { ...d.blip, coords: c } }));
  };

  const isNew = selectedId === 'new';
  const canEdit = isNew || !!selected;

  return (
    <Panel title={t('ui_creator')} subtitle={t('ui_admin')} icon="store" className="h-[760px] w-[1240px]">
      {/* İşletme listesi */}
      <aside className="flex w-[280px] shrink-0 flex-col border-r border-white/[0.05]">
        <div className="p-4">
          <Button className="w-full" onClick={() => setSelectedId('new')}>
            <Plus size={16} /> {t('ui_new_business')}
          </Button>
        </div>
        <div className="scroll-area flex-1 space-y-1 overflow-y-auto px-3 pb-4">
          {data.businesses.length === 0 && <Empty icon="store" text={t('ui_no_businesses')} />}
          {data.businesses.map((b) => (
            <button
              key={b.id}
              onClick={() => setSelectedId(b.id)}
              className={cx(
                'flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left transition',
                selectedId === b.id ? 'bg-accent-soft' : 'hover:bg-white/[0.04]',
              )}
            >
              <div className={cx('grid h-9 w-9 place-items-center rounded-lg', selectedId === b.id ? 'bg-accent text-ink-950' : 'bg-white/[0.05] text-muted')}>
                <Store size={17} />
              </div>
              <div className="min-w-0 flex-1">
                <div className={cx('truncate text-sm font-medium', selectedId === b.id ? 'text-accent' : 'text-cream')}>{b.label}</div>
                <div className="truncate text-xs text-muted">
                  {b.job} · {t('ui_station_count', b.stations.length)}
                </div>
              </div>
            </button>
          ))}
          {isNew && (
            <div className="flex items-center gap-3 rounded-xl bg-accent-soft px-3 py-2.5">
              <div className="grid h-9 w-9 place-items-center rounded-lg bg-accent text-ink-950">
                <Plus size={17} />
              </div>
              <div className="text-sm font-medium text-accent">{draft.label || t('ui_new_business')}</div>
            </div>
          )}
        </div>
      </aside>

      {/* Detay */}
      {!canEdit ? (
        <div className="flex-1">
          <Empty icon="mouse-pointer-click" text={t('ui_select_business')} />
        </div>
      ) : (
        <section className="flex min-w-0 flex-1 flex-col">
          <div className="flex items-center gap-2 border-b border-white/[0.05] px-6 py-3">
            {(['general', 'menu', 'stations'] as Tab[]).map((tb) => (
              <button
                key={tb}
                disabled={tb === 'stations' && isNew}
                onClick={() => setTab(tb)}
                className={cx(
                  'rounded-xl px-4 py-2 text-sm font-medium transition disabled:opacity-30',
                  tab === tb ? 'bg-white/[0.08] text-cream' : 'text-muted hover:text-cream',
                )}
              >
                {t(`ui_tab_${tb}`)}
                {tb === 'menu' && <span className="ml-2 text-xs text-accent">{draft.menu.length}</span>}
                {tb === 'stations' && selected && <span className="ml-2 text-xs text-accent">{selected.stations.length}</span>}
              </button>
            ))}
            <div className="flex-1" />
            {selected && (
              <Button variant="ghost" className="px-3 py-2 text-xs" onClick={() => teleport(selected.blip?.coords ?? selected.stations[0]?.coords)}>
                <Navigation size={14} /> {t('ui_teleport')}
              </Button>
            )}
            {tab !== 'stations' && (
              <Button className="px-4 py-2" onClick={save} disabled={!draft.name || !draft.label || !draft.job}>
                <Save size={15} /> {t('ui_save')}
              </Button>
            )}
          </div>

          <div key={tab} className="scroll-area flex-1 overflow-y-auto p-6 animate-fade">
            {tab === 'general' && (
              <div className="grid grid-cols-2 gap-6">
                <div className="space-y-4">
                  <Field label={t('ui_business_label')}>
                    <Input value={draft.label} onChange={(e) => setDraft({ ...draft, label: e.target.value })} placeholder="Burger Shot" />
                  </Field>
                  <Field label={t('ui_business_name')} hint={t('ui_business_name_hint')}>
                    <Input
                      value={draft.name}
                      onChange={(e) => setDraft({ ...draft, name: e.target.value.toLowerCase().replace(/[^a-z0-9_-]/g, '') })}
                      placeholder="burgershot"
                    />
                  </Field>
                  <Field label={t('ui_job')} hint={t('ui_job_hint')}>
                    <select
                      value={draft.job}
                      onChange={(e) => setDraft({ ...draft, job: e.target.value })}
                      className="w-full rounded-xl border border-white/[0.06] bg-ink-800 px-3.5 py-2.5 text-sm text-cream outline-none focus:border-accent/60"
                    >
                      {data.jobs.map((j) => (
                        <option key={j.name} value={j.name}>
                          {j.label} ({j.name})
                        </option>
                      ))}
                    </select>
                  </Field>
                  <Field label={t('ui_preset')}>
                    <div className="grid grid-cols-2 gap-2">
                      {data.presets.map((p) => (
                        <button
                          key={p.id}
                          onClick={() => applyPreset(p.id)}
                          className={cx(
                            'flex items-center justify-between rounded-xl border px-3 py-2.5 text-left text-sm transition',
                            draft.preset === p.id ? 'border-accent/60 bg-accent-soft text-accent' : 'border-white/[0.06] text-cream hover:bg-white/[0.04]',
                          )}
                        >
                          {p.label}
                          <span className="text-xs opacity-60">{p.recipes.length}</span>
                        </button>
                      ))}
                    </div>
                  </Field>
                </div>

                <div className="space-y-4">
                  <div className="rounded-2xl border border-white/[0.05] bg-white/[0.02] p-5">
                    <div className="mb-4 flex items-center justify-between">
                      <h3 className="flex items-center gap-2 text-sm font-semibold text-cream">
                        <MapPin size={16} className="text-accent" /> {t('ui_blip')}
                      </h3>
                      <button
                        onClick={() => setDraft({ ...draft, blip: { ...draft.blip, enabled: !draft.blip.enabled } })}
                        className={cx('relative h-6 w-11 rounded-full transition', draft.blip.enabled ? 'bg-accent' : 'bg-white/[0.1]')}
                      >
                        <span className={cx('absolute top-1 h-4 w-4 rounded-full bg-white transition-all', draft.blip.enabled ? 'left-6' : 'left-1')} />
                      </button>
                    </div>
                    <div className={cx('grid grid-cols-3 gap-3', !draft.blip.enabled && 'pointer-events-none opacity-40')}>
                      <Field label={t('ui_sprite')}>
                        <Input type="number" value={draft.blip.sprite} onChange={(e) => setDraft({ ...draft, blip: { ...draft.blip, sprite: Number(e.target.value) } })} />
                      </Field>
                      <Field label={t('ui_color')}>
                        <Input type="number" value={draft.blip.color} onChange={(e) => setDraft({ ...draft, blip: { ...draft.blip, color: Number(e.target.value) } })} />
                      </Field>
                      <Field label={t('ui_scale')}>
                        <Input
                          type="number"
                          step={0.1}
                          value={draft.blip.scale}
                          onChange={(e) => setDraft({ ...draft, blip: { ...draft.blip, scale: Number(e.target.value) } })}
                        />
                      </Field>
                      <div className="col-span-3 flex items-center gap-3 rounded-xl bg-white/[0.03] px-3 py-2.5">
                        <span className="flex-1 text-xs text-muted">
                          {t('ui_blip_location')}: <span className="tabular-nums text-cream">{draft.blip.coords ? fmt(draft.blip.coords) : t('ui_first_station')}</span>
                        </span>
                        <Button variant="soft" className="px-3 py-1.5 text-xs" onClick={useMyCoords}>
                          <Crosshair size={13} /> {t('ui_use_my_location')}
                        </Button>
                      </div>
                    </div>
                  </div>

                  {selected && (
                    <div className="rounded-2xl border border-white/[0.05] bg-white/[0.02] p-5">
                      <h3 className="mb-3 text-sm font-semibold text-cream">{t('ui_business_balance')}</h3>
                      <div className="mb-3 text-2xl font-semibold tabular-nums text-accent">{money(selected.balance)}</div>
                      <div className="flex gap-2">
                        <Input type="number" min={0} value={balance} onChange={(e) => setBalance(e.target.value)} placeholder={t('ui_new_balance')} />
                        <Button
                          variant="soft"
                          disabled={balance === ''}
                          onClick={async () => {
                            await action('setBalance', { id: selected.id, balance: Number(balance) });
                            setBalance('');
                          }}
                        >
                          {t('ui_set')}
                        </Button>
                      </div>
                    </div>
                  )}

                  {selected && (
                    <div className="rounded-2xl border border-danger/20 bg-danger/[0.04] p-5">
                      <h3 className="mb-1 text-sm font-semibold text-danger">{t('ui_danger_zone')}</h3>
                      <p className="mb-3 text-xs text-muted">{t('ui_delete_business_hint')}</p>
                      {confirmDelete ? (
                        <div className="flex gap-2">
                          <Button
                            variant="danger"
                            className="flex-1"
                            onClick={async () => {
                              const res = await action('deleteBusiness', { id: selected.id });
                              if (res?.ok) setSelectedId(null);
                            }}
                          >
                            <Check size={15} /> {t('ui_confirm_delete')}
                          </Button>
                          <Button variant="ghost" onClick={() => setConfirmDelete(false)}>
                            {t('ui_cancel')}
                          </Button>
                        </div>
                      ) : (
                        <Button variant="danger" className="w-full" onClick={() => setConfirmDelete(true)}>
                          <Trash2 size={15} /> {t('ui_delete_business')}
                        </Button>
                      )}
                    </div>
                  )}
                </div>
              </div>
            )}

            {tab === 'menu' && (
              <div className="space-y-6">
                <p className="text-sm text-muted">{t('ui_menu_hint')}</p>
                {data.categories
                  .filter((c) => recipesByCategory[c.id])
                  .map((c) => (
                    <div key={c.id}>
                      <div className="mb-2 flex items-center gap-2 text-xs font-semibold uppercase tracking-[0.16em] text-muted">
                        <Icon name={c.icon} size={14} /> {c.label}
                      </div>
                      <div className="grid grid-cols-4 gap-2">
                        {recipesByCategory[c.id].map((r) => {
                          const on = draft.menu.includes(r.id);
                          return (
                            <button
                              key={r.id}
                              onClick={() => toggleRecipe(r.id)}
                              className={cx(
                                'flex items-center gap-2.5 rounded-xl border p-2 pr-3 text-left transition',
                                on ? 'border-accent/60 bg-accent-soft' : 'border-white/[0.05] bg-white/[0.02] hover:bg-white/[0.04]',
                              )}
                            >
                              <ItemImage item={r.item} className="h-9 w-9" />
                              <div className="min-w-0 flex-1">
                                <div className={cx('truncate text-sm', on ? 'text-accent' : 'text-cream')}>{r.label}</div>
                                <div className="truncate text-[11px] text-muted">{stationLabel(r.station)?.label ?? r.station}</div>
                              </div>
                              <div className={cx('grid h-5 w-5 place-items-center rounded-md', on ? 'bg-accent text-ink-950' : 'bg-white/[0.06]')}>
                                {on && <Check size={13} strokeWidth={3} />}
                              </div>
                            </button>
                          );
                        })}
                      </div>
                    </div>
                  ))}
              </div>
            )}

            {tab === 'stations' && selected && (
              <div className="grid grid-cols-5 gap-6">
                <div className="col-span-3">
                  <h3 className="mb-3 text-sm font-semibold text-cream">{t('ui_placed_stations')}</h3>
                  {selected.stations.length === 0 ? (
                    <Empty icon="map-pin-off" text={t('ui_no_stations')} />
                  ) : (
                    <ul className="space-y-1.5">
                      {selected.stations.map((s) => {
                        const st = stationLabel(s.type);
                        return (
                          <li key={s.id} className="flex items-center gap-3 rounded-xl bg-white/[0.025] px-3 py-2.5">
                            <div className="grid h-9 w-9 place-items-center rounded-lg bg-accent-soft text-accent">
                              <Icon name={st?.icon ?? 'box'} size={17} />
                            </div>
                            <div className="min-w-0 flex-1">
                              <div className="text-sm font-medium text-cream">
                                {st?.label ?? s.type} <span className="text-xs text-muted">#{s.id}</span>
                              </div>
                              <div className="truncate text-xs tabular-nums text-muted">{fmt(s.coords)}</div>
                            </div>
                            <button title={t('ui_teleport')} onClick={() => teleport(s.coords)} className="grid h-8 w-8 place-items-center rounded-lg text-muted hover:bg-white/[0.06] hover:text-cream">
                              <Navigation size={15} />
                            </button>
                            <button title={t('ui_move')} onClick={() => place(s.type, s.id)} className="grid h-8 w-8 place-items-center rounded-lg text-muted hover:bg-white/[0.06] hover:text-cream">
                              <Move size={15} />
                            </button>
                            <button
                              title={t('ui_delete')}
                              onClick={() => action('deleteStation', { businessId: selected.id, stationId: s.id })}
                              className="grid h-8 w-8 place-items-center rounded-lg text-muted hover:bg-danger/15 hover:text-danger"
                            >
                              <Trash2 size={15} />
                            </button>
                          </li>
                        );
                      })}
                    </ul>
                  )}
                </div>
                <div className="col-span-2">
                  <h3 className="mb-1 text-sm font-semibold text-cream">{t('ui_add_station')}</h3>
                  <p className="mb-3 text-xs text-muted">{t('ui_add_station_hint')}</p>
                  <div className="grid grid-cols-2 gap-2">
                    {data.stationTypes.map((st) => {
                      const count = selected.stations.filter((s) => s.type === st.id).length;
                      return (
                        <button
                          key={st.id}
                          onClick={() => place(st.id)}
                          className="group flex items-center gap-2.5 rounded-xl border border-white/[0.05] bg-white/[0.02] p-2.5 text-left transition hover:border-accent/50 hover:bg-accent-soft"
                        >
                          <Icon name={st.icon} size={17} className="text-muted group-hover:text-accent" />
                          <span className="flex-1 truncate text-sm text-cream">{st.label}</span>
                          {count > 0 && <Badge tone="accent">{count}</Badge>}
                        </button>
                      );
                    })}
                  </div>
                </div>
              </div>
            )}
          </div>
        </section>
      )}
    </Panel>
  );
}
