import { create } from 'zustand';

export type Screen = 'cook' | 'package' | 'register' | 'bill' | 'boss' | 'creator';

export interface Theme {
  accent?: string;
  accentSoft?: string;
  success?: string;
  danger?: string;
}

export interface Branding {
  enabled: boolean;
  text: string;
}

interface UIState {
  visible: boolean;
  openId: number;
  screen: Screen | null;
  // Her ekran kendi tipine cast eder
  data: any;
  locale: Record<string, string>;
  imagePath: string;
  currency: string;
  branding: Branding;
  open: (screen: Screen, data: unknown) => void;
  update: (data: unknown) => void;
  close: () => void;
  init: (payload: {
    locale?: Record<string, string>;
    theme?: Theme;
    imagePath?: string;
    currency?: string;
    branding?: Branding;
  }) => void;
}

function hexToRgb(hex: string): string | null {
  const m = hex.replace('#', '').match(/^([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i);
  if (!m) return null;
  return `${parseInt(m[1], 16)} ${parseInt(m[2], 16)} ${parseInt(m[3], 16)}`;
}

function setColor(name: string, hex?: string) {
  if (!hex) return;
  const root = document.documentElement;
  root.style.setProperty(`--${name}`, hex);
  const rgb = hexToRgb(hex);
  if (rgb) root.style.setProperty(`--${name}-rgb`, rgb);
}

export function applyTheme(theme?: Theme) {
  if (!theme) return;
  setColor('accent', theme.accent);
  setColor('success', theme.success);
  setColor('danger', theme.danger);
  if (theme.accentSoft) document.documentElement.style.setProperty('--accent-soft', theme.accentSoft);
}

export const useUI = create<UIState>((set) => ({
  visible: false,
  openId: 0,
  screen: null,
  data: null,
  locale: {},
  imagePath: 'nui://ox_inventory/web/images/%s.png',
  currency: '$',
  branding: { enabled: true, text: 'Cosa Scripts' },
  open: (screen, data) => set((s) => ({ visible: true, screen, data, openId: s.openId + 1 })),
  update: (data) => set({ data }),
  close: () => set({ visible: false, screen: null, data: null }),
  init: ({ locale, theme, imagePath, currency, branding }) => {
    applyTheme(theme);
    set((s) => ({
      locale: locale ?? s.locale,
      imagePath: imagePath ?? s.imagePath,
      currency: currency ?? s.currency,
      branding: branding ?? s.branding,
    }));
  },
}));

/** Çeviri: locale[key] içindeki %s / %d yerlerine argümanları sırayla koyar */
export function t(key: string, ...args: (string | number)[]): string {
  const str = useUI.getState().locale[key] ?? key;
  let i = 0;
  return str.replace(/%[sd]/g, () => String(args[i++] ?? ''));
}

export function money(value: number): string {
  const currency = useUI.getState().currency;
  return `${currency}${Math.round(value).toLocaleString('tr-TR')}`;
}

export function itemImage(item: string): string {
  return useUI.getState().imagePath.replace('%s', item);
}
