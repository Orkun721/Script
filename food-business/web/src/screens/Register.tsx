import { useMemo, useState } from 'react';
import { RefreshCw, ShoppingBag, Trash2, User } from 'lucide-react';
import { Button, CategoryRail, Empty, ItemImage, Panel, Stepper, cx } from '../components/ui';
import { fetchNui } from '../lib/nui';
import { money, t, useUI } from '../lib/store';
import type { Customer, RegisterData } from '../lib/types';

export default function Register() {
  const data = useUI((s) => s.data) as RegisterData;
  const [category, setCategory] = useState('all');
  const [cart, setCart] = useState<Record<string, number>>({});
  const [customers, setCustomers] = useState<Customer[]>(data.customers);
  const [customer, setCustomer] = useState<number | null>(data.customers[0]?.id ?? null);
  const [loading, setLoading] = useState(false);

  const items = useMemo(() => data.items.filter((i) => category === 'all' || i.category === category), [data.items, category]);
  const byItem = useMemo(() => Object.fromEntries(data.items.map((i) => [i.item, i])), [data.items]);

  const subtotal = Object.entries(cart).reduce((sum, [item, count]) => sum + (byItem[item]?.price ?? 0) * count, 0);
  const fee = Math.floor((subtotal * data.feePercent) / 100);

  const add = (item: string) => setCart((c) => ({ ...c, [item]: Math.min(50, (c[item] ?? 0) + 1) }));
  const setCount = (item: string, v: number) =>
    setCart((c) => {
      const next = { ...c, [item]: v };
      if (v <= 0) delete next[item];
      return next;
    });

  const refresh = async () => {
    const list = await fetchNui<Customer[]>('register:nearby');
    setCustomers(list ?? []);
    if (!list?.find((c) => c.id === customer)) setCustomer(list?.[0]?.id ?? null);
  };

  const send = async () => {
    if (!customer || subtotal <= 0) return;
    setLoading(true);
    const res = await fetchNui<{ ok: boolean }>('register:bill', { target: customer, cart });
    setLoading(false);
    if (res?.ok) setCart({});
  };

  return (
    <Panel title={t('ui_register')} subtitle={data.business.label} icon="calculator">
      <CategoryRail categories={data.categories} active={category} onSelect={setCategory} allLabel={t('ui_all')} />

      <section className="scroll-area grid min-w-0 flex-1 auto-rows-min grid-cols-4 gap-3 overflow-y-auto p-6">
        {items.length === 0 ? (
          <div className="col-span-4">
            <Empty icon="store" text={t('ui_no_products')} />
          </div>
        ) : (
          items.map((i) => (
            <button
              key={i.item}
              onClick={() => add(i.item)}
              className={cx(
                'group relative flex flex-col items-center rounded-2xl border p-3 transition active:scale-[0.97]',
                cart[i.item] ? 'border-accent/60 bg-accent-soft' : 'border-white/[0.05] bg-white/[0.025] hover:bg-white/[0.05]',
              )}
            >
              {cart[i.item] && (
                <span className="absolute right-2.5 top-2.5 grid h-6 min-w-6 place-items-center rounded-full bg-accent px-1.5 text-xs font-bold text-ink-950">
                  {cart[i.item]}
                </span>
              )}
              <ItemImage item={i.item} className="my-2 h-16 w-16 transition group-hover:scale-110" />
              <div className="w-full truncate text-center text-sm font-medium text-cream">{i.label}</div>
              <div className="mt-0.5 font-semibold tabular-nums text-accent">{money(i.price)}</div>
            </button>
          ))
        )}
      </section>

      <aside className="flex w-[350px] shrink-0 flex-col border-l border-white/[0.05] bg-black/20">
        <div className="flex items-center justify-between px-6 pb-3 pt-5">
          <h2 className="flex items-center gap-2 font-semibold text-cream">
            <ShoppingBag size={18} className="text-accent" /> {t('ui_order')}
          </h2>
          {Object.keys(cart).length > 0 && (
            <button onClick={() => setCart({})} className="flex items-center gap-1 text-xs text-muted hover:text-danger">
              <Trash2 size={13} /> {t('ui_clear')}
            </button>
          )}
        </div>

        <div className="scroll-area flex-1 space-y-2 overflow-y-auto px-6">
          {Object.keys(cart).length === 0 ? (
            <Empty icon="shopping-basket" text={t('ui_cart_empty')} />
          ) : (
            Object.entries(cart).map(([item, count]) => (
              <div key={item} className="flex items-center gap-3 rounded-xl bg-white/[0.03] p-2">
                <ItemImage item={item} className="h-10 w-10" />
                <div className="min-w-0 flex-1">
                  <div className="truncate text-sm text-cream">{byItem[item]?.label}</div>
                  <div className="text-xs tabular-nums text-muted">{money((byItem[item]?.price ?? 0) * count)}</div>
                </div>
                <Stepper size="sm" min={0} max={50} value={count} onChange={(v) => setCount(item, v)} />
              </div>
            ))
          )}
        </div>

        <div className="space-y-3 border-t border-white/[0.05] p-6">
          <div>
            <div className="mb-1.5 flex items-center justify-between">
              <span className="text-xs font-medium text-muted">{t('ui_customer')}</span>
              <button onClick={refresh} className="flex items-center gap-1 text-xs text-muted hover:text-cream">
                <RefreshCw size={12} /> {t('ui_refresh')}
              </button>
            </div>
            {customers.length === 0 ? (
              <div className="rounded-xl bg-white/[0.03] px-3 py-2.5 text-sm text-muted">{t('ui_no_customers')}</div>
            ) : (
              <div className="flex max-h-[92px] flex-col gap-1 overflow-y-auto">
                {customers.map((c) => (
                  <button
                    key={c.id}
                    onClick={() => setCustomer(c.id)}
                    className={cx(
                      'flex items-center gap-2 rounded-xl px-3 py-2 text-left text-sm transition',
                      customer === c.id ? 'bg-accent-soft text-accent' : 'bg-white/[0.03] text-cream hover:bg-white/[0.06]',
                    )}
                  >
                    <User size={14} /> <span className="flex-1 truncate">{c.name}</span>
                    <span className="text-xs opacity-60">#{c.id}</span>
                  </button>
                ))}
              </div>
            )}
          </div>

          <div className="space-y-1 text-sm">
            {fee > 0 && (
              <div className="flex justify-between text-muted">
                <span>{t('ui_service_fee')} ({data.feePercent}%)</span>
                <span className="tabular-nums">{money(fee)}</span>
              </div>
            )}
            <div className="flex items-end justify-between">
              <span className="text-muted">{t('ui_total')}</span>
              <span className="text-2xl font-semibold tabular-nums text-cream">{money(subtotal + fee)}</span>
            </div>
          </div>
          <Button className="w-full py-3.5" disabled={!customer || subtotal <= 0 || loading} onClick={send}>
            {t('ui_send_bill')}
          </Button>
        </div>
      </aside>
    </Panel>
  );
}
