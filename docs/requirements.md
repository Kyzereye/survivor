# Survivor League App — Requirements & Features

**Purpose:** Manage a survivor-style American football league (pick one team per week; if they lose, you’re out). Designed so it can later support other team sports with survivor leagues.

**Platforms:** Desktop web app first; mobile app later (shared backend and API).

---

## Technical direction & stack

**Order of delivery** — Build the **desktop web app first**. Design the backend as an **API** (REST or similar) so that when you add a mobile app later, it can use the same API; avoid logic that only lives in the web UI.

**Database** — Yes, you need a database for member signup, profiles, leagues, picks, and settings. **MySQL** is the chosen database. Use it as the single source of truth for users, players (including non-members), leagues, weeks, games, picks, and league settings.

**Recommended approach**

1. **API-first backend** — One backend service that exposes HTTP APIs for auth, profile, leagues, picks, admin, etc. The desktop web app calls these APIs. Later, the mobile app calls the same APIs. No business logic in the frontend beyond validation and UX.
2. **Separate frontend** — Desktop web UI (HTML/JS or a framework) that talks to the backend over the API. Keeps web and future mobile as thin clients.
3. **MySQL** — Use an ORM or query builder (e.g. Prisma, TypeORM, Sequelize, or raw driver with parameterized queries) for schema, migrations, and safe queries. Plan tables for: users, players (non-member), leagues, league_settings, seasons, weeks, games, teams, picks, and any audit/notification tables.

**Language and framework options (no code yet — choose when you start)**

- **Backend (API + DB)**  
  - **Node.js (TypeScript)** — Same language as typical frontend; great for JWT, async I/O, and JSON APIs. Use Express, Fastify, or NestJS. Works well with MySQL (e.g. Prisma, TypeORM, Sequelize).  
  - **Python** — FastAPI or Django REST: fast to build, strong ecosystem, good for CRUD and auth. Use SQLAlchemy or Django ORM with MySQL.  
  - **PHP** — Laravel or Slim with MySQL is a natural fit if you prefer PHP; built-in auth and DB tooling.  
  - **Go** — Good performance and single binary; use Gin or Echo + a MySQL driver or GORM if you want a smaller, fast backend.

- **Frontend (desktop web)**  
  - **React, Vue, or Svelte** — Component-based UI; call the backend API for all data. React has the largest ecosystem; Vue and Svelte are simpler.  
  - **Next.js (React)** or **Nuxt (Vue)** — If you want server-side rendering or hybrid static/API routes, these work well and still call your backend API for data.

**Recommendation in one sentence** — A **Node.js (TypeScript)** or **Python (FastAPI)** backend with **MySQL** and a **React or Vue** frontend that consumes a REST API gives you a clean path to add a mobile app later without rewriting the backend. Pick the language you are most productive in for the backend; the important part is keeping the API clear and the database in MySQL.

**Chosen stack (decided)**

| Layer        | Choice           | Notes |
|-------------|------------------|--------|
| **Web UI**  | **React**        | Desktop web app; component-based, calls backend API. |
| **Mobile**  | **React Native** | When you add a mobile app later; same API as web, shared React ecosystem and skills. |
| **Backend** | **Node.js**      | API server (Express, Fastify, or similar); JWT, bcrypt, REST. |
| **Database**| **MySQL**        | As above. |
| **DB access** | **Sequelize**  | ORM/query building, migrations, and models for Node + MySQL. |

This is a consistent stack: one language (JavaScript/TypeScript) across backend, web, and mobile; one API for both clients; Sequelize is mature, well-documented, and fits Node + MySQL. TypeScript on the backend and in React is recommended but optional. No code changed yet.

---

## 1. Authentication & Authorization

- **Account registration** — Sign up with email (and optionally phone).
- **Authentication** — Login with email + password.
- **Authorization** — Role-based access: **Member**, **Admin** (and optionally **Super Admin**).
- **Password hashing** — bcrypt (or equivalent) for storing passwords.
- **Sessions / API auth** — JWT (access + optional refresh tokens).
- **Email verification** — Verify email on signup (link or code); optionally restrict actions until verified.
- **Password reset** — Forgot-password flow (email link or code) from profile/settings.

