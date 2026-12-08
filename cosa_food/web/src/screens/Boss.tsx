import { useMemo, useState, type ReactNode } from 'react';
import {
  ArrowDownLeft,
  ArrowUpRight,
  Boxes,
  CircleDollarSign,
  LayoutDashboard,
  Rocket,
  Tags,
  UserMinus,
  UserPlus,
  Users,
  Wallet,
  Warehouse,
} from 'lucide-react';
import { Badge, Button, Empty, Field, Input, ItemImage, Panel, Stepper, cx } from '../components/ui';
import { Icon } from '../components/Icon';
import { fetchNui } from '../lib/nui';
import { money, t, useUI } from '../lib/store';
import type { BossData, Upgrade } from '../lib/types';

type Tab = 'overview' | 'employees' | 'salaries' | 'prices' | 'supply' | 'upgrades' | 'finance';

async function act(action: string, payload: Record<string, unknown> = {}) {
  const res = await fetchNui<{ ok: boolean; data?: BossData }>('boss:action', { action, payload });
  if (res?.data) useUI.getState().update(res.data);
  return res?.ok ?? false;
}

function Section({ title, children, right }: { title: string; children: ReactNode; right?: ReactNode }) {
  return (
    <div className="rounded-2xl border border-white/[0.05] bg-white/[0.02] p-5">
      <div className="mb-4 flex items-center justify-between">
        <h3 className="text-sm font-semibold text-cream">{title}</h3>
        {right}
      </div>
      {children}
    </div>
  );
}

function Stat({ label, value, icon, tone }: { label: string; value: string; icon: ReactNode; tone?: 'accent' | 'success' | 'danger' }) {
  const tones = { accent: 'text-accent bg-accent-soft', success: 'text-success bg-success/15', danger: 'text-danger bg-danger/15' };
  return (
    <div className="rounded-2xl border border-white/[0.05] bg-white/[0.02] p-4">
      <div className={cx('mb-3 grid h-9 w-9 place-items-center rounded-xl', tones[tone ?? 'accent'])}>{icon}</div>
      <div className="text-xs text-muted">{label}</div>
      <div className="mt-0.5 text-2xl font-semibold tabular-nums text-cream">{value}</div>
    </div>
  );
}

function txLabel(type: string) {
  return t(`ui_tx_${type}`);
}

function TxList({ data, limit }: { data: BossData; limit?: number }) {
  const list = limit ? data.transactions.slice(0, limit) : data.transactions;
  if (list.length === 0) return <Empty icon="receipt" text={t('ui_no_transactions')} />;
  return (
    <ul className="divide-y divide-white/[0.04]">
      {list.map((tx, i) => (
        <li key={i} className="flex items-center gap-3 py-2.5">
          <div
            className={cx(
              'grid h-8 w-8 place-items-center rounded-lg',
              tx.amount >= 0 ? 'bg-success/15 text-success' : 'bg-danger/15 text-danger',
            )}
          >
            {tx.amount >= 0 ? <ArrowDownLeft size={15} /> : <ArrowUpRight size={15} />}
          </div>
          <div className="min-w-0 flex-1">
            <div className="text-sm text-cream">{txLabel(tx.type)}</div>
            <div className="truncate text-xs text-muted">
              {[tx.actor, tx.note].filter(Boolean).join(' · ')} · {new Date(tx.time * 1000).toLocaleString('tr-TR', { dateStyle: 'short', timeStyle: 'short' })}
            </div>
          </div>
          <span className={cx('text-sm font-semibold tabular-nums', tx.amount >= 0 ? 'text-success' : 'text-danger')}>
            {tx.amount >= 0 ? '+' : '-'}
            {money(Math.abs(tx.amount))}
          </span>
        </li>
      ))}
    </ul>
  );
}

