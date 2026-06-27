import type { Config } from "tailwindcss";

/**
 * Tailwind theme bound to the SpendFlow CSS-variable tokens, so utilities like
 * `bg-brand-500`, `rounded-xl`, `font-display`, `shadow-brand` stay in lockstep
 * with the design system defined in globals.css.
 */
const config: Config = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: {
    extend: {
      colors: {
        brand: {
          50: "var(--brand-50)",
          100: "var(--brand-100)",
          200: "var(--brand-200)",
          300: "var(--brand-300)",
          400: "var(--brand-400)",
          500: "var(--brand-500)",
          600: "var(--brand-600)",
          700: "var(--brand-700)",
        },
        slate: {
          0: "var(--slate-0)",
          50: "var(--slate-50)",
          100: "var(--slate-100)",
          200: "var(--slate-200)",
          300: "var(--slate-300)",
          400: "var(--slate-400)",
          500: "var(--slate-500)",
          600: "var(--slate-600)",
          700: "var(--slate-700)",
          800: "var(--slate-800)",
          900: "var(--slate-900)",
        },
        ink: "var(--ink)",
        accent: "var(--accent)",
        "accent-press": "var(--accent-press)",
        success: "var(--success)",
        "success-soft": "var(--success-soft)",
        warning: "var(--warning)",
        "warning-soft": "var(--warning-soft)",
        danger: "var(--danger)",
        "danger-soft": "var(--danger-soft)",
        info: "var(--info)",
        "info-soft": "var(--info-soft)",
        cat: {
          food: "var(--cat-food)",
          utility: "var(--cat-utility)",
          shisha: "var(--cat-shisha)",
          entertainment: "var(--cat-entertainment)",
          travel: "var(--cat-travel)",
          misc: "var(--cat-misc)",
          groceries: "var(--cat-groceries)",
          health: "var(--cat-health)",
          shopping: "var(--cat-shopping)",
          subscriptions: "var(--cat-subscriptions)",
        },
        app: "var(--bg-app)",
        card: "var(--surface-card)",
        sunken: "var(--surface-sunken)",
        fg: {
          strong: "var(--text-strong)",
          body: "var(--text-body)",
          muted: "var(--text-muted)",
          faint: "var(--text-faint)",
          "on-brand": "var(--text-on-brand)",
        },
        line: {
          subtle: "var(--border-subtle)",
          DEFAULT: "var(--border-default)",
          strong: "var(--border-strong)",
        },
      },
      borderRadius: {
        xs: "var(--radius-xs)",
        sm: "var(--radius-sm)",
        md: "var(--radius-md)",
        lg: "var(--radius-lg)",
        xl: "var(--radius-xl)",
        "2xl": "var(--radius-2xl)",
        pill: "var(--radius-pill)",
        full: "var(--radius-full)",
      },
      fontFamily: {
        display: "var(--font-display)",
        body: "var(--font-body)",
        amount: "var(--font-amount)",
      },
      boxShadow: {
        xs: "var(--shadow-xs)",
        sm: "var(--shadow-sm)",
        md: "var(--shadow-md)",
        lg: "var(--shadow-lg)",
        brand: "var(--shadow-brand)",
        fab: "var(--shadow-fab)",
      },
      maxWidth: {
        content: "1180px",
      },
    },
  },
  plugins: [],
};
export default config;
