import { icons, type LucideProps } from 'lucide-react';

function toPascal(name: string) {
  return name
    .split(/[-_ ]/)
    .filter(Boolean)
    .map((p) => p[0].toUpperCase() + p.slice(1))
    .join('');
}

/** lucide ikonunu adından çizer ("cup-soda" -> CupSoda). Bulunamazsa Utensils. */
export function Icon({ name, ...props }: { name: string } & LucideProps) {
  const Cmp = icons[toPascal(name) as keyof typeof icons] ?? icons.Utensils;
  return <Cmp strokeWidth={1.8} {...props} />;
}