function WeekChart({ data }: { data: BossData }) {
  const days = useMemo(() => {
    const map = Object.fromEntries(data.daily.map((d) => [d.day, Number(d.total)]));
    const list: { label: string; total: number }[] = [];
    for (let i = 6; i >= 0; i--) {
      const d = new Date();
      d.setDate(d.getDate() - i);
      const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
      list.push({ label: d.toLocaleDateString('tr-TR', { weekday: 'short' }), total: map[key] ?? 0 });
    }
    return list;
  }, [data.daily]);
  const max = Math.max(1, ...days.map((d) => d.total));
  return (
    <div className="flex h-[150px] items-end gap-3">
      {days.map((d, i) => (
        <div key={i} className="group flex flex-1 flex-col items-center gap-2">
          <div className="text-[10px] tabular-nums text-muted opacity-0 transition group-hover:opacity-100">{money(d.total)}</div>
          <div className="flex h-[100px] w-full items-end">
            <div
              className={cx('w-full rounded-lg transition-all', i === 6 ? 'bg-accent' : 'bg-white/[0.12] group-hover:bg-white/[0.2]')}
              style={{ height: `${Math.max(4, (d.total / max) * 100)}%` }}
            />
          </div>
          <div className={cx('text-xs', i === 6 ? 'text-accent' : 'text-muted')}>{d.label}</div>
        </div>
      ))}
    </div>
  );
}

function Overview({ data }: { data: BossData }) {
  return (
    <div className="space-y-4">
      <div className="grid grid-cols-4 gap-3">
        <Stat label={t('ui_balance')} value={money(data.business.balance)} icon={<Wallet size={18} />} />
        <Stat label={t('ui_today')} value={money(data.stats.today)} icon={<CircleDollarSign size={18} />} tone="success" />
        <Stat label={t('ui_this_week')} value={money(data.stats.week)} icon={<ArrowDownLeft size={18} />} tone="success" />
        <Stat label={t('ui_week_expenses')} value={money(data.stats.expenses)} icon={<ArrowUpRight size={18} />} tone="danger" />
      </div>
      <div className="grid grid-cols-5 gap-4">
        <div className="col-span-3">
          <Section title={t('ui_weekly_sales')} right={<Badge>{t('ui_sales_count', data.stats.sales)}</Badge>}>
            <WeekChart data={data} />
          </Section>
        </div>
        <div className="col-span-2">
          <Section title={t('ui_staff')}>
            <div className="space-y-2">
              <div className="flex justify-between text-sm">
                <span className="text-muted">{t('ui_total_staff')}</span>
                <span className="font-semibold text-cream">{data.employees.length}</span>
              </div>
              <div className="flex justify-between text-sm">
                <span className="text-muted">{t('ui_online')}</span>
                <span className="font-semibold text-cream">{data.employees.filter((e) => e.online).length}</span>
              </div>
              <div className="flex justify-between text-sm">
                <span className="text-muted">{t('ui_on_duty')}</span>
                <span className="font-semibold text-success">{data.employees.filter((e) => e.onDuty).length}</span>
              </div>
            </div>
          </Section>
        </div>
      </div>
      <Section title={t('ui_recent_transactions')}>
        <TxList data={data} limit={5} />
      </Section>
    </div>
  );
}

function GradeSelect({ data, value, onChange }: { data: BossData; value: number; onChange: (g: number) => void }) {
  const assignable = data.grades.filter((g) => g.grade < data.me.grade || (data.me.grade === data.me.maxGrade && g.grade <= data.me.grade));
  return (
    <select
      value={value}
      onChange={(e) => onChange(Number(e.target.value))}
      className="rounded-lg border border-white/[0.06] bg-ink-800 px-2.5 py-1.5 text-sm text-cream outline-none focus:border-accent/50"
    >
      {assignable.map((g) => (
        <option key={g.grade} value={g.grade}>
          {g.label}
        </option>
      ))}
    </select>
  );
}

