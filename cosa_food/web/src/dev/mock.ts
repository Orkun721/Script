// Sadece `npm run dev` ile tarayıcıda çalışırken yüklenir; build'e dahil edilmez.
import tr from '../../../locales/tr.json';
import { registerMock } from '../lib/nui';
import type { BossData, CookData, CreatorData, PackageData, RegisterData, BillData } from '../lib/types';

const post = (data: unknown) => window.dispatchEvent(new MessageEvent('message', { data }));

const cook: CookData = {
  business: { id: 1, label: 'Burger Shot' },
  station: { id: 3, type: 'grill', label: 'Izgara' },
  maxAmount: 10,
  categories: [
    { id: 'burgers', label: 'Burgerler', icon: 'beef' },
    { id: 'sides', label: 'Yan Ürünler', icon: 'popcorn' },
  ],
  recipes: [
    {
      id: 'classic_burger', item: 'classic_burger', label: 'Klasik Burger', outputCount: 1, category: 'burgers', time: 8000, skillCheck: true,
      ingredients: [
        { item: 'burger_bun', label: 'Hamburger Ekmeği', count: 1, have: 6 },
        { item: 'raw_patty', label: 'Çiğ Köfte', count: 1, have: 4 },
        { item: 'cheese_slice', label: 'Dilim Peynir', count: 1, have: 9 },
        { item: 'lettuce', label: 'Marul', count: 1, have: 3 },
      ],
    },
    {
      id: 'double_burger', item: 'double_burger', label: 'Duble Burger', outputCount: 1, category: 'burgers', time: 11000, skillCheck: true,
      ingredients: [
        { item: 'burger_bun', label: 'Hamburger Ekmeği', count: 1, have: 6 },
        { item: 'raw_patty', label: 'Çiğ Köfte', count: 2, have: 4 },
        { item: 'cheese_slice', label: 'Dilim Peynir', count: 2, have: 9 },
        { item: 'tomato', label: 'Domates', count: 1, have: 0 },
      ],
    },
    {
      id: 'fries', item: 'fries', label: 'Patates Kızartması', outputCount: 1, category: 'sides', time: 6000, skillCheck: true,
      ingredients: [{ item: 'potato', label: 'Patates', count: 2, have: 12 }],
    },
    {
      id: 'onion_rings', item: 'onion_rings', label: 'Soğan Halkası', outputCount: 1, category: 'sides', time: 6000, skillCheck: false,
      ingredients: [
        { item: 'onion', label: 'Soğan', count: 1, have: 2 },
        { item: 'flour', label: 'Un', count: 1, have: 5 },
      ],
    },
  ],
};

const pkg: PackageData = {
  business: { id: 1, label: 'Burger Shot' },
  maxItems: 10,
  items: [
    { item: 'classic_burger', label: 'Klasik Burger', have: 4 },
    { item: 'cola', label: 'Kola', have: 3 },
    { item: 'double_burger', label: 'Duble Burger', have: 0 },
    { item: 'fries', label: 'Patates Kızartması', have: 5 },
  ],
};

const register: RegisterData = {
  business: { id: 1, label: 'Burger Shot' },
  feePercent: 3,
  categories: [
    { id: 'burgers', label: 'Burgerler', icon: 'beef' },
    { id: 'sides', label: 'Yan Ürünler', icon: 'popcorn' },
    { id: 'drinks', label: 'İçecekler', icon: 'cup-soda' },
  ],
  items: [
    { item: 'classic_burger', label: 'Klasik Burger', price: 90, category: 'burgers' },
    { item: 'double_burger', label: 'Duble Burger', price: 140, category: 'burgers' },
    { item: 'fries', label: 'Patates Kızartması', price: 35, category: 'sides' },
    { item: 'onion_rings', label: 'Soğan Halkası', price: 30, category: 'sides' },
    { item: 'cola', label: 'Kola', price: 20, category: 'drinks' },
    { item: 'milkshake', label: 'Milkshake', price: 45, category: 'drinks' },
  ],
  customers: [
    { id: 12, name: 'Deniz Kaya' },
    { id: 27, name: 'Mert Aydın' },
  ],
};

