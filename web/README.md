# SpendFlow — Web

A responsive Next.js web client for SpendFlow that talks to the same FastAPI
backend as the Flutter app. Works as a desktop app (sidebar + multi-column) and
a mobile web app (bottom nav + FAB), sharing one design system.

## Stack

- **Next.js 14** (App Router) + **TypeScript**
- **Tailwind CSS**, themed entirely from the SpendFlow design tokens (`globals.css`)
- **next/font** self-hosted Poppins + Inter; Material Symbols Rounded for icons
- No chart library — the donut is hand-built SVG, the trend is CSS bars
- Client-side auth: access token in memory + `localStorage`, refresh token in
  `localStorage`, with a fetch wrapper that refreshes on 401

## Prerequisites

- Node 18.18+ (built/tested on Node 22)
- The SpendFlow backend running and reachable (CORS is already enabled there)

## Run

```bash
cd web
npm install
cp .env.local.example .env.local   # adjust the URL if your backend isn't on :8000
npm run dev                        # http://localhost:3000
```

Make sure the backend is up first:

```bash
cd ../backend
uvicorn app.main:app --reload      # http://localhost:8000
```

In dev the backend prints the login PIN to its console (no real email is sent),
so you can sign up on the web app, copy the 6-digit PIN from the backend logs,
and log in.

## Build

```bash
npm run build
npm run start    # serves the production build on :3000
```

## Configuration

| Variable | Purpose | Default |
| --- | --- | --- |
| `NEXT_PUBLIC_API_BASE_URL` | Backend base URL incl. `/api/v1` | `http://localhost:8000/api/v1` |

## Project structure

```
src/
  app/
    (auth)/         login, signup, pin-sent, forgot-pin  (+ centered layout)
    (app)/          dashboard, history, settings          (+ AppShell layout)
    layout.tsx      fonts, Material Symbols, <Providers>
    globals.css     design tokens as CSS variables + base styles
  components/
    ui/             Button, Card, Input, AmountText, Feedback, PinInput, Icon
    expense/        Category, ExpenseRow, BudgetProgress, AddExpenseModal
    charts/         DonutChart (SVG), TrendBars (CSS)
    shell/          AppShell (sidebar + bottom nav + FAB), LogoMark
  context/          auth-context, refresh-context
  lib/              api, token-store, types, format, use-async
```

## Responsive behavior

- **>= 768px (md):** persistent left sidebar (logo, nav, Add-expense, profile),
  multi-column dashboard and history (content + sticky aside).
- **< 768px:** sticky top bar, single-column content, fixed bottom nav with a
  center FAB to add an expense. The add-expense modal becomes a bottom sheet.

## Security note

Tokens live in `localStorage`, which keeps the client simple but is readable by
any script on the page (an XSS risk). To harden for production, add a thin
Next.js route-handler BFF that proxies the backend and stores tokens in
`httpOnly` cookies, so the browser JS never touches the raw tokens.