function Employees({ data }: { data: BossData }) {
  const [confirmFire, setConfirmFire] = useState<string | null>(null);
  const [hireGrade, setHireGrade] = useState<number>(data.grades[0]?.grade ?? 0);

  return (
    <div className="space-y-4">
      <Section title={t('ui_employees')} right={<Badge>{data.employees.length}</Badge>}>
        {data.employees.length === 0 ? (
          <Empty icon="users" text={t('ui_no_employees')} />
        ) : (
          <ul className="space-y-1.5">
            {data.employees.map((e) => {
              const manageable = !e.isMe && e.grade < data.me.grade;
              return (
                <li key={e.identifier} className="flex items-center gap-3 rounded-xl bg-white/[0.025] px-3 py-2.5">
                  <div className="relative grid h-9 w-9 place-items-center rounded-full bg-white/[0.06] text-sm font-semibold text-cream">
                    {e.name.trim().charAt(0) || '?'}
                    <span
                      className={cx(
                        'absolute -bottom-0.5 -right-0.5 h-3 w-3 rounded-full border-2 border-ink-900',
                        e.onDuty ? 'bg-success' : e.online ? 'bg-accent' : 'bg-ink-600',
                      )}
                    />
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="truncate text-sm font-medium text-cream">
                      {e.name} {e.isMe && <span className="text-xs text-muted">({t('ui_you')})</span>}
                    </div>
                    <div className="text-xs text-muted">{e.onDuty ? t('ui_on_duty') : e.online ? t('ui_online') : t('ui_offline')}</div>
                  </div>
                  {manageable ? (
                    <GradeSelect data={data} value={e.grade} onChange={(g) => act('setGrade', { identifier: e.identifier, grade: g })} />
                  ) : (
                    <Badge tone="accent">{e.gradeLabel}</Badge>
                  )}
                  {manageable &&
                    (confirmFire === e.identifier ? (
                      <Button variant="danger" className="px-3 py-1.5 text-xs" onClick={() => act('fire', { identifier: e.identifier })}>
                        {t('ui_confirm')}
                      </Button>
                    ) : (
                      <button
                        onClick={() => setConfirmFire(e.identifier)}
                        className="grid h-8 w-8 place-items-center rounded-lg text-muted transition hover:bg-danger/15 hover:text-danger"
                        title={t('ui_fire')}
                      >
                        <UserMinus size={16} />
                      </button>
                    ))}
                </li>
              );
            })}
          </ul>
        )}
      </Section>

      <Section title={t('ui_hire')} right={<GradeSelect data={data} value={hireGrade} onChange={setHireGrade} />}>
        {data.nearby.length === 0 ? (
          <p className="text-sm text-muted">{t('ui_no_nearby')}</p>
        ) : (
          <div className="grid grid-cols-2 gap-2">
            {data.nearby.map((p) => (
              <div key={p.id} className="flex items-center gap-3 rounded-xl bg-white/[0.025] px-3 py-2">
                <span className="flex-1 truncate text-sm text-cream">
                  {p.name} <span className="text-xs text-muted">#{p.id}</span>
                </span>
                <Button variant="soft" className="px-3 py-1.5 text-xs" onClick={() => act('hire', { target: p.id, grade: hireGrade })}>
                  <UserPlus size={14} /> {t('ui_hire_short')}
                </Button>
              </div>
            ))}
          </div>
        )}
      </Section>
    </div>
  );
}

