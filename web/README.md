# Survivor League — Desktop Web UI

React (TypeScript) frontend for the survivor league app. Built with Vite.

## Run

```bash
npm install
npm run dev
```

Open the URL shown (e.g. http://localhost:5173).

## Build

```bash
npm run build
npm run preview   # serve production build
```

## Structure

- **`src/api/`** — API client and auth API (single place for all backend calls).
- **`src/components/`** — Reusable UI (Layout, Button, ProtectedRoute).
- **`src/context/`** — AuthContext for login state and token.
- **`src/pages/`** — Route-level views: Home, Login, Register, Dashboard, Profile, Admin.

Login and register call the backend at `VITE_API_URL` or `/api`. Add a `.env` with `VITE_API_URL=http://localhost:YOUR_API_PORT` when the Node API is running.
