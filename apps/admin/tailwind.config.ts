import type { Config } from 'tailwindcss';
export default {
 content: ['./src/app/**/*.{ts,tsx}'],
 theme: { extend: {
  fontFamily: { sans: ['var(--font-manrope)', 'Manrope', 'Inter', 'system-ui', '-apple-system', '"Segoe UI"', 'Roboto', 'sans-serif'] },
  colors: {
   brand: { coral: '#E86848', strong: '#B4492E', cream: '#F8F0E8', navy: '#263746', peach: '#F8E0C8', tint: '#F8E8E0', line: '#DDD3C6', muted: '#56636E' },
  },
  borderRadius: { DEFAULT: '14px', lg: '18px', xl: '20px' },
 } },
 plugins: [],
} satisfies Config;
