# Data model: users, user_details, and member vs non-member participants

## Your desired split

- **users** — Base table for login only. Minimal fields:
  - `id`
  - `email`
  - `password_hash` (encrypted)
  - `email_verified` (or similar)
  - `created_at`, `updated_at`
  - Nothing else that isn’t required for sign-in.

- **user_details** — Everything that isn’t login:
  - Links to user (and possibly league)
  - `display_name` / user name / avatar
  - `display_email` (or “contact email” for the league)
  - `phone`
  - League-related and profile fields (opt-ins, etc.)

So: one row in **users** = someone who can log in. **user_details** = their profile and league-related info.

The open design question: how do we represent **people who are in the league but don’t have an account** (email-only participants)? Below are several options with pros and cons.

---

## Option 1: Single “participants” table; member vs non-member by `user_id` (nullable)

One table that represents “everyone in the league.” Members have a link to `users`; non-members don’t.

- **participants**  
  - `id`  
  - `league_id`  
  - `user_id` (nullable)  
  - `display_name`  
  - `contact_email` (required when `user_id` is null; optional or redundant when `user_id` is set)  
  - any other league-specific fields (e.g. role in league)

**Rule:** If `user_id` is set → league **member** (has an account). If `user_id` is null → **non-member** (email-only); `display_name` and `contact_email` must be filled.

**Pros**
- One place for “who is in this league” — easy standings, survivor count, dashboard.
- Simple rule: `user_id` present = member, null = non-member.
- No fake or placeholder users.
- Picks table can reference `participant_id` only (one path for both).

**Cons**
- Two “sources” for contact info: for members you may use `users.email` (or user_details); for non-members you use `participants.contact_email`. Application must handle both.
- If a member’s display name is per-league, it lives in `participants`; if global, it might live in `user_details` — you choose one place and stay consistent.

---

## Option 2: “Guest” users — non-members are rows in `users` with a flag

Non-account holders are still rows in **users**, but they can’t log in (e.g. no password or a placeholder, and a flag like `is_guest` or `role = 'guest'`). **user_details** holds their league/profile info; they’re linked to leagues like any other user.

**Pros**
- Every participant has a `user_id`. Picks, standings, and league lists only ever reference `users` + `user_details`. Simpler application logic in some ways.
- One concept: “a person is a user”; some users are just not allowed to log in.

**Cons**
- **users** is no longer “only people who can log in” — it’s “everyone we track,” which can be confusing and pollutes the table.
- You must enforce “guests never log in” (e.g. block login when `is_guest = true` or password is null).
- Feels like a workaround: “user” usually implies “has an account.”

---

## Option 3: Keep two tables — “members” (users) and “players” (non-members)

- **League members** = users with a link to the league (e.g. `league_members`: `league_id`, `user_id`). Profile/display comes from **user_details** (and possibly league-specific overrides).
- **Non-members** = a separate table, e.g. **league_players** (or **players**): `id`, `league_id`, `display_name`, `contact_email`, no `user_id`.

Picks: either two FKs (e.g. `user_id` nullable, `player_id` nullable) with a check that exactly one is set, or two separate pick tables (one for users, one for players).

**Pros**
- Very clear: “users” table is only real accounts; “players” is only people without accounts. No blurring of the meaning of “user.”
- Fits the mental model: “members” vs “email-only players.”

**Cons**
- “Everyone in the league” requires combining two sources (UNION or two queries) for standings, survivor count, and dashboard.
- Picks (and maybe notifications) must handle two participant types everywhere.
- Slightly more schema and application logic.

---

## Option 4: Hybrid — one “participants” table; `user_id` nullable; user_details for members only

Same as Option 1, but **user_details** is used only for **members** (when `user_id` is not null):

- **users** — login only.
- **user_details** — one row per user (or per user per league, if you want league-specific profile). Holds display_name, phone, display_email, avatar, opt-ins, etc. Only rows for real users.
- **participants** — one row per person per league: `league_id`, `user_id` (nullable), `display_name`, `contact_email`. For members, you can join to users/user_details for email/name or use participant as override; for non-members, `display_name` and `contact_email` are required.

**Pros**
- Clear: **users** = login; **user_details** = profile for account holders; **participants** = “in this league” (member or not).
- One table for “who is in the league” and for building standings/dashboard.
- Member vs non-member = “has user_id” vs “no user_id.”

**Cons**
- Slight redundancy if you store display name in both user_details and participants for members (you can avoid that by using participant only for league-specific display name).

---

## Recommendation

**Option 1 or 4** (single **participants** table with nullable `user_id**) is the most straightforward:

- **users** = login only (id, email, password_hash, email_verified, timestamps).
- **user_details** = everything else for account holders (display_name, phone, avatar, opt-ins; and if you want league-specific profile, you can have one row per user per league with league_id).
- **participants** = “in this league”: `league_id`, `user_id` (nullable), `display_name`, `contact_email`.  
  - **Member** = `user_id` is not null.  
  - **Non-member** = `user_id` is null; `display_name` and `contact_email` required.

You identify “members” vs “no-account players” by whether `participants.user_id` is set, with one table to query for all league participants and one clear rule for the app and for reporting.