---

## 2. User Profile & Account

- **User profile page** — View and edit:
  - Display name / nickname
  - Email (with verification after change)
  - Phone number (optional)
  - Avatar/photo (optional)
- **Password management** — Change password when logged in (current password required).
- **Email & phone** — Add/edit/remove email and phone; re-verify email when changed.
- **Communication preferences**
  - **Email opt-in** — Receive league messages and updates (on/off).
  - **SMS opt-in** — Receive messages and updates via text (only if phone number provided); on/off.

---

## 3. League & Season

- **League** — One league per “season” or ongoing league; name, sport, season dates.
- **Season / schedule** — For American football: weeks (e.g. NFL Week 1–18); each week has a list of games/teams.
- **Teams** — Master list of teams (NFL or configurable); used in schedule and picks.
- **Games per week** — Define which teams are playing each week; members pick one team per week from that set.

**Players who are not members** — Some people may not want to join the website; that is fine. They submit their picks by email (or other means) as in past years. The app must support them as **players** in the league without requiring an account:
- Admin can **add these participants as players** (e.g. name, contact email for identification only — no login).
- Admin can **enter or edit their picks** on their behalf (e.g. when the player emails their weekly pick).
- Standings, survivor count, and dashboard include both registered members and these non-member players so the league view is complete.

*Future:* Same concepts can map to other sports (e.g. NBA, NHL) with “weeks” or “rounds”.

---

## 3a. League Rules & Guidelines

League and team rules **guide** behavior but are not hard-coded constraints. The app should support different league styles and grow over time (e.g. more sports, more rule options). Implementation should follow these rules as configurable guidelines, not as the only way the app can work.

**Admin League Settings page** — Admins must be able to update league-level settings that reflect their rules. These settings drive how picks, standings, and validation behave.

**Example: team reuse per season**

- **One pick per team per season** — A member may select each team at most once for the entire season (once used, that team cannot be picked again).
- **Any team each week** — A member may pick any team playing that week, even if they have already picked that team in a prior week.

The app must support both modes via a **league setting** (e.g. “Allow picking the same team more than once per season” — on/off). Default can be either; admin chooses per league.

**Placeholder: your league’s team rules**

*(Add your specific team rules below when you have them. The app will use the Admin League Settings page to configure behavior that aligns with these rules.)*

- *(To be filled in — e.g. tie-breakers, late pick policy, what counts as a “loss”, bye weeks, etc.)*

---

## 4. Picks (Member)

- **Pick one team per week** — Per member, one pick per week. Whether a team can be picked again in later weeks is controlled by **league settings** (see §3a).
- **Team selection UI** — Dropdown (or equivalent) of teams playing that week. If “no repeat per season” is enabled, show which teams the user has already used and exclude them from the list (or grey out).
- **Confirm / verify picks** — Explicit “Submit” or “Confirm” so the user verifies before lock.
- **Lock time** — Picks close at a set time (e.g. kickoff of first game of the week); no edits after lock (except admin override).
- **Email/SMS notifications (picks)**
  - “Picks open” for the week.
  - “1 hour until picks close” reminder.
  - “Picks are now closed.”
  - “Receipt” — confirmation of selections for that week (email and/or SMS per preferences).

---

## 5. Dashboard & League Status

A **dashboard** (or league-status view) where users can see the current state of the league at a glance. Visibility follows league settings (e.g. stats visible to all).

- **Survivor count** — Number of people still in the league vs. total participants (members + non-member players who signed up).
- **This week’s results** — For the current (or selected) week: number of **winning** picks and number of **losing** picks (and optionally who won/lost, if shown per league settings).
- **Charts / visuals** — At least one chart or visual to summarize league status (e.g. bar chart of “still in” vs “out”, or trend of survivors by week, or distribution of picks by team for the week). Exact chart type can be chosen in implementation; the goal is a quick, scannable view.
- **Context** — Current week, lock status (picks open / closed), and link to make or view picks and full standings as needed.

---

## 6. Standings & Stats

- **League stats (toggleable by league/admin)**  
  - **Picks by team** — Count of picks per team for the week (or season).
  - **Survivor count** — “X still alive out of Y who signed up” (and who’s out). Count includes both members and non-member players.
