# IronLedger

IronLedger is a lightweight, multi-sector inventory and stock tracking web application built with **React**, **TypeScript**, **Vite**, and **Tailwind CSS**, with an optional **Supabase (PostgreSQL + RLS)** backend schema.

It starts with a simple 3-step setup where you enter your business details, pick your business type (stationery, cafe, boutique, electronics, market, cosmetics, hardware, or empty custom catalog), and choose the starter products you want ready right away.

## Features

- **Account & Business Onboarding** — Enter business details, choose currency (`TRY`, `USD`, `EUR`), pick a sector preset, and select starter products.
- **Sector Presets** — Ready-to-use catalogs, categories, suppliers, and warehouses for 8 business types. Switch sectors anytime from Settings.
- **Overview Dashboard** — Total stock value, estimated retail value, average profit margin, low/out-of-stock counters, category value bar chart, stock health chart, and recent activity.
- **Product Management** — Add, edit, delete (with confirmation), filter by category/status, search by code/name/barcode, inline `+` / `-` stock adjustments, product detail modal with warehouse breakdown & history, and printable barcode labels (`@media print`).
- **CSV Import & Export** — Bulk import products from CSV (comma or semicolon separated) and export both products and stock movements to CSV.
- **Stock Movements** — Record `in`, `out`, `transfer`, and `adjustment` entries with insufficient-stock checks and automatic alert updates.
- **Purchase Orders** — Create orders manually or directly from low-stock alerts, update status (`draft` → `ordered` → `received` / `cancelled`), and automatically add received items into warehouse stock.
- **Warehouses & Suppliers** — Track warehouse capacity, stock value per location, and supplier lead times.
- **Light / Dark Theme & Bilingual UI** — Switch seamlessly between Light/Dark mode and Turkish (`TR`) / English (`EN`). Preferences are persisted locally.

## Tech Stack

- **Frontend:** React 19, TypeScript, Vite 6, Tailwind CSS 4, Recharts, Lucide React
- **Storage:** Browser `localStorage` out of the box (optional Supabase Postgres migration included)
- **Database Schema (Optional):** `supabase/migrations/202612260001_initial_schema.sql` with Row-Level Security (RLS) policies and atomic `record_stock_movement` RPC

## Getting Started

### Prerequisites

- Node.js 18+

### Install & Run

```bash
npm install
npm run dev
```

On Windows PowerShell if script execution is restricted:

```powershell
npm.cmd install
npm.cmd run dev
```

Or simply double-click **`baslat.bat`** on Windows to install dependencies (if missing), start the dev server, and open the app in your browser automatically.

### Production Build

```bash
npm run build
```

## Optional Supabase Setup

By default, IronLedger runs locally using `localStorage`. To connect a Supabase project:

1. Copy `.env.example` to `.env.local` and fill in your credentials:

```env
VITE_SUPABASE_URL=https://<project-ref>.supabase.co
VITE_SUPABASE_ANON_KEY=<publishable-key>
```

2. Run `supabase/migrations/202612260001_initial_schema.sql` and `supabase/seed.sql` in the Supabase SQL Editor or via the Supabase CLI.

## Project Structure

```text
├── baslat.bat                        # One-click Windows launcher
├── supabase/
│   ├── migrations/
│   │   └── 202612260001_initial_schema.sql
│   └── seed.sql
└── src/
    ├── App.tsx                       # App shell, theme/lang state, modals
    ├── index.css                     # Tailwind setup, dark mode, @media print label styles
    ├── types/inventory.ts            # Shared TypeScript interfaces
    ├── lib/
    │   ├── automation.ts             # KPI, margin, reorder & alert reconciliation
    │   ├── format.ts                 # Currency, date, number & CSV export helpers
    │   ├── i18n.ts                   # Turkish / English translations
    │   └── supabase.ts               # Optional Supabase client configuration
    ├── data/
    │   ├── sectorPresets.ts          # Sector definitions and starter product catalogs
    │   └── inventoryStore.ts         # State management and localStorage persistence
    └── components/
        ├── OnboardingWizard.tsx      # 3-step account & sector setup
        ├── Sidebar.tsx               # Navigation and active business card
        ├── TopBar.tsx                # Search, TR/EN toggle, Light/Dark toggle, quick actions
        ├── DashboardView.tsx         # KPIs, charts, alerts & recent activity
        ├── ProductsView.tsx          # Catalog, quick +/-, CSV import/export, detail & labels
        ├── MovementsView.tsx         # Stock movement ledger & CSV export
        ├── PurchaseOrdersView.tsx    # Manual/auto POs and receiving workflow
        ├── AlertsView.tsx            # Low & out-of-stock tracking
        ├── WarehousesView.tsx        # Warehouses & suppliers
        ├── SettingsView.tsx          # Account, theme/lang, sector switcher, reset
        └── Modal.tsx                 # Reusable modal component
```

## License

MIT
