# NimbusLab — Mini IaaS Console

Individual Cloud Hackathon 2026 project · Problem 1 · Roll no. **2500321530114** (variant suffix **14**)

NimbusLab is a small IaaS control plane for a simulated four-host ABES lab. It demonstrates virtualization, CPU overcommit, resource pooling, tenant-scoped access, VM lifecycle, live migration and measured usage billing. All compute and charges are simulated; no real VM is created and no payment is taken.

## Features

- Four simulated hosts, each 16 physical cores and 32 GB RAM. CPU virtual capacity is 24 vCPU per host (1.5× overcommit); RAM is not overcommitted.
- Best-Fit placement by default and switchable First-Fit placement.
- Create VMs from a four-image catalog. Capacity failures explain the limiting resource.
- Running, Stopped and Terminated lifecycle. Stopped VMs retain their host reservation but release resources; restart tries that host then automatically places elsewhere.
- Admin live migration validates target capacity and records an event.
- Admin sees all VMs; tenant view scopes VM lists and bills by tenant header.
- Event-sourced bill uses each start/stop period, at ₹3/vCPU-hour plus ₹0.50/GB-hour. Open periods accrue through the current time.
- REST API and `/health` deployment check.

## Architecture

```mermaid
flowchart LR
  Browser[Static HTML/CSS/JS UI<br/>Vercel or Netlify] -->|REST + tenant context| API[Node API<br/>Render free]
  API -->|hosts / VMs / events / settings| DB[(Supabase Postgres<br/>free tier)]
```

The app is stateless when `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are configured. Local mode is a convenient demo fallback only; it stores data in process memory and does not meet the persistent cloud database requirement.

## Run locally

Requires Node.js 20 or later.

1. In Supabase, create a free project, open SQL Editor, and run [`schema.sql`](schema.sql).
2. Copy `.env.example` to `.env` and fill in `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` in your local environment. Never commit `.env` or expose the service role key to the browser.
3. `npm install && npm start` starts the API on port 3000.
4. Serve this directory's static files with any local static server, then open `index.html`. Set `localStorage.nimbus_api` to your API URL if it differs from `http://localhost:3000`.

Without database variables the server runs in-memory demo mode; the UI still works, but persistence is unavailable.

## Deployment (free plans only; no card)

1. Create a public GitHub repository and push from your own account. Add this directory as repository root or deploy it as a subdirectory.
2. Create the Supabase tables using `schema.sql`; keep the project on its free plan and do not add a payment method.
3. Deploy the Node API on Render's free web service with `render.yaml`; set `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` and `COMMIT_SHA` as Render environment variables. Configure `https://YOUR-API.onrender.com/health` as the health URL. Render may sleep while idle.
4. Deploy `index.html`, `style.css`, and `app.js` to Vercel Hobby or Netlify Free. In the browser console set `localStorage.setItem('nimbus_api','https://YOUR-API.onrender.com')`, then reload. (For a polished deployment, configure the API base URL in the frontend before deployment.)
5. Use only provider free tiers, never enter card details, and check platform limits. Keep the app available through the evaluation period.

**Deployment status:** This workspace contains the source, not deployed services. Live frontend/backend URLs and a hosted database require your own GitHub and approved provider accounts; no credentials were provided and no account was created.

## API

All request and response bodies are JSON. For the hackathon demo, send `x-role: admin` to use admin controls and `x-tenant-id: <tenant>` to scope a tenant session. This lightweight header-based demo identity is not production authentication; replace it with verified authentication before exposing real data.

| Method and path | Purpose |
|---|---|
| `GET /health` | Returns roll number, problem number and commit identifier |
| `GET /api/config` | Read system config and image catalog |
| `GET /api/hosts` | Host physical/virtual capacity and live used/free resources |
| `GET /api/vms` | VM list (tenant-filtered unless admin) |
| `POST /api/vms` | Create and place VM; body: `name, tenantId, vcpu, ramGb, image` |
| `PATCH /api/vms/:id` | Lifecycle body `{ "action": "stop" }`, `start`, `terminate`, or admin `migrate` with `hostId` |
| `GET /api/tenants/:id/bill` | Event-derived bill; tenant may access only own ID |
| `PATCH /api/admin/placement` | Admin policy body `{ "policy": "first-fit" }` or `best-fit` |

Pass identity headers on API calls: `x-role: admin` for the evaluator/admin, or `x-role: tenant` plus `x-tenant-id: cse-section-a` for a tenant. This is a hackathon demonstration mechanism, not secure authentication.

## Manual evaluation walkthrough

1. Open the dashboard and confirm four hosts show 0/24 vCPU and 0/32 GB.
2. Create two VMs for tenant `cse-a`, e.g. 4 vCPU / 8 GB Ubuntu and 2 vCPU / 4 GB Debian; see best-fit host allocations.
3. Switch policy to First-Fit, stop and restart a VM, then migrate a running VM to a host with room.
4. Switch role to Tenant view and enter `cse-a`; confirm another tenant's instances are absent. Ask for the bill and inspect running periods and the calculated INR total.
5. Exercise rejection by over-requesting host RAM; read the API error.

## Submission checklist

- [ ] Add your own GitHub commits within the hackathon window; repository URL: **add after publishing**.
- [ ] Frontend URL: **add after deployment**.
- [ ] Backend health URL: **add after deployment**.
- [ ] Public architecture diagram: see [`architecture.svg`](architecture.svg), export to PNG/PDF if the form requires it.
- [ ] 2–3 minute demo video link: **record and add**.
- [ ] Test login: demo admin/tenant headers above; replace with evaluator-approved credentials if required.
- [ ] AI declaration: AI assistance used for project scaffolding/code; review, understand, and comply with faculty disclosure rules.
- [ ] Original-work declaration: confirm and submit only if accurate under your institution's rules. You must understand and be able to explain all submitted code.

## Configuration

All hackathon system values are centralized in `config.js`: four hosts, 16 physical cores, 32 GB RAM, 1.5 CPU overcommit, Best-Fit default and billing rates. No real cloud compute instances or money are involved.
