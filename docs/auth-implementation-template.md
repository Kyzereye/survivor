# Auth implementation template (spec + AI prompt)

Use this document in one of two ways:

1. **Checklist** — Implement auth yourself (or review an implementation) by working through the checklist below.
2. **AI prompt** — Copy the “Prompt to paste” section into Cursor, ChatGPT, Claude, etc., replace the stack placeholder with your stack, and let the AI generate the implementation. Then verify against the checklist.

The spec is **language- and framework-agnostic**. Replace “backend” / “frontend” with your actual stack (e.g. Flask, Express, Django, React, Angular, Vue, Svelte).

---

## Checklist: auth features and requirements

### 1. User data and storage

- [ ] **User identity:** Store at least: unique id, email (unique), password hash, and timestamps. Do not store plain-text passwords.
- [ ] **Password storage:** Hash passwords with a strong algorithm (e.g. bcrypt or Argon2) with an appropriate cost factor before storing.
- [ ] **Email verification (optional but recommended):** Store a flag or timestamp indicating whether the user has verified their email. New users start unverified until they complete the verification flow.

### 2. Registration

- [ ] **Endpoint:** e.g. `POST /auth/register` (or your convention) accepting email, password, and optional display name.
- [ ] **Validation:** Require email and password; validate email format; enforce password rules (see Password rules below).
- [ ] **Duplicate email:** Return a clear error if the email is already registered; do not reveal whether the email exists if you prefer to avoid enumeration (optional).
- [ ] **After signup:** Either return a session/token so the user is logged in, or require email verification before login (recommended: send verification email and do not issue a token until verified).
- [ ] **Email verification on signup (if used):** Send an email containing a time-limited link (e.g. token in query string) to verify the email. Provide an endpoint that accepts that token and marks the user as verified.

### 3. Login

- [ ] **Endpoint:** e.g. `POST /auth/login` accepting email and password.
- [ ] **Response:** Return a signed token (e.g. JWT) and minimal user info (id, email, display name, role if applicable). Do not return the password or hash.
- [ ] **Failed login:** Return a generic error (e.g. “Invalid email or password”) to avoid revealing whether the email exists.
- [ ] **Email verification (if used):** If the user is not verified, return a distinct error (e.g. code `EMAIL_NOT_VERIFIED`) so the client can show “Check your email” and offer “Resend verification.”

### 4. Session / token

- [ ] **Token type:** Use a signed token (e.g. JWT) that includes at least the user id (and optionally role, expiry). Sign with a secret kept only on the server.
- [ ] **Expiry:** Set a reasonable expiry (e.g. 7 days for web; shorter for high-security). Store the secret and expiry in environment variables or secure config.
- [ ] **Protected routes:** On requests that require auth, verify the token and attach the user (or user id) to the request. Return 401 if the token is missing or invalid.

### 5. Forgot password and reset

- [ ] **Request reset:** e.g. `POST /auth/forgot-password` with email. If an account exists, send an email with a time-limited reset link (e.g. token in URL). Use a short expiry (e.g. 1 hour). Do not reveal whether the email exists; return the same success message either way.
- [ ] **Reset endpoint:** e.g. `POST /auth/reset-password` with token (from the link) and new password. Verify the token, then update the user’s password hash. Invalidate or do not reuse the token.
- [ ] **Reset email:** Send a clear, styled email with a single “Reset password” button/link pointing to the frontend reset page (e.g. `/reset-password?token=...`).

### 6. Password rules (enforce on backend; mirror on frontend)

- [ ] **Minimum length:** At least 8 characters (or your policy).
- [ ] **Complexity:** At least one uppercase letter, one lowercase letter, and one number (or your policy).
- [ ] **Validation:** Enforce these rules on the backend for register and reset-password; reject invalid passwords with a clear message.

### 7. Security (general)

- [ ] **HTTPS:** Use HTTPS in production for all auth-related requests.
- [ ] **Secrets:** Keep JWT secret, DB credentials, and SMTP credentials in environment variables or a secure secret store; never in source code or the client.
- [ ] **CORS:** Configure CORS so only your frontend origin(s) can call the API, if applicable.
- [ ] **Rate limiting (recommended):** Throttle login and forgot-password by IP or email to reduce brute force and abuse.

### 8. Frontend / UI (applicable to web and mobile clients)

- [ ] **Password fields:** Provide a show/hide toggle (e.g. eye icon) for every password and confirm-password field.
- [ ] **Confirm password:** On register and reset-password, require a “confirm password” field and validate that it matches the password before submit.
- [ ] **Password requirements UI:** Show a checklist or inline validation (length, uppercase, lowercase, number) that updates as the user types; disable submit until the password meets the rules.
- [ ] **Errors:** Display API error messages clearly (e.g. “Email not verified,” “Invalid email or password,” “Token expired”).
- [ ] **After register (if verification required):** Show a clear message: “Check your email to verify your account” and a link/button to the login page.
- [ ] **After forgot-password:** Show a generic success message (e.g. “If an account exists, we sent a link…”) and a link back to login.
- [ ] **Reset-password page:** Read the token from the URL (e.g. query param); show a form for new password + confirm; call the reset endpoint and then show “Password updated. You can log in.”

