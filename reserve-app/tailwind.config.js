/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      fontFamily: {
        mono: ['JetBrains Mono', 'ui-monospace', 'monospace'],
      },
      colors: {
        reserve: {
          green: '#22c55e',
          red: '#ef4444',
          board: '#f8fafc',
          border: '#e2e8f0',
        },
      },
    },
  },
  plugins: [],
}
