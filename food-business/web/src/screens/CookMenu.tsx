import { useMemo, useState } from 'react';
import { Check, Clock, Search, Sparkles, X as XIcon } from 'lucide-react';
import { Button, CategoryRail, Empty, ItemImage, Panel, Stepper, cx } from '../components/ui';
import { fetchNui } from '../lib/nui';
import { t, useUI } from '../lib/store';
import type { CookData, Recipe } from '../lib/types';

function maxCraftable(recipe: Recipe) {
  let max = Infinity;
  for (const ing of recipe.ingredients) max = Math.min(max, Math.floor(ing.have / ing.count));
  return max === Infinity ? 0 : max;
}

function RecipeCard({ recipe, selected, onSelect }: { recipe: Recipe; selected: boolean; onSelect: () => void }) {
  const craftable = maxCraftable(recipe);
  return (
    <button
      onClick={onSelect}
      className={cx(
        'group relative flex flex-col items-center rounded-2xl border p-4 text-left transition',
        selected
          ? 'border-accent/70 bg-accent-soft'
          : 'border-white/[0.05] bg-white/[0.025] hover:border-white/[0.12] hover:bg-white/[0.04]',
      )}
    >
      {craftable > 0 ? (
        <span className="absolute right-3 top-3 rounded-md bg-success/15 px-1.5 py-0.5 text-[10px] font-bold text-success">x{craftable}</span>
      ) : (
        <span className="absolute right-3 top-3 rounded-md bg-white/[0.06] px-1.5 py-0.5 text-[10px] font-bold text-muted">{t('ui_missing')}</span>
      )}
      <div className="item-glow mb-3 mt-2 grid h-24 w-24 place-items-center">
        <ItemImage item={recipe.item} className="h-20 w-20 transition duration-300 group-hover:scale-110" />
      </div>
      <div className="w-full truncate text-center text-[15px] font-semibold text-cream">{recipe.label}</div>
      <div className="mt-1 flex items-center gap-1 text-xs text-muted">
        <Clock size={12} /> {(recipe.time / 1000).toFixed(1)}{t('ui_seconds_short')}
        {recipe.outputCount > 1 && <span className="ml-1 text-accent">· x{recipe.outputCount}</span>}
      </div>
    </button>
  );
}

export default function CookMenu() {
  const data = useUI((s) => s.data) as CookData;
  const [category, setCategory] = useState('all');
  const [query, setQuery] = useState('');
  const [selectedId, setSelectedId] = useState<string | null>(data.recipes[0]?.id ?? null);
  const [amount, setAmount] = useState(1);

  const counts = useMemo(() => {
    const c: Record<string, number> = { all: data.recipes.length };
    for (const r of data.recipes) c[r.category] = (c[r.category] ?? 0) + 1;
    return c;
  }, [data.recipes]);

  const recipes = useMemo(
    () =>
      data.recipes.filter(
        (r) => (category === 'all' || r.category === category) && r.label.toLowerCase().includes(query.toLowerCase()),
      ),
    [data.recipes, category, query],
  );

  const selected = data.recipes.find((r) => r.id === selectedId) ?? null;
  const craftable = selected ? maxCraftable(selected) : 0;
  const maxAmount = Math.max(1, Math.min(data.maxAmount, craftable));

  const start = () => {
    if (!selected || craftable < 1) return;
    useUI.getState().close();
    fetchNui('cook:start', { recipeId: selected.id, amount: Math.min(amount, maxAmount) });
  };

  return (
    <Panel title={data.station.label} subtitle={data.business.label} icon="chef-hat">
      <CategoryRail categories={data.categories} active={category} onSelect={setCategory} allLabel={t('ui_all')} counts={counts} />

      <section className="flex min-w-0 flex-1 flex-col">
        <div className="px-6 pt-5">
          <div className="relative">
            <Search size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-muted" />
            <input
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder={t('ui_search')}
              className="w-full rounded-xl border border-white/[0.06] bg-white/[0.03] py-2.5 pl-10 pr-4 text-sm text-cream outline-none placeholder:text-muted/70 focus:border-accent/50"
            />
          </div>
        </div>
        <div className="scroll-area grid flex-1 auto-rows-min grid-cols-3 gap-3 overflow-y-auto p-6">
          {recipes.length === 0 ? (
            <div className="col-span-3">
              <Empty icon="soup" text={t('ui_no_recipes')} />
            </div>
          ) : (
            recipes.map((r) => (
              <RecipeCard
                key={r.id}
                recipe={r}
                selected={r.id === selectedId}
                onSelect={() => {
                  setSelectedId(r.id);
                  setAmount(1);
                }}
              />
            ))
          )}
        </div>
      </section>

      <aside className="flex w-[330px] shrink-0 flex-col border-l border-white/[0.05] bg-black/20">
        {selected ? (
          <>
            <div className="flex flex-col items-center px-6 pb-4 pt-7">
              <div className="item-glow grid h-32 w-32 place-items-center">
                <ItemImage item={selected.item} className="h-28 w-28" />
              </div>
              <h2 className="mt-3 text-center text-xl font-semibold text-cream">{selected.label}</h2>
              <div className="mt-2 flex items-center gap-3 text-xs text-muted">
                <span className="flex items-center gap-1">
                  <Clock size={13} /> {(selected.time / 1000).toFixed(1)}{t('ui_seconds_short')}
                </span>
                {selected.skillCheck && (
                  <span className="flex items-center gap-1 text-accent">
                    <Sparkles size={13} /> {t('ui_skillcheck')}
                  </span>
                )}
              </div>
            </div>

            <div className="flex-1 overflow-y-auto px-6">
              <div className="mb-2 text-[11px] font-semibold uppercase tracking-[0.16em] text-muted">{t('ui_ingredients')}</div>
              <ul className="space-y-1.5">
                {selected.ingredients.map((ing) => {
                  const enough = ing.have >= ing.count * Math.min(amount, maxAmount);
                  return (
                    <li key={ing.item} className="flex items-center gap-3 rounded-xl bg-white/[0.03] p-2 pr-3">
                      <div className="grid h-10 w-10 shrink-0 place-items-center rounded-lg bg-black/30">
                        <ItemImage item={ing.item} className="h-8 w-8" fallbackIcon="package" />
                      </div>
                      <span className="min-w-0 flex-1 truncate text-sm text-cream">{ing.label}</span>
                      <span className={cx('text-sm font-semibold tabular-nums', enough ? 'text-success' : 'text-danger')}>
                        {ing.have}/{ing.count * Math.min(amount, maxAmount)}
                      </span>
                      {enough ? <Check size={15} className="text-success" /> : <XIcon size={15} className="text-danger" />}
                    </li>
                  );
                })}
              </ul>
            </div>

            <div className="space-y-3 border-t border-white/[0.05] p-6">
              <div className="flex items-center justify-between">
                <span className="text-sm text-muted">{t('ui_amount')}</span>
                <Stepper value={Math.min(amount, maxAmount)} max={maxAmount} onChange={setAmount} />
              </div>
              <Button className="w-full py-3.5 text-[15px]" disabled={craftable < 1} onClick={start}>
                {craftable < 1 ? t('ui_not_enough_ingredients') : t('ui_start_cooking')}
              </Button>
            </div>
          </>
        ) : (
          <Empty icon="chef-hat" text={t('ui_select_recipe')} />
        )}
      </aside>
    </Panel>
  );
}
