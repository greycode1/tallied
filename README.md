# Tallied

Production-grade small business financial management for teams. Track bank accounts, record income and expenses, send invoices, approve vendor bills, and run profit & loss reports — all scoped to your organization with role-based access.

---

## Table of contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Getting started](#getting-started)
- [How organizations work](#how-organizations-work)
- [Financial workflows](#financial-workflows)
- [Roles & permissions](#roles--permissions)
- [Using the app](#using-the-app)
- [Testing](#testing)
- [Linting & security](#linting--security)
- [Project structure](#project-structure)
- [Tech stack](#tech-stack)
- [Deployment](#deployment)

---

## Features

### Organizations & teams

- Multi-user organizations with five membership roles
- Sign up creates a user **and** a new organization in one step (optional business name on registration)
- All financial data is scoped to the active organization — users never see another org's records
- Organization profile: legal name, tax ID, default currency

### Accounts & transactions

- Account types: bank, cash, credit card, accounts receivable, accounts payable
- Live balances updated automatically when transactions are recorded
- Transaction types: **income**, **expense**, and **transfer** (between two accounts)
- Optional category and contact on each transaction
- Transaction ledger with filtering by account

### Contacts

- Customers and vendors with name, email, phone, and notes
- Customers are required for invoices; vendors can be linked to expenses

### Invoices

- Auto-generated invoice numbers (`INV-2026-0001`, sequential per year)
- Line items with quantity, unit price, and description
- Configurable tax rate; subtotal, tax, and total calculated automatically
- Statuses: draft, sent, paid, overdue, void
- **Mark as paid** records an income transaction and updates the selected account balance

### Expenses

- Receipt upload via Active Storage
- Approval workflow: pending → approved → paid (or rejected)
- **Approve** requires accountant-level access or above
- **Mark paid** records an expense transaction and debits the payment account

### Dashboard & reports

- **Dashboard:** cash on hand, outstanding invoices, pending expense approvals, monthly income vs expenses, recent transactions and invoices
- **Profit & Loss:** income and expenses grouped by category for any date range, with net profit

### Auth & authorization

- Devise sign up / sign in with styled pages
- Pundit policies on every resource — permissions derived from membership role

---

## Prerequisites

- **Ruby** 3.4+ (see `.ruby-version`)
- **PostgreSQL** 14+
- **Node not required** — uses importmap + Tailwind CSS via `tailwindcss-rails`

---

## Getting started

```bash
git clone <your-repo-url>
cd tallied
bundle install
bin/rails db:setup
bin/rails db:seed
bin/dev
```

Open **http://localhost:3000**

`bin/dev` starts the Rails server and Tailwind CSS watcher via Foreman (see `Procfile.dev`).

### Seed data

| Role  | Email               | Password      |
|-------|---------------------|---------------|
| Owner | `owner@tallied.app` | `password123` |

Seeds create **Acme Consulting** with:

- Two accounts (Business Checking $25,000, Petty Cash $500)
- Six categories (income and expense)
- One customer (Bright Labs) and one vendor (CloudHost Inc)
- Sample income and expense transactions

### Useful commands

```bash
bin/rails console            # Rails console
bin/rails db:reset           # Drop, recreate, migrate, and seed
bin/rails tailwindcss:build  # One-off CSS build
bin/rubocop                  # Lint (see Linting & security)
bin/rubocop -A               # Auto-correct safe offenses
bin/brakeman --no-pager      # Security scan
bin/rails test               # Unit / service tests
bin/rails test:system        # System tests
bin/ci                       # Full local CI pipeline
```

### Environment variables

No `.env` file is required for local development. Optional variables:

| Variable | Required | Description |
|----------|----------|-------------|
| `TALLIED_DATABASE_PASSWORD` | Production only | PostgreSQL password (see `config/database.yml`) |
| `RAILS_MASTER_KEY` | Production only | Decrypts `config/credentials.yml.enc` |
| `SOLID_QUEUE_IN_PUMA` | Optional | Run Solid Queue inside Puma in production |
| `CI` | CI only | Set by GitHub Actions to enable eager loading in test |

`dotenv-rails` is included for development and test if you add a `.env` file later.

---

## How organizations work

Every user belongs to one or more organizations through a **Membership**. On sign-in, the app loads the user's first organization (or the one stored in `session[:organization_id]`).

```
Sign up → User created → Organization created → Owner membership
                              ↓
                    session[:organization_id] set
                              ↓
              All queries scoped via Current.organization
```

Key objects:

| Object | Purpose |
|--------|---------|
| `Current.user` | Signed-in Devise user |
| `Current.organization` | Active org for this request |
| `Current.membership` | User's role within the active org |
| `OrganizationScoped` | Model concern — `belongs_to :organization`, `for_organization` scope |

Pundit receives `current_membership` (not the user directly), so authorization always reflects org-specific roles.

---

## Financial workflows

### Recording a transaction

```
User submits form → Transactions::Create
                          ↓
              Transaction saved (org-scoped)
                          ↓
         Balance updated on account(s)
              income:  +amount
              expense: -amount
              transfer: -source, +destination
```

Transactions are append-only in the UI (no edit/delete) to keep the ledger auditable.

### Invoice lifecycle

```
Create invoice (draft/sent) → line items + tax calculated
              ↓
    Outstanding on dashboard
              ↓
    Mark paid → Invoices::MarkPaid
              ↓
    Income transaction created → account balance increases
              ↓
         Invoice status: paid
```

### Expense lifecycle

```
Submit expense (pending) → optional receipt upload
              ↓
    Approve → Expenses::Approve (accountant+)
              ↓
    Mark paid → Expenses::MarkPaid
              ↓
    Expense transaction created → account balance decreases
              ↓
         Expense status: paid
```

### Service objects

| Service | Purpose |
|---------|---------|
| `Transactions::Create` | Records a transaction and updates account balances atomically |
| `Invoices::MarkPaid` | Marks invoice paid and records matching income |
| `Expenses::Approve` | Approves a pending expense |
| `Expenses::MarkPaid` | Pays an approved expense via `Transactions::Create` |

---

## Roles & permissions

| Role | Manage members | Write financials | Approve expenses | Typical use |
|------|----------------|------------------|------------------|-------------|
| **Owner** | Yes | Yes | Yes | Business owner |
| **Admin** | Yes | Yes | Yes | Office manager |
| **Accountant** | No | Yes | Yes | Bookkeeper |
| **Member** | No | Yes | No | Staff who log expenses |
| **Viewer** | No | No | No | Read-only stakeholder |

Policy defaults in `ApplicationPolicy`:

- **Index / show** — any member of the organization
- **Create / update** — roles with `can_write_financials?`
- **Destroy** — owner or admin only
- **Expense approve / mark paid** — `ExpensePolicy` requires `can_approve_expenses?`

---

## Using the app

### First-time sign up

1. Go to **Sign up**
2. Enter name, email, password, and optional business name
3. A new organization is created and you are assigned as **owner**
4. You land on the dashboard

### Day-to-day bookkeeping

1. **Accounts** — add bank/cash accounts with opening balances
2. **Categories** — set up income and expense categories for reporting
3. **Contacts** — add customers (for invoices) and vendors (for expenses)
4. **Transactions** — record income, expenses, or transfers
5. **Invoices** — bill customers; mark paid when payment arrives
6. **Expenses** — submit bills; approve and pay through the workflow
7. **Reports → Profit & Loss** — review performance for any period

### Demo walkthrough (seed account)

1. Sign in as `owner@tallied.app`
2. Open **Dashboard** — note cash on hand and recent activity
3. Browse **Transactions** — sample consulting income and hosting expense
4. Open **Invoices** or **Expenses** to see existing records
5. Visit **Profit & Loss** for the current month

---

## Testing

```bash
bin/rails test          # Unit and service tests
bin/rails test:system   # System tests (Capybara + rack_test driver)
```

**Unit / service coverage:**

| Test file | What it covers |
|-----------|----------------|
| `test/services/transactions/create_test.rb` | Income recording, transfers, balance updates |
| `test/services/invoices/mark_paid_test.rb` | Invoice payment and linked transaction |
| `test/services/expenses/mark_paid_test.rb` | Expense payment and balance debit |
| `test/models/membership_test.rb` | Role capability helpers |

**System test coverage:**

| Test file | What it covers |
|-----------|----------------|
| `test/system/app_flows_test.rb` | Accounts, transactions, invoices, expenses, P&L, mark invoice paid |
| `test/system/dashboard_test.rb` | Dashboard renders for signed-in user |
| `test/system/registrations_test.rb` | Sign up creates user and organization |

Tests run against PostgreSQL. No external API keys are required.

### Full local CI

`bin/ci` runs the complete pipeline defined in `config/ci.rb`:

1. `bin/setup --skip-server`
2. RuboCop
3. bundler-audit
4. importmap audit
5. Brakeman (`--exit-on-warn --exit-on-error`)
6. `bin/rails test`
7. `bin/rails test:system`
8. `db:seed:replant` in test environment

### GitHub Actions

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every push and pull request:

| Job | What it runs |
|-----|--------------|
| `scan_ruby` | Brakeman, bundler-audit |
| `scan_js` | importmap audit |
| `lint` | `rubocop -f github` |
| `test` | `rails test` |
| `system-test` | `rails test:system` |

---

## Linting & security

### RuboCop

Uses the [Rails Omakase](https://github.com/rails/rubocop-rails-omakase) style guide (Ruby 3.4).

```bash
bin/rubocop              # Check all files
bin/rubocop -A           # Auto-correct safe offenses
bin/rubocop app/models   # Lint a specific path
bin/rubocop -f github    # GitHub Actions format (used in CI)
```

| File | Purpose |
|------|---------|
| `.rubocop.yml` | Main config — inherits Omakase, targets Ruby 3.4 |
| `.ruby-version` | Ruby version (must match `TargetRubyVersion`) |

### Brakeman

Static security analysis for Rails controllers, models, and templates.

```bash
bin/brakeman --no-pager
```

Brakeman flags `account_id` and `category_id` in `permit` lists as potential mass-assignment risks. These are intentional — financial records require those associations and are always created within the current organization. Documented suppressions live in [`config/brakeman.ignore`](config/brakeman.ignore).

### Other security checks

- **bundler-audit** — scans the Gemfile.lock for gems with known CVEs
- **importmap audit** — checks pinned JavaScript packages for vulnerabilities

---

## Project structure

```
app/
├── controllers/
│   ├── users/registrations_controller.rb  # Sign up + org creation
│   ├── dashboard_controller.rb
│   ├── accounts_controller.rb
│   ├── transactions_controller.rb
│   ├── invoices_controller.rb
│   ├── expenses_controller.rb
│   ├── contacts_controller.rb
│   ├── categories_controller.rb
│   ├── organizations_controller.rb
│   └── reports_controller.rb
├── models/
│   ├── organization.rb, membership.rb, user.rb
│   ├── account.rb, transaction.rb, category.rb, contact.rb
│   ├── invoice.rb, invoice_line_item.rb, expense.rb
│   ├── current.rb                         # Request-scoped attributes
│   └── concerns/organization_scoped.rb
├── services/
│   ├── transactions/create.rb
│   ├── invoices/mark_paid.rb
│   └── expenses/approve.rb, mark_paid.rb
├── policies/                              # Pundit — one policy per resource
└── views/
    ├── layouts/application.html.erb       # Sidebar app shell
    ├── dashboard/, accounts/, transactions/, ...
    └── devise/                            # Styled auth pages

test/
├── system/          # End-to-end flows
├── services/        # Service object unit tests
└── models/          # Model unit tests

config/
├── ci.rb            # Local CI step definitions
├── brakeman.ignore  # Documented security scan suppressions
└── deploy.yml       # Kamal deployment config
```

### Main routes

| Path | Description |
|------|-------------|
| `/` | Dashboard |
| `/accounts` | Account list and CRUD |
| `/transactions` | Transaction ledger; record new transactions |
| `/categories` | Income and expense categories |
| `/contacts` | Customers and vendors |
| `/invoices` | Invoice list, create, edit, show |
| `/invoices/:id/mark_paid` | POST — record payment |
| `/expenses` | Expense list, create, edit, show |
| `/expenses/:id/approve` | POST — approve pending expense |
| `/expenses/:id/mark_paid` | POST — pay approved expense |
| `/reports/profit_and_loss` | P&L report with date range |
| `/organization/new` | Create organization (if user has none) |

### Background jobs

| Environment | Adapter | Notes |
|-------------|---------|-------|
| Development | `async` | Jobs run in-process |
| Test | `test` | Jobs enqueued; use `perform_enqueued_jobs` in tests |
| Production | `solid_queue` | Run `bin/jobs` or enable the Puma plugin |

Production uses Solid Queue with a dedicated queue database (see `config/queue.yml`).

---

## Tech stack

| Layer | Technology |
|-------|------------|
| Framework | Rails 8.1, Ruby 3.4 |
| Database | PostgreSQL |
| Frontend | Hotwire (Turbo + Stimulus), Tailwind CSS 4 |
| Auth | Devise |
| Authorization | Pundit |
| File uploads | Active Storage (expense receipts) |
| Jobs | Solid Queue (production), async (development) |
| Caching / Cable | Solid Cache, Solid Cable |
| Linting | RuboCop + rubocop-rails-omakase |
| Security | Brakeman, bundler-audit |
| Deployment | Kamal + Docker (included) |

---

## Deployment

The app ships with Kamal configuration in `config/deploy.yml` and a `Dockerfile`.

Before deploying:

1. Set production secrets (`RAILS_MASTER_KEY`, `TALLIED_DATABASE_PASSWORD`)
2. Configure your domain and registry in `config/deploy.yml`
3. Run Solid Queue workers in production (`bin/jobs` or the Puma plugin)
4. Configure Active Storage for receipt uploads in production (e.g. S3 via credentials)

```bash
kamal setup    # First deploy
kamal deploy   # Subsequent deploys
```

Health check endpoint: `GET /up` (Rails 8 built-in).

---

## License

Private / all rights reserved — update this section if you open-source the project.
