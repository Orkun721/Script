import { useState, type ButtonHTMLAttributes, type InputHTMLAttributes, type ReactNode } from 'react';
import { Minus, Plus, X } from 'lucide-react';
import { fetchNui } from '../lib/nui';
import { itemImage, useUI } from '../lib/store';
import { Icon } from './Icon';

export function cx(...classes: (string | false | null | undefined)[]) {
  return classes.filter(Boolean).join(' ');
}

export function closeUI() {
  useUI.getState().close();
  fetchNui('close');
}

/** Marka imzası: monogram + yazı. Config.Branding.enabled = false ise hiçbir şey çizmez. */
export function BrandMark({ size = 'md' }: { size?: 'sm' | 'md' }) {
  const branding = useUI((s) => s.branding);
  if (!branding?.enabled || !branding.text) return null;
  const initial = branding.text.trim().charAt(0).toUpperCase();
  const small = size === 'sm';
  return (
    <div className={cx('flex items-center select-none', small ? 'gap-1.5' : 'gap-2')}>
      <div
        className={cx(
          'grid place-items-center rounded-md bg-gradient-to-br from-accent to-accent/60 font-bold text-ink-950',
          small ? 'h-4 w-4 text-[9px]' : 'h-6 w-6 text-xs',
        )}
      >
        {initial}
      </div>
      <span lang="en" className={cx('font-semibold uppercase text-cream/70', small ? 'text-[9px] tracking-[0.22em]' : 'text-[11px] tracking-[0.24em]')}>
        {branding.text}
      </span>
    </div>
  );
}

/** Ana pencere çerçevesi */
export function Panel({
  title,
  subtitle,
  icon,
  children,
  className,
  onClose = closeUI,
  actions,
}: {
  title: string;
  subtitle?: string;
  icon?: string;
  children: ReactNode;
  className?: string;
  onClose?: () => void;
  actions?: ReactNode;
}) {
  return (
    <div className="fixed inset-0 flex items-center justify-center">
      <div
        className={cx(
          'panel-surface relative flex flex-col overflow-hidden rounded-[22px] border border-white/[0.06] animate-rise',
          className ?? 'h-[720px] w-[1180px]',
        )}
      >
        <header className="flex items-center gap-4 border-b border-white/[0.05] px-7 py-5">
          {icon && (
            <div className="grid h-11 w-11 place-items-center rounded-2xl bg-accent-soft text-accent">
              <Icon name={icon} size={22} />
            </div>
          )}
          <div className="min-w-0 flex-1">
            {subtitle && <div className="text-[11px] font-semibold uppercase tracking-[0.18em] text-muted">{subtitle}</div>}
            <h1 className="truncate text-[22px] font-semibold leading-tight text-cream">{title}</h1>
          </div>
          <div className="mr-1 flex items-center rounded-xl border border-white/[0.05] bg-white/[0.025] px-3 py-2 empty:hidden">
            <BrandMark />
          </div>
          {actions}
          <button
            onClick={onClose}
            className="grid h-10 w-10 place-items-center rounded-xl text-muted transition hover:bg-white/[0.06] hover:text-cream"
          >
            <X size={20} />
          </button>
        </header>
        <div className="flex min-h-0 flex-1">{children}</div>
      </div>
    </div>
  );
}

type Variant = 'primary' | 'ghost' | 'danger' | 'soft' | 'success';

export function Button({
  variant = 'primary',
  className,
  children,
  ...props
}: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: Variant }) {
  const styles: Record<Variant, string> = {
    primary: 'bg-accent text-ink-950 hover:brightness-110 shadow-[0_8px_24px_-10px_var(--accent)]',
    ghost: 'bg-white/[0.04] text-cream hover:bg-white/[0.08]',
    soft: 'bg-accent-soft text-accent hover:brightness-125',
    danger: 'bg-danger/15 text-danger hover:bg-danger/25',
    success: 'bg-success text-ink-950 hover:brightness-110',
  };
  return (
    <button
      className={cx(
        'inline-flex items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-sm font-semibold transition active:scale-[0.98] disabled:pointer-events-none disabled:opacity-40',
        styles[variant],
        className,
      )}
      {...props}
    >
      {children}
    </button>
  );
}