const bill: BillData = {
  id: 1,
  business: 'Burger Shot',
  employee: 'Ayşe Demir',
  items: [
    { item: 'classic_burger', label: 'Klasik Burger', count: 2, price: 90 },
    { item: 'fries', label: 'Patates Kızartması', count: 1, price: 35 },
    { item: 'cola', label: 'Kola', count: 2, price: 20 },
  ],
  total: 255,
  fee: 7,
  timeout: 60,
  methods: ['cash', 'bank'],
};

const now = Math.floor(Date.now() / 1000);
const day = (offset: number) => {
  const d = new Date();
  d.setDate(d.getDate() - offset);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
};

const boss: BossData = {
  business: { id: 1, label: 'Burger Shot', balance: 48250, commission: 10, maxCommission: 50 },
  me: { grade: 4, maxGrade: 4 },
  stats: { today: 2380, week: 15420, sales: 214, expenses: 6200 },
  daily: [
    { day: day(6), total: 1800 }, { day: day(5), total: 2400 }, { day: day(4), total: 1300 },
    { day: day(3), total: 2900 }, { day: day(2), total: 2100 }, { day: day(1), total: 2540 }, { day: day(0), total: 2380 },
  ],
  transactions: [
    { type: 'sale', amount: 262, actor: 'Ayşe Demir', note: 'Deniz Kaya', time: now - 120 },
    { type: 'commission', amount: -25, actor: 'Ayşe Demir', time: now - 120 },
    { type: 'supply', amount: -400, actor: 'Can Yılmaz', note: '50x Patates', time: now - 3600 },
    { type: 'salary', amount: -350, actor: 'Ayşe Demir', time: now - 5400 },
    { type: 'deposit', amount: 5000, actor: 'Can Yılmaz', time: now - 86400 },
    { type: 'upgrade', amount: -15000, actor: 'Can Yılmaz', note: 'Profesyonel Ekipman Lv.1', time: now - 90000 },
  ],
  employees: [
    { identifier: 'A1', name: 'Can Yılmaz', grade: 4, gradeLabel: 'Patron', online: true, onDuty: true, isMe: true },
    { identifier: 'A2', name: 'Ayşe Demir', grade: 2, gradeLabel: 'Şef', online: true, onDuty: true, isMe: false },
    { identifier: 'A3', name: 'Emre Şahin', grade: 1, gradeLabel: 'Aşçı', online: true, onDuty: false, isMe: false },
    { identifier: 'A4', name: 'Zeynep Koç', grade: 0, gradeLabel: 'Stajyer', online: false, onDuty: false, isMe: false },
  ],
  grades: [
    { grade: 0, label: 'Stajyer', isBoss: false, salary: 150 },
    { grade: 1, label: 'Aşçı', isBoss: false, salary: 250 },
    { grade: 2, label: 'Şef', isBoss: false, salary: 350 },
    { grade: 3, label: 'Müdür', isBoss: false, salary: 500 },
    { grade: 4, label: 'Patron', isBoss: true, salary: 0 },
  ],
  salary: { enabled: true, interval: 15, max: 5000 },
  prices: [
    { item: 'classic_burger', label: 'Klasik Burger', price: 90, min: 40, max: 200, default: 90 },
    { item: 'double_burger', label: 'Duble Burger', price: 140, min: 60, max: 300, default: 140 },
    { item: 'fries', label: 'Patates Kızartması', price: 35, min: 15, max: 100, default: 35 },
    { item: 'cola', label: 'Kola', price: 20, min: 10, max: 80, default: 20 },
  ],
  supplies: [
    { item: 'burger_bun', label: 'Hamburger Ekmeği', price: 4 },
    { item: 'raw_patty', label: 'Çiğ Köfte', price: 8 },
    { item: 'cheese_slice', label: 'Dilim Peynir', price: 3 },
    { item: 'lettuce', label: 'Marul', price: 2 },
    { item: 'potato', label: 'Patates', price: 2 },
    { item: 'cola_syrup', label: 'Kola Şurubu', price: 3 },
  ],
  upgrades: [
    { id: 'cookSpeed', label: 'Profesyonel Ekipman', description: 'Tüm istasyonlarda pişirme süresini kısaltır.', icon: 'gauge', format: 'speed', level: 1, maxLevel: 3, current: 0.9, nextValue: 0.8, nextPrice: 35000 },
    { id: 'bonusChance', label: 'Usta Şef Eğitimi', description: 'Pişirmede ekstra ürün çıkma şansı verir.', icon: 'chef-hat', format: 'percent', level: 0, maxLevel: 3, nextValue: 10, nextPrice: 20000 },
    { id: 'storage', label: 'Geniş Depo', description: 'İşletme deposunun kapasitesini artırır.', icon: 'warehouse', format: 'multiplier', level: 2, maxLevel: 2, current: 2 },
    { id: 'tips', label: 'Sadakat Programı', description: 'Her satışta müşteriden ek servis ücreti alınır.', icon: 'heart-handshake', format: 'percent', level: 0, maxLevel: 2, nextValue: 3, nextPrice: 25000 },
  ],
  nearby: [{ id: 31, name: 'Burak Öz' }],
};

