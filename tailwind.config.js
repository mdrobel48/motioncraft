/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'Hind Siliguri', 'system-ui', 'sans-serif'],
      },
      colors: {
        studio: {
          bg: '#09090b',
          surface: '#111115',
          card: '#18181d',
          border: '#27272f',
          accent: '#6366f1',
          accentHover: '#4f46e5',
          violet: '#8b5cf6',
        },
      },
    },
  },
  plugins: [],
}
