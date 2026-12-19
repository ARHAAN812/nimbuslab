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
  Browser[Static HTML/CSS/JS UI<br/>Vercel Hobby] -->|REST + tenant context| API[Node serverless functions<br/>Vercel Hobby]
  API -->|hosts / VMs / events / settings| DB[(Supabase Postgres<br/>free tier)]
```

The app is stateless when `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are configured. Local mode is a convenient demo fallback only; it stores data in process memory and does not meet the persistent cloud database requirement.

## Run locally

Requires Node.js 20 or later.

1. In Supabase, create a free project and run [`schema.sql`](schema.sql) in SQL Editor.
2. For local development, set `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` in your local environment, then run `npm install && npm start`. Never commit `.env` or expose the service role key to the browser.
3. Open `index.html` through a local static server. Local UI defaults to `http://localhost:3000`; hosted UI calls `/api/*` on the same domain.

Without database variables the local server uses in-memory demo mode. Persistence requires the cloud database credentials.

## Deployment (Vercel Hobby; free plan)

1. Import the public GitHub repository `ARHAAN812/nimbuslab` into a Vercel Hobby project with the repository root as the root directory and the **Other** preset.
2. Add `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` as Vercel project environment variables for Production and Preview. Keep the service role key secret and out of GitHub. Set `COMMIT_SHA` if you want the health response to show an explicit commit; Vercel's commit variable is also used automatically.
3. Deploy. `api/[...path].js` serves `/api/*`, and `vercel.json` rewrites `/health` to the serverless health handler.
4. Use only Vercel Hobby and Supabase Free; never add card details or upgrade. Check quotas and keep the app available through the evaluation period.

**Current status:** Supabase Free database and schema are created. GitHub repository and Vercel frontend are live. The latest serverless API routes still need to be pushed and deployed, and the Supabase environment variables must be set in Vercel before persistence and API operations work.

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