const creator: CreatorData = {
  jobs: [
    { name: 'burgershot', label: 'Burger Shot' },
    { name: 'pizzathis', label: 'Pizza This' },
    { name: 'beanmachine', label: 'Bean Machine' },
  ],
  presets: [
    { id: 'burger', label: 'Burger Dükkanı', recipes: ['classic_burger', 'double_burger', 'fries', 'onion_rings', 'cola', 'milkshake'], blip: { sprite: 106, color: 47 } },
    { id: 'pizza', label: 'Pizzacı', recipes: ['pizza_margherita', 'pizza_pepperoni', 'garlic_bread', 'cola'], blip: { sprite: 267, color: 1 } },
    { id: 'cafe', label: 'Kafe', recipes: ['coffee', 'latte', 'croissant', 'donut', 'milkshake'], blip: { sprite: 214, color: 21 } },
    { id: 'custom', label: 'Boş Şablon', recipes: [], blip: { sprite: 106, color: 0 } },
  ],
  categories: [
    { id: 'burgers', label: 'Burgerler', icon: 'beef', order: 1 },
    { id: 'sides', label: 'Yan Ürünler', icon: 'popcorn', order: 2 },
    { id: 'pizzas', label: 'Pizzalar', icon: 'pizza', order: 3 },
    { id: 'bakery', label: 'Fırın', icon: 'croissant', order: 4 },
    { id: 'drinks', label: 'İçecekler', icon: 'cup-soda', order: 5 },
    { id: 'coffee', label: 'Kahveler', icon: 'coffee', order: 6 },
  ],
  recipes: [
    { id: 'classic_burger', label: 'Klasik Burger', item: 'classic_burger', category: 'burgers', station: 'grill' },
    { id: 'double_burger', label: 'Duble Burger', item: 'double_burger', category: 'burgers', station: 'grill' },
    { id: 'fries', label: 'Patates Kızartması', item: 'fries', category: 'sides', station: 'fryer' },
    { id: 'onion_rings', label: 'Soğan Halkası', item: 'onion_rings', category: 'sides', station: 'fryer' },
    { id: 'pizza_margherita', label: 'Margarita Pizza', item: 'pizza_margherita', category: 'pizzas', station: 'oven' },
    { id: 'pizza_pepperoni', label: 'Pepperoni Pizza', item: 'pizza_pepperoni', category: 'pizzas', station: 'oven' },
    { id: 'garlic_bread', label: 'Sarımsaklı Ekmek', item: 'garlic_bread', category: 'bakery', station: 'oven' },
    { id: 'croissant', label: 'Kruvasan', item: 'croissant', category: 'bakery', station: 'oven' },
    { id: 'donut', label: 'Donut', item: 'donut', category: 'bakery', station: 'prep' },
    { id: 'cola', label: 'Kola', item: 'cola', category: 'drinks', station: 'drinks' },
    { id: 'milkshake', label: 'Milkshake', item: 'milkshake', category: 'drinks', station: 'drinks' },
    { id: 'coffee', label: 'Filtre Kahve', item: 'coffee', category: 'coffee', station: 'coffee' },
    { id: 'latte', label: 'Latte', item: 'latte', category: 'coffee', station: 'coffee' },
  ],
  stationTypes: [
    { id: 'grill', label: 'Izgara', kind: 'cook', icon: 'flame' },
    { id: 'fryer', label: 'Fritöz', kind: 'cook', icon: 'cooking-pot' },
    { id: 'oven', label: 'Fırın', kind: 'cook', icon: 'heater' },
    { id: 'prep', label: 'Hazırlık Tezgahı', kind: 'cook', icon: 'utensils' },
    { id: 'drinks', label: 'İçecek Makinesi', kind: 'cook', icon: 'cup-soda' },
    { id: 'coffee', label: 'Kahve Makinesi', kind: 'cook', icon: 'coffee' },
    { id: 'packaging', label: 'Paketleme', kind: 'packaging', icon: 'package' },
    { id: 'register', label: 'Kasa', kind: 'register', icon: 'calculator' },
    { id: 'stock', label: 'Depo', kind: 'stock', icon: 'warehouse' },
    { id: 'boss', label: 'Patron Paneli', kind: 'boss', icon: 'briefcase' },
    { id: 'duty', label: 'Mesai', kind: 'duty', icon: 'clipboard-check' },
    { id: 'tray', label: 'Tepsi', kind: 'tray', icon: 'hand-platter' },
  ],
  businesses: [
    {
      id: 1, name: 'burgershot', label: 'Burger Shot', job: 'burgershot', preset: 'burger', balance: 48250,
      menu: ['classic_burger', 'double_burger', 'fries', 'onion_rings', 'cola', 'milkshake'],
      blip: { enabled: true, sprite: 106, color: 47, scale: 0.8, coords: { x: -1183.2, y: -884.1, z: 13.8 } },
      stations: [
        { id: 1, type: 'grill', coords: { x: -1198.4, y: -895.3, z: 14.1 }, heading: 34, size: { x: 1.4, y: 1, z: 1.2 } },
        { id: 2, type: 'fryer', coords: { x: -1201.1, y: -896.9, z: 14.1 }, heading: 34, size: { x: 1.2, y: 1, z: 1.2 } },
        { id: 3, type: 'register', coords: { x: -1195.2, y: -892.4, z: 14.1 }, heading: 124, size: { x: 0.8, y: 0.8, z: 1 } },
        { id: 4, type: 'boss', coords: { x: -1192.7, y: -902.1, z: 14.1 }, heading: 34, size: { x: 1, y: 1, z: 1.2 } },
      ],
    },
    {
      id: 2, name: 'pizzathis', label: 'Pizza This', job: 'pizzathis', preset: 'pizza', balance: 12800,
      menu: ['pizza_margherita', 'pizza_pepperoni', 'garlic_bread', 'cola'], blip: { enabled: true, sprite: 267, color: 1, scale: 0.8 }, stations: [],
    },
  ],
};

