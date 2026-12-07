import { useState } from 'react';
import { Button, Empty, ItemImage, Panel, Stepper, cx } from '../components/ui';
import { fetchNui } from '../lib/nui';
import { t, useUI } from '../lib/store';
import type { PackageData } from '../lib/types';

export default function PackageMenu() {
  const data = useUI((s) => s.data) as PackageData;
  const [picked, setPicked] = useState<Record<string, number>>({});

  const total = Object.values(picked).reduce((a, b) => a + b, 0);
  const remaining = data.maxItems - total;

  const set = (item: string, value: number) =>
    setPicked((p) => {
      const next = { ...p, [item]: value };
      if (value <= 0) delete next[item];
      return next;
    });

  const submit = () => {
    if (total < 1) return;
    useUI.getState().close();
    fetchNui('package:create', { items: picked });
  };

  return (
    <Panel title={t('ui_packaging')} subtitle={data.business.label} icon="package" className="h-[620px] w-[760px]">
      <div className="flex min-w-0 flex-1 flex-col">
        <div className="scroll-area flex-1 space-y-2 overflow-y-auto p-6">
          {data.items.length === 0 ? (
            <Empty icon="package-open" text={t('ui_no_products')} />
          ) : (
            data.items.map((i) => {
              const value = picked[i.item] ?? 0;
              return (
                <div
                  key={i.item}
                  className={cx(
                    'flex items-center gap-4 rounded-2xl border p-3 pr-4 transition',
                    value > 0 ? 'border-accent/50 bg-accent-soft' : 'border-white/[0.05] bg-white/[0.025]',
                  )}
                >
                  <div className="grid h-14 w-14 place-items-center rounded-xl bg-black/30">
                    <ItemImage item={i.item} className="h-11 w-11" />
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="truncate font-semibold text-cream">{i.label}</div>
                    <div className="text-xs text-muted">{t('ui_in_inventory', i.have)}</div>
                  </div>
                  {i.have > 0 ? (
                    <Stepper size="sm" min={0} value={value} max={Math.min(i.have, value + remaining)} onChange={(v) => set(i.item, v)} />
                  ) : (
                    <span className="text-xs text-muted">{t('ui_none')}</span>
                  )}
                </div>
              );
            })
          )}
        </div>
        <div className="flex items-center gap-4 border-t border-white/[0.05] px-6 py-5">
          <div className="flex-1">
            <div className="text-xs text-muted">{t('ui_bag_content')}</div>
            <div className="text-lg font-semibold text-cream">
              {total} <span className="text-sm text-muted">/ {data.maxItems}</span>
            </div>
          </div>
          <Button className="px-8 py-3" disabled={total < 1} onClick={submit}>
            {t('ui_package_it')}
          </Button>
        </div>
      </div>
    </Panel>
  );
}
