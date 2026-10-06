# Plan: Speeding Up User Registration & Login Setup

**Goal:** Reduce the time and repetition of implementing registration + login (and related flows like email verification, forgot password) across projects. The approach should be **language- and framework-agnostic** so it works whether you use React, Angular, Flask, Node, etc.

Below are several options, with pros and cons. You can pick one or combine them (e.g. a spec document **and** an AI template).

---

## Option 1: AI / Cursor prompt template (markdown file)

**What it is:** A single markdown (or structured) file that you give to an AI (e.g. Cursor, ChatGPT, Claude) at the start of a project. It describes exactly what “auth” means for your app: endpoints, flows, security, and UI behavior. The AI generates the code in whatever stack you specify (React + Node, Flask + Angular, etc.).

**Contents might include:**
- List of auth features (register, login, logout, email verification, forgot password, reset password).
- Security requirements (bcrypt, JWT, HTTPS, no secrets in client).
- API contract (e.g. `POST /auth/register` body/response, `POST /auth/login`, etc.).
- UI requirements (password requirements, show/hide password, error handling).
- Optional: “Run these commands first” (e.g. create DB, install packages).

**Pros**
- Truly stack-agnostic: one file, any language/framework.
- No code to maintain: it’s a spec + instructions.
- Easy to version and share across projects or with others.
- You can refine the prompt once and reuse it every time you start a new app.

**Cons**
- Output quality depends on the AI and how clear the prompt is.
- You may need to fix or adjust generated code (e.g. env names, paths).
- No automated execution: you still run commands and paste the prompt yourself unless you wire it into a script.

---

## Option 2: Checklist / spec document (human- or AI-readable)

**What it is:** A markdown checklist or spec that lists every auth requirement in order (e.g. “1. User table with email, password hash, …”, “2. Register endpoint that …”, “3. Login returns JWT”, “4. Forgot password sends email with link”). A human developer or an AI follows it step by step. No code generation—just a single source of truth for “what auth means here.”

**Pros**
- Framework- and language-agnostic.
- Simple to write and update; works as onboarding or review doc.
- Can be used by both humans and AI (e.g. “Implement according to docs/auth-spec.md”).
- No runtime dependency (no script to run).

**Cons**
- Doesn’t generate anything; you (or the AI) still write all code from scratch.
- Consistency depends on people/AI actually following the checklist.

---

## Option 3: Scaffold script (Python or Node)

**What it is:** A small program you run once per project (e.g. `python scaffold_auth.py --stack react-node` or `node scaffold-auth.js --backend flask --frontend angular`). It creates folders, placeholder files, env examples, and maybe a minimal router or config. It does **not** implement full logic—it gives you a consistent starting structure and maybe stubs (e.g. “implement this function”).

**Pros**
- Same structure and file names every time; good for muscle memory and scripts.
- Can be extended (e.g. “add email verification stubs”, “add Dockerfile”).
- Run once per project; repeatable.

**Cons**
- The script itself is in one language (Python or JS); you’re not generating Angular/Flask code from the script, just files and placeholders.
- To be “agnostic,” the script has to support multiple stacks (e.g. templates per stack), so it can get complex.
- You still implement all auth logic; the script only sets up the skeleton.

---

## Option 4: OpenAPI (or similar) API spec + code generation

**What it is:** You write an OpenAPI (Swagger) spec that defines the auth API (e.g. `POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `POST /auth/forgot-password`, `POST /auth/reset-password`). Then you use existing tools to generate server stubs (Flask, Express, etc.) and/or client code (TypeScript, etc.). You fill in the business logic (password hash, JWT, DB) and wire the UI to the generated client.

**Pros**
- Contract-first: the API is the single source of truth.
- Many tools support OpenAPI (codegen, docs, testing).
- Once the spec is stable, switching stacks is “regenerate from spec.”

**Cons**
- Learning curve if you’re new to OpenAPI.
- Code generators often produce verbose or opinionated code; you may still refactor.
- Doesn’t define UI or “how to implement” security; it defines the API surface only.

---

## Option 5: Cursor (or editor) rules file

**What it is:** A project rule file (e.g. `.cursor/rules/auth.mdc` or `AGENTS.md`) that tells Cursor (or another AI in the editor): “When adding or modifying auth, follow these rules: use bcrypt, JWT, these endpoints, this error shape, …” So whenever you or the AI work on auth in **this** repo, behavior is consistent. It can reference a doc (e.g. `docs/auth-spec.md`) or embed a short checklist.

**Pros**
- Stays inside the project; no separate “scaffold” run.
- Applies to any file the AI touches (backend or frontend, any language in the repo).
- Can be combined with Option 1 or 2 (the rule file points at or summarizes the spec).

**Cons**
- Only helps when using that editor/AI; not useful for other tools or for hand-coding without AI.
- Doesn’t generate a new project; it guides work in an existing one.

---

## Comparison summary

| Option              | Agnostic? | Generates code/structure? | Best for |
|---------------------|-----------|---------------------------|----------|
| 1. AI prompt template | Yes      | Yes (via AI)              | New projects, any stack; you want one “auth brief” to paste. |
| 2. Checklist / spec  | Yes      | No                        | Consistency and clarity; human or AI follows a list. |
| 3. Scaffold script   | Partial  | Skeleton only             | Same structure every time; you write logic. |
| 4. OpenAPI + codegen | Yes (API) | Yes (stubs/clients)       | API-first teams; multiple clients or servers. |
| 5. Cursor rules      | Yes      | No (guides AI)            | Keeping auth consistent inside one repo. |

---

## Recommended combination

For “speed up auth in any stack” with minimal ongoing maintenance:

1. **Create one “auth spec + AI prompt” document** (Option 1 + 2): a single markdown file in `survivor/docs` that includes:
   - A short checklist of auth features and security requirements (language-agnostic).
   - A ready-to-paste **prompt section** you can give to an AI: “Implement the following auth flows in [React + Node / Flask + Angular / …]. Follow this spec: …”
   - Optional: “Suggested commands to run first” (e.g. create DB, install X, add env vars).

2. **Optionally add a Cursor rule** (Option 5) in this repo that says: “When working on auth, follow `docs/auth-spec.md` and use the existing patterns (e.g. password service, PasswordInput).”

That gives you a **reusable, stack-agnostic template** (the doc) that works with any AI or human, plus consistent behavior in this project (the rule). No script to maintain; you can still add a small scaffold script later if you want a repeatable file layout (Option 3).

---

## Next steps

1. Decide which option(s) you want (e.g. “Option 1 + 2 in one doc”).
2. Create the doc (e.g. `docs/auth-implementation-template.md`) with the checklist and the AI prompt block.
3. If you use Cursor, add a rule that references that doc for auth work.
4. (Optional) Add a minimal scaffold script that creates `auth/`, `routes/`, `.env.example`, etc., for your preferred stacks.

If you tell me which option you prefer, the next deliverable can be the actual template document (with checklist + prompt) in `survivor/docs`.