function Salaries({ data }: { data: BossData }) {
  const [values, setValues] = useState<Record<number, number>>(() => Object.fromEntries(data.grades.map((g) => [g.grade, g.salary])));
  const [commission, setCommission] = useState(data.business.commission);

  return (
    <div className="space-y-4">
      <Section
        title={t('ui_salaries')}
        right={<Badge tone={data.salary.enabled ? 'success' : 'danger'}>{data.salary.enabled ? t('ui_every_minutes', data.salary.interval) : t('ui_disabled')}</Badge>}
      >
        <p className="mb-4 text-xs text-muted">{t('ui_salary_hint', money(data.salary.max))}</p>
        <ul className="space-y-1.5">
          {data.grades.map((g) => (
            <li key={g.grade} className="flex items-center gap-3 rounded-xl bg-white/[0.025] px-3 py-2">
              <span className="w-8 text-xs tabular-nums text-muted">#{g.grade}</span>
              <span className="flex-1 text-sm text-cream">{g.label}</span>
              <Input
                type="number"
                min={0}
                max={data.salary.max}
                value={values[g.grade] ?? 0}
                onChange={(e) => setValues((v) => ({ ...v, [g.grade]: Number(e.target.value) }))}
                className="w-32 py-1.5 text-right tabular-nums"
              />
              <Button
                variant="soft"
                className="px-3 py-1.5 text-xs"
                disabled={(values[g.grade] ?? 0) === g.salary}
                onClick={() => act('setSalary', { grade: g.grade, amount: values[g.grade] })}
              >
                {t('ui_save')}
              </Button>
            </li>
          ))}
        </ul>
      </Section>

      <Section title={t('ui_commission')}>
        <p className="mb-4 text-xs text-muted">{t('ui_commission_hint')}</p>
        <div className="flex items-center gap-4">
          <input
            type="range"
            min={0}
            max={data.business.maxCommission}
            value={commission}
            onChange={(e) => setCommission(Number(e.target.value))}
            className="range flex-1"
          />
          <span className="w-12 text-right text-lg font-semibold tabular-nums text-cream">%{commission}</span>
          <Button variant="soft" disabled={commission === data.business.commission} onClick={() => act('setCommission', { value: commission })}>
            {t('ui_save')}
          </Button>
        </div>
      </Section>
    </div>
  );
}

function Prices({ data }: { data: BossData }) {
  const [values, setValues] = useState<Record<string, number>>(() => Object.fromEntries(data.prices.map((p) => [p.item, p.price])));
  if (data.prices.length === 0) return <Empty icon="tags" text={t('ui_no_products')} />;
  return (
    <Section title={t('ui_prices')}>
      <ul className="space-y-2">
        {data.prices.map((p) => {
          const v = values[p.item] ?? p.price;
          return (
            <li key={p.item} className="flex items-center gap-4 rounded-xl bg-white/[0.025] px-3 py-2.5">
              <ItemImage item={p.item} className="h-10 w-10" />
              <div className="w-44 min-w-0">
                <div className="truncate text-sm font-medium text-cream">{p.label}</div>
                <div className="text-xs text-muted">
                  {money(p.min)} – {money(p.max)}
                </div>
              </div>
              <input
                type="range"
                min={p.min}
                max={p.max}
                value={v}
                onChange={(e) => setValues((s) => ({ ...s, [p.item]: Number(e.target.value) }))}
                className="range flex-1"
              />
              <span className="w-16 text-right font-semibold tabular-nums text-cream">{money(v)}</span>
              <Button variant="soft" className="px-3 py-1.5 text-xs" disabled={v === p.price} onClick={() => act('setPrice', { item: p.item, price: v })}>
                {t('ui_save')}
              </Button>
            </li>
          );
        })}
      </ul>
    </Section>
  );
}