export function Stepper({
  value,
  min = 1,
  max = 99,
  onChange,
  size = 'md',
}: {
  value: number;
  min?: number;
  max?: number;
  onChange: (v: number) => void;
  size?: 'sm' | 'md';
}) {
  const btn = size === 'sm' ? 'h-7 w-7' : 'h-9 w-9';
  return (
    <div className="inline-flex items-center gap-1 rounded-xl bg-white/[0.04] p-1">
      <button
        className={cx(btn, 'grid place-items-center rounded-lg text-muted transition hover:bg-white/[0.08] hover:text-cream disabled:opacity-30')}
        disabled={value <= min}
        onClick={() => onChange(Math.max(min, value - 1))}
      >
        <Minus size={15} />
      </button>
      <span className={cx('min-w-[2rem] text-center font-semibold tabular-nums text-cream', size === 'sm' && 'text-sm')}>{value}</span>
      <button
        className={cx(btn, 'grid place-items-center rounded-lg text-muted transition hover:bg-white/[0.08] hover:text-cream disabled:opacity-30')}
        disabled={value >= max}
        onClick={() => onChange(Math.min(max, value + 1))}
      >
        <Plus size={15} />
      </button>
    </div>
  );
}

export function ItemImage({ item, className, fallbackIcon = 'utensils' }: { item: string; className?: string; fallbackIcon?: string }) {
  const [failed, setFailed] = useState(false);
  if (failed) {
    return (
      <div className={cx('grid place-items-center text-muted', className)}>
        <Icon name={fallbackIcon} size={28} />
      </div>
    );
  }
  return <img src={itemImage(item)} onError={() => setFailed(true)} className={cx('object-contain', className)} draggable={false} />;
}

export function Input({ className, ...props }: InputHTMLAttributes<HTMLInputElement>) {
  return (
    <input
      className={cx(
        'w-full rounded-xl border border-white/[0.06] bg-white/[0.03] px-3.5 py-2.5 text-sm text-cream outline-none transition placeholder:text-muted/70 focus:border-accent/60 focus:bg-white/[0.05]',
        className,
      )}
      {...props}
    />
  );
}

export function Field({ label, children, hint }: { label: string; children: ReactNode; hint?: string }) {
  return (
    <label className="block">
      <span className="mb-1.5 block text-xs font-medium text-muted">{label}</span>
      {children}
      {hint && <span className="mt-1 block text-[11px] text-muted/70">{hint}</span>}
    </label>
  );
}

export function Empty({ icon = 'inbox', text }: { icon?: string; text: string }) {
  return (
    <div className="flex h-full flex-col items-center justify-center gap-3 py-10 text-muted">
      <div className="grid h-14 w-14 place-items-center rounded-2xl bg-white/[0.04]">
        <Icon name={icon} size={26} />
      </div>
      <p className="text-sm">{text}</p>
    </div>
  );
}

export function Badge({ children, tone = 'neutral' }: { children: ReactNode; tone?: 'neutral' | 'accent' | 'success' | 'danger' }) {
  const tones = {
    neutral: 'bg-white/[0.06] text-muted',
    accent: 'bg-accent-soft text-accent',
    success: 'bg-success/15 text-success',
    danger: 'bg-danger/15 text-danger',
  };
  return <span className={cx('inline-flex items-center gap-1 rounded-lg px-2 py-0.5 text-[11px] font-semibold', tones[tone])}>{children}</span>;
}

/** Sol kategori çubuğu */
export function CategoryRail({
  categories,
  active,
  onSelect,
  allLabel,
  counts,
}: {
  categories: { id: string; label: string; icon: string }[];
  active: string;
  onSelect: (id: string) => void;
  allLabel: string;
  counts?: Record<string, number>;
}) {
  const list = [{ id: 'all', label: allLabel, icon: 'layout-grid' }, ...categories];
  return (
    <nav className="flex w-[220px] shrink-0 flex-col gap-1 border-r border-white/[0.05] p-4">
      {list.map((c) => {
        const isActive = active === c.id;
        return (
          <button
            key={c.id}
            onClick={() => onSelect(c.id)}
            className={cx(
              'group flex items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-medium transition',
              isActive ? 'bg-accent-soft text-accent' : 'text-muted hover:bg-white/[0.04] hover:text-cream',
            )}
          >
            <Icon name={c.icon} size={18} />
            <span className="flex-1 truncate">{c.label}</span>
            {counts && counts[c.id] !== undefined && (
              <span className={cx('text-xs tabular-nums', isActive ? 'text-accent' : 'text-muted/60')}>{counts[c.id]}</span>
            )}
          </button>
        );
      })}
    </nav>
  );
}
