# BudgetMe

A responsive personal expense tracker built with Rails 8.1 and PostgreSQL.

## Requirements

- Ruby 3.4.4
- PostgreSQL 14+
- Bundler 2.6.7

## Setup

```sh
cp .env.example .env
# Add your local PostgreSQL password to .env
bin/setup
bin/rails db:seed
bin/dev
```

Open <http://localhost:3000>. The seed task creates `demo@budgetme.test` with password `password123`.

Local database credentials live in the ignored `.env` file. Alternatively, set `DATABASE_URL` before running setup.

## Test and quality checks

```sh
bin/rails test
bin/rubocop
bin/brakeman --no-pager
```

## Domain rules

- Every category, transaction, and budget belongs to one user.
- Transaction amounts are positive; `kind` records whether the amount is income or expense.
- One category can have one budget per calendar month.
- Categories that have transactions or budgets are retained to protect financial history.
