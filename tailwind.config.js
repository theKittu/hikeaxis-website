/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          primary: '#173D70',
          secondary: '#2865A6',
          light: '#EAF2FB',
          navy: '#172B45',
          surface: '#F5F7FA',
          muted: '#667085',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', '-apple-system', 'BlinkMacSystemFont', 'Segoe UI', 'Roboto', 'sans-serif'],
      },
      boxShadow: {
        card: '0 1px 3px rgba(23, 43, 69, 0.06), 0 6px 16px rgba(23, 43, 69, 0.04)',
        'card-hover': '0 4px 12px rgba(23, 43, 69, 0.08), 0 12px 24px rgba(23, 43, 69, 0.06)',
      },
    },
  },
  plugins: [],
};