const screens: Record<string, unknown> = { cook, package: pkg, register, bill, boss, creator };

export function setupMocks() {
  const brandOn = new URLSearchParams(location.search).get('brand') !== '0';
  post({
    action: 'init',
    data: { locale: tr, theme: {}, imagePath: 'images/%s.png', currency: '$', branding: { enabled: brandOn, text: 'Cosa Scripts' } },
  });
  registerMock('boss:action', () => ({ ok: true, data: boss }));
  registerMock('creator:action', () => ({ ok: true, data: creator }));
  registerMock('register:nearby', () => register.customers);
  registerMock('register:bill', () => ({ ok: true }));
  registerMock('creator:myCoords', () => ({ x: -1180.4, y: -880.2, z: 13.9 }));

  const params = new URLSearchParams(location.search);
  const initial = params.get('screen');
  const open = (screen: string) => post({ action: 'open', screen, data: structuredClone(screens[screen]) });
  if (initial && screens[initial]) setTimeout(() => open(initial), 50);

  if (params.get('bar') !== '0') {
    const bar = document.createElement('div');
    bar.style.cssText = 'position:fixed;bottom:12px;left:12px;display:flex;gap:6px;z-index:9999;font:12px sans-serif';
    for (const s of Object.keys(screens)) {
      const b = document.createElement('button');
      b.textContent = s;
      b.style.cssText = 'padding:6px 10px;border-radius:8px;border:0;background:#333;color:#fff;cursor:pointer';
      b.onclick = () => open(s);
      bar.appendChild(b);
    }
    document.body.appendChild(bar);
  }
  document.body.style.background = params.get('bg') === '0' ? 'transparent' : 'linear-gradient(135deg,#2b3a4a,#5b4636)';
}
