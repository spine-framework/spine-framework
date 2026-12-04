---
describes:
  commit: docs-baseline-0.6.1
  version: "pre-0.6.1"
  note: "pre-contract docs snapshot archived 2026-07-28; see git history for provenance"
---

# Spine Framework Installation Guide

## Quick Start

```bash
# 1. Create a new project directory
mkdir my-spine-app && cd my-spine-app

# 2. Install the framework
npm install spine-framework@next

# 3. Initialize the project
npx spine-cli init

# 4. Start development
npm run dev
```

## Prerequisites

- Node.js 18+ and npm
- PostgreSQL 14+ (local or hosted)
- Supabase account (for hosted database/auth)

## Installation Methods

### Method 1: npm init (Recommended)

```bash
npm init spine-framework@next
```

This interactive wizard will:
- Set up the project structure
- Configure environment variables
- Install default apps (optional)

### Method 2: Manual Setup

1. **Install the framework package:**
   ```bash
   npm install spine-framework@next
   ```

2. **Copy framework files:**
   ```bash
   cp -r node_modules/spine-framework/.framework ./.framework
   cp -r node_modules/spine-framework/custom ./custom
   ```

3. **Configure environment:**
   ```bash
   cp .framework/.env.example .env
   # Edit .env with your Supabase credentials
   ```

4. **Apply database migrations:**
   ```bash
   npx spine-cli db:migrate
   ```

5. **Start development:**
   ```bash
   npm run dev
   ```

## Installing Apps

### Install from npm

```bash
npm install spine-framework-portal@next
npx spine-cli app:install portal
```

### Install from local package

```bash
npx spine-cli app:install ./custom/npm/my-app
```

## Configuration

### Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `VITE_SUPABASE_URL` | Supabase project URL | Yes |
| `VITE_SUPABASE_ANON_KEY` | Supabase anon key | Yes |
| `VITE_SUPABASE_SERVICE_ROLE_KEY` | Service role key | For admin ops |
| `VITE_API_BASE_URL` | Edge functions URL | Yes |

### Database Setup

1. Create a Supabase project
2. Run migrations: `npx spine-cli db:migrate`
3. Apply seed data: `npx spine-cli db:seed`

## Project Structure

```
my-spine-app/
├── .framework/          # Framework code (read-only)
│   ├── src/
│   ├── migrations/
│   └── scripts/
├── custom/             # Your custom code
│   ├── apps/
│   ├── components/
│   ├── functions/
│   └── migrations/
├── docs/               # Documentation
├── supabase/           # Supabase config
├── .env               # Environment variables
└── package.json
```

## Verification

After installation, verify everything works:

```bash
# Check CLI
npx spine-cli --version

# Check database connection
npx spine-cli db:status

# Run health check
npm run health-check
```

## Troubleshooting

### Database Connection Issues

- Verify `VITE_SUPABASE_URL` is correct
- Check that migrations have been applied
- Ensure RLS policies are enabled

### Build Errors

- Clear `node_modules` and reinstall
- Run `npm run build:clean` to reset build cache

### App Installation Failures

- Check that the app package is compatible
- Verify no conflicting route prefixes exist

## Next Steps

- [Create your first app](dev-guides/01-create-an-app.md)
- [Read the architecture overview](ARCHITECTURE.md)
- [Explore the API reference](spine-core--api-reference.md)
