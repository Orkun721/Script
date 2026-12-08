/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['"Outfit Variable"', 'Outfit', 'system-ui', 'sans-serif'],
      },
      colors: {
        ink: {
          950: '#0c0c0e',
          900: '#131316',
          850: '#18181c',
          800: '#1e1e23',
          700: '#2a2a31',
          600: '#3a3a43',
        },
        cream: '#f4efe8',
        muted: '#9a948c',
        accent: 'rgb(var(--accent-rgb) / <alpha-value>)',
        'accent-soft': 'var(--accent-soft)',
        success: 'rgb(var(--success-rgb) / <alpha-value>)',
        danger: 'rgb(var(--danger-rgb) / <alpha-value>)',
      },
      borderRadius: {
        xl2: '1.15rem',
      },
      keyframes: {
        rise: {
          '0%': { opacity: '0', transform: 'translateY(14px) scale(0.985)' },
          '100%': { opacity: '1', transform: 'translateY(0) scale(1)' },
        },
        fade: { '0%': { opacity: '0' }, '100%': { opacity: '1' } },
      },
      animation: {
        rise: 'rise 260ms cubic-bezier(0.2, 0.8, 0.2, 1)',
        fade: 'fade 200ms ease-out',
      },
    },
  },
  plugins: [],
};