### 9. API surface (summary)

Use these or equivalent names and semantics:

| Action           | Method | Endpoint (example)     | Body (example)                          |
|------------------|--------|------------------------|-----------------------------------------|
| Register         | POST   | /auth/register        | email, password, displayName?           |
| Login            | POST   | /auth/login            | email, password                          |
| Current user     | GET    | /auth/me               | (Authorization: Bearer &lt;token&gt;)   |
| Verify email     | GET    | /auth/verify-email     | token (query)                            |
| Resend verify    | POST   | /auth/resend-verification | email                                 |
| Forgot password  | POST   | /auth/forgot-password  | email                                    |
| Reset password   | POST   | /auth/reset-password  | token, newPassword                       |

---

## Suggested commands to run first (optional)

Run these (or the equivalent for your stack) before implementing or asking the AI to implement:

1. **Database:** Create the database and tables (or run migrations) for users. Include at least: id, email (unique), password_hash, email_verified (or equivalent), created_at, updated_at.
2. **Environment:** Create a `.env` or config file (and add to `.gitignore`) with placeholders for: `DB_*`, `JWT_SECRET`, `FRONTEND_URL`, and if using email: `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM`.
3. **Dependencies:** Install the packages you need for hashing (e.g. bcrypt), JWT (e.g. jsonwebtoken), and email (e.g. nodemailer, or your stack’s SMTP library). For the frontend, ensure you have a way to call the API (fetch or client) and store the token (e.g. localStorage or secure storage).

---

## Prompt to paste (for AI)

Copy the block below into your AI assistant. Replace the bracketed placeholders with your stack (e.g. “React and Node with Express” or “Angular and Flask”).

```
Implement user registration and login for a web app with the following.

Stack: [e.g. React + Node/Express, or Angular + Flask, or Vue + Django — specify backend and frontend]

Requirements (follow exactly):

1. **Registration**
   - POST /auth/register with email, password, optional displayName.
   - Hash passwords with bcrypt (or equivalent). Enforce password rules: min 8 chars, at least one uppercase, one lowercase, one number.
   - If using email verification: do not return a session token on register; send a verification email with a time-limited link. Provide GET /auth/verify-email?token=... to mark the user verified, and POST /auth/resend-verification with email to resend the email.

2. **Login**
   - POST /auth/login with email, password. Return a JWT (or signed session token) and user info (id, email, displayName, role). Reject with a generic "Invalid email or password" on failure.
   - If using email verification: when the user is not verified, return a distinct error (e.g. code EMAIL_NOT_VERIFIED) so the client can show "Check your email" and a "Resend verification" option.

3. **Protected route**
   - GET /auth/me (or equivalent) that requires Authorization: Bearer <token> and returns the current user.

4. **Forgot / reset password**
   - POST /auth/forgot-password with email: if account exists, send an email with a time-limited reset link (e.g. 1 hour). Always return the same success message.
   - POST /auth/reset-password with token and newPassword: verify token and update password hash.

5. **Frontend**
   - Registration: email, password, confirm password, optional display name. Show password requirements (checklist) and show/hide toggles (eye icon) on password fields. Disable submit until password is valid and matches confirm.
   - Login: email, password, show/hide, "Forgot password?" link below the login button.
   - After register (if verification required): show "Check your email" and link to login.
   - Forgot password: page with email input; on success show "If an account exists, we sent a link…" and link to login.
   - Reset password: page that reads token from URL (e.g. /reset-password?token=...), form with new password + confirm (with requirements and show/hide). On success show "Password updated. You can log in."
   - Use environment variables for API base URL and secrets; never put secrets in the client.

6. **Security**
   - Store JWT secret and DB credentials in env only. Use HTTPS in production. Validate and hash passwords only on the backend.

Implement the backend routes, database/model layer, email sending (verification and reset), and the frontend pages and components. Keep password validation and token handling in shared or backend code; avoid duplicate logic. Use the checklist in docs/auth-implementation-template.md if you need more detail.
```

---

## After generation

1. **Verify:** Go through the checklist above and confirm every item is covered.
2. **Env:** Fill in real values in `.env` (or your config); keep `.env` out of version control.
3. **Email:** If using SMTP, test verification and reset emails in a safe environment.
4. **Tokens:** Ensure JWT expiry and secret are set correctly for your environment.

You can reuse this document for every new project; only the “Stack” line in the prompt and your env/commands need to change.