- **Member view** — See own picks history; see standing (alive/out, weeks survived).
- **Leaderboard** — Who’s still in; optional: tie-breakers, “last man standing” highlight.

---

## 7. Admin

- **Admin-only area** — Separate UI/section for admins.
- **User management**
  - View/list users; search/filter.
  - Edit user info (name, email, phone, roles).
  - Add user (create account for someone, e.g. late entry).
  - Deactivate/disable user — “User declines use of application” or removed from league; they can’t log in or make picks.
- **Non-member players (email-only participants)**
  - **Add player** — Admin can add a participant who is not a member (no website account). Provide at least a display name; optionally store an email for reference (e.g. where they send picks). They appear in the league roster and standings.
  - **Add/enter picks for non-member** — Admin can submit or edit picks for that player (e.g. when the player emails their weekly pick), same as late entry or correction for members. League rules (e.g. team reuse) apply.
- **Picks overrides**
  - **Late entry** — Admin can add a user and submit/backfill picks for past weeks (within league rules).
  - **Edit picks** — Admin-only ability to change a user’s pick (or a non-member player’s pick) for a week (e.g. correction, special case) before or after lock.
- **League/schedule** — Create or edit league, weeks, games, lock times.
- **League settings (rules) page** — Admin-only page to configure options that implement league rules (e.g. “Allow same team more than once per season”, lock-time defaults, tie-breaker options, visibility of stats). These settings are the source of truth for pick validation and member-facing behavior; see §3a.
- **Notifications** — Send league-wide email or SMS (respecting opt-ins).

---

## 8. Features You May Want to Add

- **Invite / join flow** — Invite link or join code so members can join the right league.
- **Multiple leagues** — One user can be in several leagues (e.g. “Family League”, “Office League”).
- **League settings** — Name, sport, season dates, lock time default, whether stats are visible to all, **team-reuse rule** (same team once per season vs. any team each week), and other rule-driven options (see §3a).
- **Pick history & audit** — Log of who picked what and when (and any admin edits) for disputes.
- **Tie-breaker rules** — How to decide winner if multiple people survive to the end (e.g. total points, random).
- **Recovery** — “Double elimination” or “second chance” league variant (optional, later).
- **Mobile** — Responsive web and/or native app; push notifications for “picks open / closing soon”.
- **Accessibility** — WCAG-friendly so everyone can use web and mobile.
- **Legal / compliance** — Privacy policy, terms of use, and (if needed) consent for SMS (e.g. TCPA).

---

## 9. Non-Functional (Summary)

- **Security** — HTTPS, secure cookies, rate limiting, no secrets in client.
- **Availability** — Reliable around lock times (picks close).
- **Data** — Back up leagues, picks, and user data; consider export for commissioners.
- **No redundant or duplicate code** — If logic or a function is used in more than one place, extract it into a shared **service** (backend) or reusable module/component (frontend). One implementation, many call sites. Better for writing and maintenance; single place to fix and test.

---

## 10. Document History

| Date       | Change |
|-----------|--------|
| 2025-02-20 | Initial requirements draft (American football; web + mobile). |
| 2025-02-20 | Added §3a League rules & guidelines; league setting for team reuse per season; Admin League settings page; placeholder for team rules. |
| 2025-02-20 | Non-member players (email-only): admin can add players without accounts and enter their picks. New §5 Dashboard: league status, survivor count, winning/losing this week, charts. Renumbered sections. |
| 2025-02-20 | Technical direction: desktop web first, mobile later; MySQL as DB; API-first backend; language/stack options (Node/TS, Python, PHP, Go; React/Vue frontend). No code. |
| 2025-02-20 | Chosen stack: React (web), React Native (mobile later), Node (backend), Sequelize (MySQL). Documented in Technical direction. No code. |
| 2025-02-20 | Code principle: no redundant/duplicate code; reuse via services (backend) or shared modules/components (frontend). Added to §9 Non-Functional. No code. |

---

*You can refine this doc as you lock in stack (e.g. backend, DB, hosting) and add concrete “Definition of Done” per feature.*