function Supply({ data }: { data: BossData }) {
  const [qty, setQty] = useState<Record<string, number>>({});
  return (
    <Section
      title={t('ui_supply')}
      right={
        <Button variant="ghost" className="px-3 py-1.5 text-xs" onClick={() => fetchNui('boss:openStock')}>
          <Warehouse size={14} /> {t('ui_open_stock')}
        </Button>
      }
    >
      <p className="mb-4 text-xs text-muted">{t('ui_supply_hint')}</p>
      {data.supplies.length === 0 ? (
        <Empty icon="boxes" text={t('ui_no_supplies')} />
      ) : (
        <div className="grid grid-cols-2 gap-2">
          {data.supplies.map((s) => {
            const q = qty[s.item] ?? 10;
            return (
              <div key={s.item} className="flex items-center gap-3 rounded-xl bg-white/[0.025] p-2.5">
                <div className="grid h-11 w-11 place-items-center rounded-lg bg-black/30">
                  <ItemImage item={s.item} className="h-9 w-9" fallbackIcon="package" />
                </div>
                <div className="min-w-0 flex-1">
                  <div className="truncate text-sm text-cream">{s.label}</div>
                  <div className="text-xs text-muted">{t('ui_unit_price', money(s.price))}</div>
                </div>
                <Stepper size="sm" min={1} max={500} value={q} onChange={(v) => setQty((o) => ({ ...o, [s.item]: v }))} />
                <Button
                  className="w-[86px] px-2 py-1.5 text-xs"
                  disabled={data.business.balance < s.price * q}
                  onClick={() => act('buySupply', { item: s.item, count: q })}
                >
                  {money(s.price * q)}
                </Button>
              </div>
            );
          })}
        </div>
      )}
    </Section>
  );
}

function formatUpgrade(u: Upgrade, value?: number) {
  if (value === undefined || value === null) return '—';
  if (u.format === 'speed') return `-%${Math.round((1 - value) * 100)}`;
  if (u.format === 'multiplier') return `x${value}`;
  return `%${value}`;
}

function Upgrades({ data }: { data: BossData }) {
  return (
    <div className="grid grid-cols-2 gap-3">
      {data.upgrades.map((u) => {
        const maxed = u.level >= u.maxLevel;
        return (
          <div key={u.id} className="flex flex-col rounded-2xl border border-white/[0.05] bg-white/[0.02] p-5">
            <div className="flex items-start gap-3">
              <div className="grid h-11 w-11 place-items-center rounded-xl bg-accent-soft text-accent">
                <Icon name={u.icon} size={20} />
              </div>
              <div className="min-w-0 flex-1">
                <div className="font-semibold text-cream">{u.label}</div>
                <p className="text-xs leading-relaxed text-muted">{u.description}</p>
              </div>
            </div>
            <div className="my-4 flex gap-1.5">
              {Array.from({ length: u.maxLevel }).map((_, i) => (
                <div key={i} className={cx('h-1.5 flex-1 rounded-full', i < u.level ? 'bg-accent' : 'bg-white/[0.08]')} />
              ))}
            </div>
            <div className="mb-4 flex items-center justify-between text-sm">
              <span className="text-muted">
                {t('ui_level')} {u.level}/{u.maxLevel}
              </span>
              <span className="tabular-nums text-cream">
                {formatUpgrade(u, u.current)}
                {!maxed && <span className="text-accent"> → {formatUpgrade(u, u.nextValue)}</span>}
              </span>
            </div>
            <Button
              className="mt-auto w-full"
              variant={maxed ? 'ghost' : 'primary'}
              disabled={maxed || data.business.balance < (u.nextPrice ?? 0)}
              onClick={() => act('buyUpgrade', { id: u.id })}
            >
              {maxed ? t('ui_maxed') : t('ui_buy_for', money(u.nextPrice ?? 0))}
            </Button>
          </div>
        );
      })}
    </div>
  );
}

