import { useEffect, useState } from 'react';
import { Banknote, CreditCard, Receipt } from 'lucide-react';
import { BrandMark, Button, ItemImage } from '../components/ui';
import { fetchNui } from '../lib/nui';
import { money, t, useUI } from '../lib/store';
import type { BillData } from '../lib/types';

export function respondBill(id: number, method: string | null) {
  useUI.getState().close();
  fetchNui('bill:respond', { id, method });
}

export default function Bill() {
  const bill = useUI((s) => s.data) as BillData;
  const [left, setLeft] = useState(bill.timeout);

  useEffect(() => {
    const timer = setInterval(() => setLeft((l) => l - 1), 1000);
    return () => clearInterval(timer);
  }, []);

  useEffect(() => {
    if (left <= 0) respondBill(bill.id, null);
  }, [left, bill.id]);

  const grand = bill.total + bill.fee;

  return (
    <div className="fixed inset-0 flex items-center justify-center">
      <div className="receipt panel-surface relative w-[420px] overflow-hidden rounded-[22px] border border-white/[0.06] animate-rise">
        <div className="flex flex-col items-center px-8 pb-5 pt-8">
          <div className="grid h-14 w-14 place-items-center rounded-2xl bg-accent-soft text-accent">
            <Receipt size={26} />
          </div>
          <div className="mt-3 text-[11px] font-semibold uppercase tracking-[0.2em] text-muted">{t('ui_bill')}</div>
          <h1 className="text-2xl font-semibold text-cream">{bill.business}</h1>
          <p className="text-xs text-muted">{t('ui_served_by', bill.employee)}</p>
        </div>

        <div className="dashed mx-8" />

        <ul className="scroll-area max-h-[260px] space-y-2 overflow-y-auto px-8 py-4">
          {bill.items.map((i) => (
            <li key={i.item} className="flex items-center gap-3">
              <ItemImage item={i.item} className="h-9 w-9" />
              <span className="flex-1 text-sm text-cream">
                {i.label} <span className="text-muted">x{i.count}</span>
              </span>
              <span className="text-sm font-semibold tabular-nums text-cream">{money(i.price * i.count)}</span>
            </li>
          ))}
        </ul>

        <div className="dashed mx-8" />

        <div className="space-y-1.5 px-8 py-4 text-sm">
          <div className="flex justify-between text-muted">
            <span>{t('ui_subtotal')}</span>
            <span className="tabular-nums">{money(bill.total)}</span>
          </div>
          {bill.fee > 0 && (
            <div className="flex justify-between text-muted">
              <span>{t('ui_service_fee')}</span>
              <span className="tabular-nums">{money(bill.fee)}</span>
            </div>
          )}
          <div className="flex items-end justify-between pt-1">
            <span className="font-semibold text-cream">{t('ui_total')}</span>
            <span className="text-3xl font-semibold tabular-nums text-accent">{money(grand)}</span>
          </div>
        </div>

        <div className="space-y-2 px-8 pb-6">
          <div className="grid grid-cols-2 gap-2">
            {bill.methods.includes('cash') && (
              <Button variant="success" className="py-3" onClick={() => respondBill(bill.id, 'cash')}>
                <Banknote size={17} /> {t('ui_pay_cash')}
              </Button>
            )}
            {bill.methods.includes('bank') && (
              <Button className="py-3" onClick={() => respondBill(bill.id, 'bank')}>
                <CreditCard size={17} /> {t('ui_pay_bank')}
              </Button>
            )}
          </div>
          <Button variant="ghost" className="w-full" onClick={() => respondBill(bill.id, null)}>
            {t('ui_decline')} <span className="text-muted">({Math.max(0, left)}{t('ui_seconds_short')})</span>
          </Button>
        </div>
        <div className="flex justify-center pb-4 opacity-70 empty:hidden">
          <BrandMark size="sm" />
        </div>
        <div className="h-1 bg-white/[0.04]">
          <div className="h-full bg-accent transition-all duration-1000 ease-linear" style={{ width: `${(left / bill.timeout) * 100}%` }} />
        </div>
      </div>
    </div>
  );
}
