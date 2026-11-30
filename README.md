# 🇬🇭 SkillsConnect Ghana

**SkillsConnect Ghana** is a full-stack web marketplace that connects verified Ghanaian artisans — electricians, plumbers, carpenters, tailors, mechanics, beauticians, and more — with customers across all 16 regions of Ghana.

The platform provides AI-powered artisan matching, direct enquiries, Paystack Mobile Money & Card payments, customer reviews, and a full admin control panel.

🌐 **Live:** [https://skillsconnect-ghana.vercel.app](https://skillsconnect-ghana.vercel.app)  
📂 **GitHub:** [Jesse123272/skillsconnect-ghana](https://github.com/Jesse123272/skillsconnect-ghana)

---

## ✨ Features

### 👤 For Customers
- **Artisan Directory** — Search by trade, region, district, rating, and keywords
- **AI Matchmaker** — Describe your project in natural language for instant AI-recommended artisans
- **Nearby Search** — GPS-based discovery of artisans closest to your location
- **Enquiries & Messaging** — Send job requests and communicate directly with artisans
- **Secure Payments** — Pay via Paystack (MTN MoMo, Telecel Cash, AT Money, Bank Cards)
- **Ratings & Reviews** — Rate completed jobs and read authentic verified feedback
- **Save Artisans** — Bookmark favourite professionals for quick access

### 🔧 For Artisans
- **Profile & Portfolio** — Showcase trade skills, experience, service areas, and work photos
- **Enquiry Management** — Receive job requests, update status, and chat with clients
- **Earnings Tracking** — View received payments and transaction records
- **Verification Badge** — Build trust through admin-verified profile approval
- **Guarantors / References** — Add professional references to strengthen credibility

### 🛡️ For Administrators
- **Dashboard & Analytics** — Platform metrics, monthly charts, and activity logs
- **Artisan Approval** — Review and approve artisan profiles before they go live
- **User Management** — Activate, deactivate, and manage all accounts
- **Category Management** — Add, edit, and toggle the 20 trade categories
- **Reviews & Reports** — Moderate reviews, generate analytics reports

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | [Next.js 16](https://nextjs.org/) (App Router) + [React 19](https://react.dev/) |
| Styling | Bootstrap 5, Tailwind CSS 4, Poppins, Font Awesome 6 |
| Database | [Supabase](https://supabase.com/) (PostgreSQL) · SQLite fallback for local dev |
| DB Driver | [`pg`](https://node-postgres.com/) (node-postgres) |
| Auth | Custom JWT (`jose`, `bcryptjs`) with HTTP-only cookies |
| Payments | [Paystack](https://paystack.com/) Ghana (Mobile Money + Cards) |
| AI | Google Gemini API (`@google/genai`) |
| Hosting | [Vercel](https://vercel.com/) (serverless, Node 24) |
| Email | Zoho Mail SMTP (`nodemailer`) |
| File Storage | [Vercel Blob](https://vercel.com/docs/storage/vercel-blob) |

---

## 🚀 Getting Started (Local Development)

### Prerequisites

- **Node.js v20 LTS** — `nvm install 20 && nvm use 20`
  > Node v22+ has a known DNS parsing bug with Supabase pooler usernames. Use v20.
- **npm v10+**
- A free [Supabase](https://supabase.com/) account

### 1. Clone the repository

```bash
git clone https://github.com/Jesse123272/skillsconnect-ghana.git
cd skillsconnect-ghana
```

### 2. Install dependencies

```bash
npm install
```

### 3. Set up Supabase

1. Create a free project at [supabase.com](https://supabase.com)
2. In your project, go to **SQL Editor**
3. Paste and run the entire contents of `database/skillsconnect_postgres.sql`  
   This creates all tables, indexes, 20 trade categories, and the default admin account.
4. Go to **Project Settings → Database → Connection string → URI** and copy the URI.
5. Go to **Project Settings → Database → Connection pooling** and note your pooler host (e.g. `aws-0-eu-west-1.pooler.supabase.com`).

### 4. Configure environment variables

Copy the example file and fill in your values:

```bash
cp .env.example .env.local
```

`.env.local` template:

```env
# ── Database (Supabase) ────────────────────────────────────────────
DATABASE_URL="postgresql://postgres:[YOUR-PASSWORD]@db.[PROJECT-REF].supabase.co:5432/postgres"
SUPABASE_POOLER_URL="postgresql://postgres.[PROJECT-REF]:[YOUR-PASSWORD]@aws-0-[REGION].pooler.supabase.com:6543/postgres"
SUPABASE_POOLER_HOST="aws-0-[YOUR-REGION].pooler.supabase.com"
USE_SQLITE="false"

# ── Authentication ─────────────────────────────────────────────────
JWT_SECRET="your-secret-at-least-32-characters-long"
JWT_EXPIRES_IN="90d"
APP_URL="http://localhost:3000"
NEXT_PUBLIC_SITE_URL="http://localhost:3000"

# ── Paystack (Ghana payments) ──────────────────────────────────────
PAYSTACK_SECRET_KEY="sk_live_xxxx"
PAYSTACK_PUBLIC_KEY="pk_live_xxxx"
NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY="pk_live_xxxx"

# ── Google Gemini AI ───────────────────────────────────────────────
GEMINI_API_KEY="your-gemini-api-key"

# ── Email (Zoho Mail SMTP) ─────────────────────────────────────────
EMAIL_HOST="smtp.zoho.com"
EMAIL_PORT="587"
EMAIL_USER="your@zohomail.com"
EMAIL_PASS="your-zoho-app-password"
EMAIL_FROM="SkillsConnect Ghana <your@zohomail.com>"

# ── Vercel Blob (file uploads) ────────────────────────────────────
BLOB_READ_WRITE_TOKEN="vercel_blob_rw_xxxx"
```

> Never commit `.env.local` to git — it's already in `.gitignore`.

### 5. Run the development server

```bash
npm run dev -- --webpack
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

> **Why `--webpack`?** Next.js 16 defaults to Turbopack in dev. This project has a custom webpack config — the flag keeps dev and build behaviour consistent.

---

## 🔑 Admin Access

After running the SQL schema, an admin account is created automatically. **Change the password immediately after first login.**

| Field | Value |
|---|---|
| Login URL | `/admin/login` |
| Email | `admin@skillsconnect.gh` |
| Default password | *(set during schema setup — see `database/skillsconnect_postgres.sql`)* |

---

## 🗄️ Database

The project uses **Supabase (PostgreSQL)** as its primary database.

| File | Purpose |
|---|---|
| `database/skillsconnect_postgres.sql` | Full PostgreSQL schema — run this in Supabase SQL Editor |
| `database/skillsconnect.sql` | Legacy MySQL/SQLite schema (local dev fallback reference) |

**Without a Supabase connection** (`USE_SQLITE=true`), the app falls back to SQLite automatically — useful for quick local testing without any database setup.

### Key tables

| Table | Description |
|---|---|
| `users` | Customers, artisans, and admins |
| `categories` | 20 trade categories (pre-seeded) |
| `artisan_profiles` | Artisan profile data, ratings, verification status |
| `enquiries` | Job requests between customers and artisans |
| `enquiry_messages` | Threaded conversation per enquiry |
| `reviews` | Verified customer ratings and feedback |
| `transactions` | Paystack payment records |
| `notifications` | In-app notification system |
| `portfolio_items` | Artisan work portfolio images |
| `saved_artisans` | Customer bookmarked artisans |
| `testimonials` | Platform-wide testimonials |
| `guarantors` | Artisan professional references |
| `activity_logs` | Admin audit trail |
| `job_milestones` | Job stage tracking per enquiry |

---

## 🌍 Deploying to Vercel

The GitHub repo is linked to Vercel — every push to `master` triggers an automatic deployment.

### Environment variables on Vercel

Go to [Vercel Dashboard](https://vercel.com/dashboard) → your project → **Settings → Environment Variables** and add:

| Variable | Required | Description |
|---|---|---|
| `DATABASE_URL` | ✅ | Supabase direct PostgreSQL URI |
| `SUPABASE_POOLER_URL` | ✅ | Supabase transaction pooler URI (port 6543) |
| `SUPABASE_POOLER_HOST` | ✅ | Pooler hostname (e.g. `aws-0-eu-west-1.pooler.supabase.com`) |
| `USE_SQLITE` | ✅ | Set to `false` |
| `JWT_SECRET` | ✅ | Minimum 32 characters, random string |
| `JWT_EXPIRES_IN` | ✅ | e.g. `90d` |
| `APP_URL` | ✅ | Your Vercel production URL |
| `NEXT_PUBLIC_SITE_URL` | ✅ | Same as `APP_URL` |
| `PAYSTACK_SECRET_KEY` | ✅ | Paystack live secret key |
| `PAYSTACK_PUBLIC_KEY` | ✅ | Paystack live public key |
| `NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY` | ✅ | Same as `PAYSTACK_PUBLIC_KEY` |
| `GEMINI_API_KEY` | ✅ | Google AI Studio API key |
| `EMAIL_HOST` | ✅ | SMTP host |
| `EMAIL_PORT` | ✅ | Usually `587` |
| `EMAIL_USER` | ✅ | SMTP username / email |
| `EMAIL_PASS` | ✅ | SMTP password or app password |
| `EMAIL_FROM` | ✅ | Sender display name + email |
| `BLOB_READ_WRITE_TOKEN` | ✅ | Vercel Blob token for file uploads |

> `SUPABASE_POOLER_IPS` is only needed for local dev on certain networks — not required on Vercel.

---

## 📜 Scripts

| Command | Description |
|---|---|
| `npm run dev -- --webpack` | Start development server on port 3000 |
| `npm run build -- --webpack` | Build optimised production bundle |
| `npm start` | Start production server |
| `npm run lint` | Run ESLint |
| `npm test` | Run test suite |

---

## 🏥 Health Check

The API exposes a health endpoint that verifies database connectivity:

```
GET /api/healthz
```

Returns Node version, environment, and a live Supabase query result. Useful for diagnosing deployment issues.

---

## 📁 Project Structure

```
skillsconnect-ghana/
├── app/
│   ├── api/                        # All API route handlers
│   │   ├── admin/                  # Admin-only endpoints
│   │   ├── artisans/               # Artisan directory & profile APIs
│   │   ├── auth/                   # Login, register, logout, verify
│   │   ├── categories/             # Trade category listing
│   │   ├── enquiries/              # Job enquiry management
│   │   ├── payments/               # Paystack integration
│   │   ├── reviews/                # Review submission & listing
│   │   └── ...                     # Contact, notifications, uploads, etc.
│   ├── admin/login/                # Admin login page
│   ├── artisan/[id]/               # Public artisan profile
│   ├── browse/                     # Artisan directory with filters
│   ├── dashboard/                  # Role-based dashboards (customer/artisan/admin)
│   ├── login/ register/            # Auth pages
│   ├── layout.js                   # Root layout + design system
│   └── page.js                     # Homepage
├── components/                     # Reusable UI components
├── context/                        # React Context (AuthContext)
├── database/
│   ├── skillsconnect_postgres.sql  # PostgreSQL schema (Supabase) ← run this
│   └── skillsconnect.sql           # Legacy MySQL/SQLite schema
├── lib/
│   ├── db.js                       # Database layer (pg + SQLite fallback)
│   ├── auth.js                     # JWT helpers
│   ├── mailer.js                   # Email via SMTP
│   ├── security.js                 # Input sanitisation helpers
│   └── sqlite-fallback.mjs         # Local SQLite fallback engine
├── public/                         # Static assets, icons, manifest
├── .env.example                    # Environment variable template
├── next.config.js                  # Next.js configuration
└── README.md                       # This file
```

---

## 🔒 Security Notes

- All API secrets are server-side only — never exposed to the browser
- Passwords hashed with `bcryptjs` (12 rounds)
- Authentication via HTTP-only, SameSite-strict JWT cookies
- All user input sanitised before database queries
- SQL injection prevented via parameterised queries throughout
- Admin routes protected by role-based middleware

---

## 👥 Contributors

| Name | Role |
|---|---|
| Kojo Asirifi Nyarko | Lead Developer |
| Agyepong Felix Okoree | Product Designer |
| Richmond Nkansah | Backend Engineer |

---

## 📫 Contact

- **Email:** skillsconnectgh@zohomail.com
- **Phone:** +233 530 600 127
- **Location:** Accra, Greater Accra, Ghana
- **Support:** [Contact form](https://skillsconnect-ghana.vercel.app/contact)

---

## 📄 License

This project is licensed under the **MIT License**.