function Finance({ data }: { data: BossData }) {
  const [amount, setAmount] = useState('');
  const [account, setAccount] = useState<'cash' | 'bank'>('cash');
  const value = Math.floor(Number(amount) || 0);
  const run = async (action: 'deposit' | 'withdraw') => {
    if (value < 1) return;
    if (await act(action, { amount: value, account })) setAmount('');
  };
  return (
    <div className="grid grid-cols-5 gap-4">
      <div className="col-span-2 space-y-4">
        <div className="relative overflow-hidden rounded-2xl bg-accent p-5 text-ink-950">
          <div className="text-xs font-semibold uppercase tracking-[0.16em] opacity-70">{t('ui_business_balance')}</div>
          <div className="mt-1 text-3xl font-bold tabular-nums">{money(data.business.balance)}</div>
          <Wallet size={90} className="absolute -bottom-4 -right-3 opacity-15" />
        </div>
        <Section title={t('ui_transfer')}>
          <div className="space-y-3">
            <Field label={t('ui_amount')}>
              <Input type="number" min={1} value={amount} onChange={(e) => setAmount(e.target.value)} placeholder="0" />
            </Field>
            <div className="grid grid-cols-2 gap-1 rounded-xl bg-white/[0.03] p-1">
              {(['cash', 'bank'] as const).map((a) => (
                <button
                  key={a}
                  onClick={() => setAccount(a)}
                  className={cx('rounded-lg py-2 text-sm font-medium transition', account === a ? 'bg-white/[0.08] text-cream' : 'text-muted')}
                >
                  {t(`ui_${a}`)}
                </button>
              ))}
            </div>
            <div className="grid grid-cols-2 gap-2">
              <Button variant="success" disabled={value < 1} onClick={() => run('deposit')}>
                {t('ui_deposit')}
              </Button>
              <Button variant="ghost" disabled={value < 1 || value > data.business.balance} onClick={() => run('withdraw')}>
                {t('ui_withdraw')}
              </Button>
            </div>
          </div>
        </Section>
      </div>
      <div className="col-span-3">
        <Section title={t('ui_transactions')}>
          <TxList data={data} />
        </Section>
      </div>
    </div>
  );
}

export default function Boss() {
  const data = useUI((s) => s.data) as BossData;
  const [tab, setTab] = useState<Tab>('overview');

  const tabs: { id: Tab; label: string; icon: ReactNode }[] = [
    { id: 'overview', label: t('ui_overview'), icon: <LayoutDashboard size={18} /> },
    { id: 'employees', label: t('ui_employees'), icon: <Users size={18} /> },
    { id: 'salaries', label: t('ui_salaries'), icon: <CircleDollarSign size={18} /> },
    { id: 'prices', label: t('ui_prices'), icon: <Tags size={18} /> },
    { id: 'supply', label: t('ui_supply'), icon: <Boxes size={18} /> },
    { id: 'upgrades', label: t('ui_upgrades'), icon: <Rocket size={18} /> },
    { id: 'finance', label: t('ui_finance'), icon: <Wallet size={18} /> },
  ];

  return (
    <Panel
      title={data.business.label}
      subtitle={t('ui_boss_panel')}
      icon="briefcase"
      actions={
        <div className="mr-2 text-right">
          <div className="text-[11px] uppercase tracking-[0.16em] text-muted">{t('ui_balance')}</div>
          <div className="font-semibold tabular-nums text-accent">{money(data.business.balance)}</div>
        </div>
      }
    >
      <nav className="flex w-[220px] shrink-0 flex-col gap-1 border-r border-white/[0.05] p-4">
        {tabs.map((tb) => (
          <button
            key={tb.id}
            onClick={() => setTab(tb.id)}
            className={cx(
              'flex items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-medium transition',
              tab === tb.id ? 'bg-accent-soft text-accent' : 'text-muted hover:bg-white/[0.04] hover:text-cream',
            )}
          >
            {tb.icon}
            {tb.label}
          </button>
        ))}
      </nav>
      <section key={tab} className="scroll-area min-w-0 flex-1 overflow-y-auto p-6 animate-fade">
        {tab === 'overview' && <Overview data={data} />}
        {tab === 'employees' && <Employees data={data} />}
        {tab === 'salaries' && <Salaries data={data} />}
        {tab === 'prices' && <Prices data={data} />}
        {tab === 'supply' && <Supply data={data} />}
        {tab === 'upgrades' && <Upgrades data={data} />}
        {tab === 'finance' && <Finance data={data} />}
      </section>
    </Panel>
  );
}
