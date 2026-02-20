# Survivor League

Survivor-style American football league app: desktop web UI (React) + Node API + MySQL.

## Where things are

| Part | Location | Purpose |
|------|----------|---------|
| **Database schema + seed** | `sql_queries.sql` | Drop/create tables, insert NFL teams. Run against MySQL when you need to reset or update the DB. |
| **Backend (Node API)** | `backend/` | Express server, auth (JWT, bcrypt), Sequelize, MySQL. Serves `/api/auth/*` and `/api/health`. |
| **Frontend (React)** | `web/` | Vite + React + React Router. Login, register, dashboard, profile, admin shell. |

## Prerequisites

- **Node.js** (v18+)
- **MySQL** (database `survivor_league` created; run `sql_queries.sql` to create tables and seed teams)
- **npm** (or yarn/pnpm)

## 1. Database

Create the database and run the SQL file (from the `survivor` directory):

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS survivor_league;"
mysql -u root -p survivor_league < sql_queries.sql
```

Backend expects MySQL at `localhost:3306` by default. Override with env: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`.

## 2. Backend

From the **survivor** directory:

```bash
cd backend
npm install
```

Optional: create `backend/.env` for DB and JWT (see `backend/dist/config.js` for names: `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET`, `PORT`).

Start the API (runs on **port 3000** by default):

```bash
# If you have a "start" or "dev" script in backend/package.json:
npm run dev
# or
npm start

# If not, run the compiled app directly:
node dist/index.js
```

You should see: `Server listening on http://localhost:3000`. The backend mounts auth at `/api/auth` and has a health check at `/api/health`.

## 3. Frontend

From the **survivor** directory:

```bash
cd web
npm install
npm run dev
```

Vite will print a URL (e.g. **http://localhost:5173**). Open it in a browser.

So the app can call the API, set the base URL. In `web/` create a `.env` file:

```bash
VITE_API_URL=http://localhost:3000
```

Restart `npm run dev` after adding or changing `.env`. The web app uses this for all API requests (login, register, etc.).

## Quick start (two terminals)

**Terminal 1 — backend**

```bash
cd ~/Projects/survivor/backend
node dist/index.js
```

**Terminal 2 — frontend**

```bash
cd ~/Projects/survivor/web
# optional: echo 'VITE_API_URL=http://localhost:3000' > .env
npm run dev
```

Then open http://localhost:5173. You can register and log in; the backend will use the `survivor_league` database (tables must exist from `sql_queries.sql`).

## Notes

- Backend uses Sequelize; the current `User` model may not match the latest `sql_queries.sql` (e.g. `users` + `user_details`). If login/register fail or tables are missing, update the backend models/migrations to match the schema.
- First time: ensure MySQL is running and `survivor_league` exists and has been initialized with `sql_queries.sql`.
# survivor
