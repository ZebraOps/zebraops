# ZebraOps — Intelligent Operations Platform

[![ci](https://github.com/ZebraOps/zebraops/actions/workflows/ci.yml/badge.svg)](https://github.com/ZebraOps/zebraops/actions/workflows/ci.yml)

English | [中文](./README.md)

This repository is the **front door of ZebraOps**: a project overview, platform-wide operations and governance docs, plus a synced demo stack that brings the whole platform up with one command.

- Want to see the platform or demo it to a colleague? Jump to [Quick start](#-quick-start). No model API key is required.
- Want to change the code? See the [repository map](#-repository-map); this repository implements no service logic.

> Business code is **not here**. This repo holds platform docs and synced demo orchestration (Compose / Dockerfile / seed data / verification script, synced from [`zebra-demo`](https://github.com/ZebraOps/zebra-demo)); images build from the sibling service repositories.

<!-- zebra-platform-map: identical in all 11 repos; change one, change them all -->
> **ZebraOps platform map (11 public repos, Apache-2.0).** Website <https://zops.org.cn> · Docs <https://zops.org.cn/docs> · One-command full demo: [zebraops](https://github.com/ZebraOps/zebraops) (source: [ZebraDemo](https://github.com/ZebraOps/zebra-demo))

| Repo / Service | Responsibility | Port |
| --- | --- | --- |
| [ZebraGateway](https://github.com/ZebraOps/zebra-gateway) | Single entry: JWT auth, dynamic routes, allowlist, access log | 4121 |
| [ZebraRBAC](https://github.com/ZebraOps/zebra-rbac) | Users, departments, roles, permission points, menu tree | 4122 |
| [ZebraCICD](https://github.com/ZebraOps/zebra-cicd) | Applications, builds, releases, K8s clusters and hosts | 4123 |
| [ZebraRAG](https://github.com/ZebraOps/zebra-rag) | Knowledge base, chunking, retrieval, evaluation | 4124 |
| [ZebraAgent](https://github.com/ZebraOps/zebra-agent) | Agent control plane, MCP tool surface, XiaoMa assistant | 4125 / 4126 |
| [ZebraAlert](https://github.com/ZebraOps/zebra-alert) | Alert ingest, normalize, noise control, on-call, incidents | 4127 |
| [ZebraJob](https://github.com/ZebraOps/zebra-job) | Scheduler kernel, multi-step orchestration, approvals, retries | 4128 |
| [ZebraAdmin](https://github.com/ZebraOps/zebra-admin) | Web console (React, the only frontend) | 4120 |
| [ZebraWeb](https://github.com/ZebraOps/zebra-web) | Public website & system docs (static multi-page, bilingual) | — |
| [ZebraDemo](https://github.com/ZebraOps/zebra-demo) | One-command demo stack source (13 containers, seed, acceptance) | 8080 (demo) |
| [**zebraops**](https://github.com/ZebraOps/zebraops) | Project front door, operations & governance docs, synced demo stack | — |

> **Distinctive Clarity, Masterful Operations** — Maintained by **ZebraOps / 斑马运维** (10+ years front-line SRE) · WeChat Official Account: **名笔记 (mingnotes)**.

![ZebraOps Console & Agent Interface](./evidence/03-agent-console.png)

## 🧭 What ZebraOps is

ZebraOps is an integrated operations platform for DevOps and SRE teams. It puts permissions, release and deployment, infrastructure, the knowledge base, alerting, scheduling, the AI assistant and audit behind a single entry point, and constrains every AI-initiated action with RBAC, human approval, post-write verification and rollback.

| Capability | In one sentence | Service |
|---|---|---|
| Permissions | Organizations, positions, roles, menus, function points (authorized by `method + uri`), project- and collection-scoped data permissions | ZebraRBAC |
| Single entry | Dynamic routing, JWT validation, allow-lists, per-request access logs (30 days read / 180 days write, archived before deletion) | ZebraGateway |
| Release center | Repository → application → templates → environment → release task, with preflight, DryRun, snapshots & diff, rollback, production approval gate, **post-deploy watch window guard** and **SHA-256 evidence receipts** | ZebraCICD |
| Infrastructure | Kubernetes cluster/workload workbench, Linux nodes, container terminal, image registries, Git servers | ZebraCICD |
| Knowledge base | Ingestion (`draft` documents excluded from online retrieval) → structured chunking → hybrid vector + keyword retrieval → rerank → cited answers, version rollback & RAG quality dashboard | ZebraRAG |
| AI tool surface | **367 business routes** (`cicd 177 / rbac 93 / alert 63 / gateway 17 / job 17`) → **338 actions / 67 contract tools** (`read 21 / write 12 / destructive 34`; MCP adds 4 control-plane + 1 `rag_query` = **72**, or `65 / 70` in read-only mode); **179 writes** need approval, verification and a rollback path | ZebraAgent (MCP) |
| Xiaoma assistant | Built-in chat assistant that reads real data, calls tools, returns a confirmation card for writes, supports 1-click `[现场证据]` triage and connects external MCP servers | ZebraAgent (assistant) |
| Governance | Global logs, hot-reloaded platform settings (`platform_config`, **35 items** across 7 groups), audit replay (SHA-256 evidence receipts & `draft` postmortem generation), incident center, **unified 3-in-1 approval center**, **interactive 4-view topology**, **4-layer blast-radius inspector**, fallback model failover & **30-day unified billing / budget read-only circuit breaker** | ZebraAgent (agent_api) + ZebraAdmin |
| Alerting | Alert intake/normalization/dedup/suppression/routing/on-call/aggregation, topology impact correlation jump, **20 standard playbooks + 11 troubleshooting skills** asset pack & zero-side-effect dry-run drills — triggers, never executes remediation | ZebraAlert |
| Scheduling | Thin scheduler kernel: cron/interval, multi-step orchestration (with parallel groups), approval, risk grading and exponential backoff | ZebraJob |
| Console | React 19 + antd 5 admin UI (7 top-level menu groups / 46 page menu items (58 menu nodes total) / 52 page routes (76 route definitions total)) | ZebraAdmin |
| Website | React 18 + Vite 6, 4 standalone HTML entries, bilingual, hosted on Cloudflare Workers static assets | ZebraWeb |

**On "AI"**: the model-backed parts are the knowledge-base LLM (RAG) and the Xiaoma assistant. The tool surface is deterministic code invoked over MCP by an external harness; the platform makes no autonomous judgments. The demo stub proves the wiring, not model quality.

> Scale figures are a **measured snapshot** (`2026-12` baseline, source `zebra-agent/docs/CAPABILITY-PLAN.md`):
> **367 business routes** (`cicd 177 / rbac 93 / alert 63 / gateway 17 / job 17`; 29 excluded) / **338 exposed actions** (`read 159 / write 131 / destructive 48` → **179 non-read-only actions**) / **67 contract tools** (**72 MCP tools** total; `65 / 70` in read-only mode) / **149 generated verification rules** (`strong 112 / medium 15 / weak 22`, capped `<= 25`) + **30 explicitly unverifiable** = **179** (0 uncovered; runtime 3-file merged deduplicated = **154**) / **20 standard playbooks + 11 skills** / **35 hot-reloaded settings**.
> Re-run the extraction script when routes change — README, website and the capability doc must share one source.

## 📦 What the demo stack contains

**Thirteen long-running containers plus one one-shot `demo-seed` job**, every host port bound to `127.0.0.1`, ports in the `5xxx` range, fully isolated from the development stack:

| Container | Port | Role |
|---|---|---|
| `demo-web` | 8080 | Frontend (prebuilt bundle + nginx) |
| `demo-gateway` | 5121 | The only API entry |
| `demo-rbac` / `demo-cicd` / `demo-rag` / `demo-agent-api` / `demo-xiaoma` / `demo-stub` | 5122–5126 / 5199 | Six service processes + model stub |
| `demo-alert` | 5127 | Alert intake / governance / correlation / notification / runbook triggering |
| `demo-job` | 5128 | Scheduler: conditions, verification, human approval (seeds standard platform jobs on boot) |
| `demo-slow` | — (container network only, 5133) | In-network slow benchmark endpoint (`demo/slow_endpoint.py`): sleeps `1.0s` (`SLOW_DELAY=1.0`) and returns `HTTP 200 {"ok":true}` to quantitatively measure parallel step-group speedup vs serial execution in `verify.sh` / `demo_flow.py` |
| `demo-postgres` / `demo-redis` | 55432 / 56379 | PostgreSQL 16 (6 business databases + default `postgres`, 7 total) + Redis 7 |

Verification (two reproducible commands):

```bash
bash demo/verify.sh          # 13 assertion sections; exits 0 only when all pass, cleans up test rows
python scripts/demo_flow.py  # 5-minute storyline: ingest → noise reduction → parallel orchestration (--keep to inspect UI)
```

`demo/verify.sh` runs **13 sections**, each printing `OK` / `FAIL`, and only judges the exit code at the end: ① service health (`5121–5127` `/health`, `5128` `/job/health`, and in-network `slow:5133/hook` all 200); ② unauthenticated gateway `401` interception; ③ login JWT issuance; ④ `/rbac/authorization` permissions; ⑤ release-center applications; ⑥ Xiaoma SSE chat (`event: answer`); ⑦ frontend (`8080/login` 200); ⑧ alert pipeline (ingest → `id=N`, severity `P1`); ⑨ field-mapping wizard infer + dry-run preview; ⑩ noise-to-silence draft hit count; ⑪ holiday batch import & cleanup; ⑫ parallel step-group speedup vs serial `duration_ms` against `slow:5133/hook` + non-contiguous group `400` validation; ⑬ scheduler jobs & pending approvals queue.

> Two fixed pitfalls: ① the gateway strips its prefix — `/alert/health` is forwarded as `/health`, so ZebraAlert/ZebraJob `rewrite` is the prefix itself (`/alert`, `/job`), otherwise every proxied call is a 404; ② on Windows/MSYS, curl with Chinese JSON returns 400, so the verification script uses ASCII summaries.

## 🏗️ Topology

```text
                             browser
                               │  http://127.0.0.1:8080
                        ┌──────▼──────┐
                        │  demo-web   │ nginx: serves frontend + proxies API prefixes
                        └──────┬──────┘
                               │ /rbac /cicd /rag /agent/api /assistant /alert /job
                        ┌──────▼──────┐
                        │demo-gateway │◄──────────────────┐ 5121 · JWT validation + dynamic routes (DB-stored, 30s hot reload)
                        └──┬───┬───┬──┘                   │
         ┌───────────┬─────┘   │   └─────┬─────────────┬──┼─────────┐
    ┌────▼────┐ ┌────▼─────┐ ┌─▼────────┐│        ┌────▼──▲──┐ ┌────▼─────┐
    │demo-rbac│ │demo-cicd │ │ demo-rag ││        │demo-alert│◄┤ demo-job │
    │  5122   │ │   5123   │ │   5124   ││        │   5127   ├─►   5128   │
    └────┬────┘ └──┬────┬──┘ └──┬────┬──┘│        └────┬──┬──┘ └──┬────┬──┘
         │         │    │       │    │   │             │  │       │    │
         │    ┌────▼─┐  │       │  ┌─▼───▼─────┐       │  │       │ ┌──▼──────┐
         │    │redis │  │       │  │ demo-stub │ 5199  │  │       │ │demo-slow│
         │    │56379 │  │       │  │stub model │       │  │       │ │in-net   │
         │    └──────┘  │       │  └─────▲─────┘       │  │       │ │  5133   │
         │              │       │        │             │  │       │ └─────────┘
         │              │   ┌───┴────────┴───┐         │  │       │
         │              │   │ demo-agent-api │◄────────┘  │ 5125  │
         │              │   │ demo-xiaoma    │ 5126       │       │
         │              │   └───────┬────────┘            │       │
         └──────────────┴───────────┼─────────────────────┴───────┘
                                    ▼
                     ┌──────────────────────────────┐
                     │ demo-postgres :55432 (PG 16) │
                     │ 6 business DBs: zebra_rbac / │
                     │ zebra_gateway / zebra_cicd / │
                     │ zebra_rag / zebra_alert /    │
                     │ zebra_job (+ postgres DB)    │
                     └──────────────────────────────┘
  Cross-service wiring for demo-alert (5127):
  • ZEBRA_ALERT_JOB_URL=http://job:5128 (playbook trigger <-> ZEBRA_JOB_ALERT_URL callback)
  • ZEBRA_ALERT_TOPOLOGY_URL=http://agent-api:5125/api/topology (blast-radius & dependency correlation)
  • ZEBRA_ALERT_RBAC_URL=http://gateway:5121 (queries users/on-call via gateway with demo service credentials)
```

## 🚀 Quick start

Prerequisites: the service source repositories on the same machine (the demo builds from them).
Default layout = the service repos are siblings of this repo; `demo/up.sh` automatically probes both PascalCase (`ZebraGateway` …) and kebab-case (`zebra-gateway` / `zebra-cicd` / `zebra-rbac` / `zebra-rag` / `zebra-admin` / `zebra-agent` / `zebra-alert` / `zebra-job` …) sibling directories.

If your layout differs, point at it with absolute paths (Compose resolves relative paths in `docker-compose.demo.yml` from `demo/`):

```bash
export ZEBRA_SRC_ROOT="$(cd .. && pwd)"          # directory holding the service repos (default: sibling of this repo)
export ZEBRA_AGENT_ROOT="$(cd ../zebra-agent && pwd)"
```

Bring the stack up (about 1 minute to all-healthy; first run builds images):

```bash
bash demo/up.sh
```

Open <http://127.0.0.1:8080> and log in as **admin / demo-admin-2026**.

Verify (**13 sections** end to end: `5121–5127 /health` + `5128 /job/health` + `slow:5133/hook` / unauthenticated `401` interception / login / permissions / release-center data / Xiaoma SSE / frontend / alert pipeline / mapping wizard / noise silence / holiday batch / parallel step-group speedup & `400` validation / scheduler jobs & pending approvals queue):

```bash
bash demo/verify.sh
```

Tear down (also drops the demo database volumes):

```bash
docker compose -p zebrademo -f demo/docker-compose.demo.yml down -v
```

Ports and isolation: `8080` (frontend), `5121-5126` (gateway/RBAC/CICD/RAG/control-plane/Xiaoma), `5127-5128` (alert/scheduler), `5199` (stub model), `55432` (PG 16), `56379` (Redis), in-network `5133` (`demo-slow`), all bound to `127.0.0.1`; containers `demo-*`, network `zebrademo-net`, volumes `zebrademo-*` — **never touching** the development stack on `4120-4128 / 4199 / 15432 / 9080 / 5000 / 18080`.

Details in [`demo/README.md`](demo/README.md): port table, what the demo data is, how to run without a model key, how to rebuild the frontend.

> `demo/` is a **copy** of the [ZebraDemo](https://github.com/ZebraOps/zebra-demo) repository (source recorded in `demo/.synced-from`): change the demo stack in ZebraDemo, then run `bash scripts/sync-demo.sh` here. `bash scripts/sync-demo.sh --check` must pass before committing. What was done and pitfalls are in [`demo/MAKING-OF.md`](demo/MAKING-OF.md); verification output and screenshots are in `evidence/`.

## 🌐 Website

The public website is a separate repository, **ZebraWeb** (GitHub `zebra-web`): React 18 + Vite 6, 4 standalone HTML entries, bilingual, black-and-white with safety-orange punctuation, with product screenshots from this demo environment. Brand direction and design notes live in ZebraWeb's `docs/`.

The site itself is a plain static bundle served from **Cloudflare Workers static assets** (`[assets]` → `dist`, three custom domains bound with `[[routes]] custom_domain`), so it does not need any always-on machine: `npm run build && npx wrangler deploy`.

## 🗺️ Repository map

**Eleven public repositories** under the GitHub `ZebraOps` organization (Apache-2.0). Read in order — understand first, run next, detail last:

| # | Repository | Responsibility | Start here |
|---|---|---|---|
| 1 | **zebraops** (this repo) | Project front door + synced demo stack + platform operations & governance docs | `bash demo/up.sh` |
| 2 | [zebra-demo](https://github.com/ZebraOps/zebra-demo) | One-command demo stack source (13-container orchestration / seed / 13-section acceptance) | Edit demo stack here |
| 3 | [zebra-agent](https://github.com/ZebraOps/zebra-agent) | Tool surface (67 contract / 72 MCP tools), control-plane API, Xiaoma assistant, architecture docs | "What does the AI actually do" |
| 4 | [zebra-alert](https://github.com/ZebraOps/zebra-alert) | Alert intake and response: normalization / dedup / suppression / routing / on-call / aggregation | The alert line |
| 5 | [zebra-job](https://github.com/ZebraOps/zebra-job) | Thin scheduler: cron / interval, multi-step orchestration, approval and risk grading | The execution surface for scheduled tasks and self-healing |
| 6 | [zebra-rbac](https://github.com/ZebraOps/zebra-rbac) | Unified permissions: organizations / roles / function points / data scopes | Everything "can I click it" goes through here |
| 7 | [zebra-cicd](https://github.com/ZebraOps/zebra-cicd) | Release center and infrastructure (Go): pipelines, K8s workloads, audit | Where changes come from |
| 8 | [zebra-rag](https://github.com/ZebraOps/zebra-rag) | Knowledge base (FastAPI + pgvector): ingestion, chunking, hybrid retrieval | The Q&A and SOP foundation |
| 9 | [zebra-gateway](https://github.com/ZebraOps/zebra-gateway) | Gateway (Go): dynamic routes, JWT validation, access logs | The door all traffic goes through |
| 10 | [zebra-admin](https://github.com/ZebraOps/zebra-admin) | Operations console (React 19 + antd 5), black-and-white design system, RBAC-driven menus | The UI |
| 11 | [zebra-web](https://github.com/ZebraOps/zebra-web) | Public website and system docs (React 18 + Vite 6, 4 HTML entries) | The public face |

GitHub `ZebraOps` is the public home; the private GitLab group `zebra-ops` keeps a backup mirror. Both `main` branches point at the same commit. **CI runs on GitHub Actions only** — the GitLab account has no runner quota, so its pipelines are always 0-job failures and `jobs_enabled` is turned off (see `docs/GITHUB.md`):

```bash
export GITHUB_OWNER=<user-or-org>
export GITHUB_TOKEN=...            # or: echo <token> > ~/.github_token
bash scripts/push-to-github.sh     # all 11 repos; or just one: bash scripts/push-to-github.sh zebra-alert
```

The script creates the repo if missing (with a description), reuses it otherwise, then pushes `main`, the current branch and tags. The token is interpolated into the push URL for that invocation only; it is never written to `.git/config`.

## 📚 Documentation map

| Topic | Where |
|---|---|
| Master documentation index & status | `docs/DOCS-PLAN.md` |
| User guide (by console module) | `docs/user-guide/` |
| Deployment / upgrade / backup / troubleshooting / config | `docs/operations/` |
| Data model | `docs/data-model.md` |
| Commercial support & legal (services / SLA / privacy / trademark) | `docs/commercial/`, `docs/legal/`, `TRADEMARK.md` |
| Architecture and technology choices | [`zebra-agent/docs/ARCHITECTURE.md`](https://github.com/ZebraOps/zebra-agent/blob/main/docs/ARCHITECTURE.md) |
| AI capabilities and their boundary | [`zebra-agent/docs/AI-NATIVE.md`](https://github.com/ZebraOps/zebra-agent/blob/main/docs/AI-NATIVE.md) |
| Running, troubleshooting, operations | [`zebra-agent/docs/OPERATIONS.md`](https://github.com/ZebraOps/zebra-agent/blob/main/docs/OPERATIONS.md) |
| Roadmap and rebuild baseline | [`zebra-agent/docs/ROADMAP.md`](https://github.com/ZebraOps/zebra-agent/blob/main/docs/ROADMAP.md) |
| Using and extending the demo stack | `demo/README.md` |
| How the demo stack was built, and its pitfalls | `demo/MAKING-OF.md` |
| Syncing to GitHub / pre-push cleanup | `docs/GITHUB.md` |

## ✅ Acceptance

One command runs all **13 assertion sections**, printing `OK` / `FAIL` per check and evaluating the exit status only at the very end (early versions exited at section 7, leaving later alert and scheduler checks unverified):

```bash
bash demo/verify.sh                   # default password: demo-admin-2026
bash demo/verify.sh '<admin-passwd>'  # or pass explicitly
```

The script cleans up any temporary jobs and holiday rows it creates so repeated runs never leave residue; wherever a behavior can be measured, it measures (`duration_ms` for parallel step groups rather than merely checking HTTP 200).

## 💬 Community & Commercial Support

- **Community & Engineering Notes**: Follow WeChat Official Account **`名笔记`** (`mingnotes`) for architecture deep-dives on MCP governance, cloud-native operations, and ZebraOps updates (reply `加群` for the engineering group, or `书单` for the curated open-source reading list).
- **Commercial Support & Consulting**: Core capabilities are open under Apache-2.0. For self-hosted private deployment, internal RAG / local LLM setup, MCP governance review, or custom enterprise integrations, see [Services](./docs/commercial/services.md) or reach out via `iamnumachen@gmail.com`.

## ⚠️ Boundaries (not for production)

- The demo stack does **not** connect to a real Jenkins, Harbor or Kubernetes cluster; release actions fail explicitly instead of silently succeeding.
- The model is a stub: embeddings reflect only literal overlap, not retrieval quality.
- Demo data (projects / applications / tasks) is fabricated and points at no real repository.
- Every password, JWT secret and internal token is a demo-only value, in Compose defaults and `demo/.env.demo.example`.

## 📄 License

[Apache-2.0](./LICENSE) — attribution notices in [NOTICE](./NOTICE).
