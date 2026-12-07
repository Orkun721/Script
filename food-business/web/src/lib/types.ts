export interface Category {
  id: string;
  label: string;
  icon: string;
}

export interface Ingredient {
  item: string;
  label: string;
  count: number;
  have: number;
}

export interface Recipe {
  id: string;
  item: string;
  label: string;
  outputCount: number;
  category: string;
  time: number;
  skillCheck: boolean;
  ingredients: Ingredient[];
}

export interface CookData {
  business: { id: number; label: string };
  station: { id: number; type: string; label: string };
  categories: Category[];
  recipes: Recipe[];
  maxAmount: number;
}

export interface PackageData {
  business: { id: number; label: string };
  items: { item: string; label: string; have: number }[];
  maxItems: number;
}

export interface Customer {
  id: number;
  name: string;
}

export interface RegisterData {
  business: { id: number; label: string };
  items: { item: string; label: string; price: number; category: string }[];
  categories: Category[];
  customers: Customer[];
  feePercent: number;
}

export interface BillData {
  id: number;
  business: string;
  employee: string;
  items: { item: string; label: string; count: number; price: number }[];
  total: number;
  fee: number;
  timeout: number;
  methods: string[];
}

export interface Grade {
  grade: number;
  label: string;
  isBoss: boolean;
  salary: number;
}

export interface Employee {
  identifier: string;
  name: string;
  grade: number;
  gradeLabel: string;
  online: boolean;
  onDuty: boolean;
  isMe: boolean;
}

export interface Upgrade {
  id: string;
  label: string;
  description: string;
  icon: string;
  format: 'speed' | 'percent' | 'multiplier';
  level: number;
  maxLevel: number;
  current?: number;
  nextValue?: number;
  nextPrice?: number;
}

export interface Transaction {
  type: string;
  amount: number;
  actor?: string;
  note?: string;
  time: number;
}

export interface BossData {
  business: { id: number; label: string; balance: number; commission: number; maxCommission: number };
  me: { grade: number; maxGrade: number };
  stats: { today: number; week: number; sales: number; expenses: number };
  daily: { day: string; total: number }[];
  transactions: Transaction[];
  employees: Employee[];
  grades: Grade[];
  salary: { enabled: boolean; interval: number; max: number };
  prices: { item: string; label: string; price: number; min: number; max: number; default: number }[];
  supplies: { item: string; label: string; price: number }[];
  upgrades: Upgrade[];
  nearby: Customer[];
}

export interface Vec3 {
  x: number;
  y: number;
  z: number;
}

export interface Station {
  id: number;
  type: string;
  coords: Vec3;
  heading: number;
  size: Vec3;
}

export interface Blip {
  enabled: boolean;
  sprite?: number;
  color?: number;
  scale?: number;
  coords?: Vec3;
}

export interface AdminBusiness {
  id: number;
  name: string;
  label: string;
  job: string;
  preset: string;
  menu: string[];
  blip: Blip;
  balance: number;
  stations: Station[];
}

export interface CreatorData {
  businesses: AdminBusiness[];
  jobs: { name: string; label: string }[];
  recipes: { id: string; label: string; item: string; category: string; station: string }[];
  stationTypes: { id: string; label: string; kind: string; icon: string }[];
  presets: { id: string; label: string; recipes: string[]; blip: { sprite: number; color: number } }[];
  categories: (Category & { order: number })[];
  selectedId?: number;
}
