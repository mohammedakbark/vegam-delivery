# Progress Log

Dated working notes: what was done, decisions taken, problems hit and how they were solved.
Newest entries at the bottom of each day.

## 2026-12-18 (Day 1)

### Planning
- Read the brief (`docs/00-assessment-brief.md`) and classified it as a new, multi-part project.
  Did a full design pass before writing any code.
- **Decisions with the developer:**
  - Backend: **Supabase** (ADR-0002).
  - State: **Riverpod** (ADR-0004).
  - **One Flutter project** with two entry points (ADR-0001).
  - AI = a documented AI-assisted workflow, not an AI feature in the app.
  - UI follows the developer's green "premium" reference screens (ADR-0008, `05-design-system.md`).
- **Timeline cut:** the developer moved the deadline to **the evening of Dec 19**. Removed the
  status-history audit feature. Kept a strict out-of-scope list (see `CLAUDE.md`).
- The plan is saved in `docs/plan/implementation-plan.md`.

### Setup
- `flutter create --project-name vegham_delivery --org com.vegham --platforms android,web --empty .`
- **Problem:** `riverpod_generator`, `freezed` and `json_serializable` can't be resolved on Flutter 3.38.8.
  Their analyzer, meta and test version ranges clash with the versions the SDK pins (`meta 1.17.0`).
  **Fix:** dropped code generation completely. Using hand-written Riverpod providers and models
  (ADR-0004). Dry run confirmed `very_good_analysis 10.1.0` and `mocktail 1.0.5` resolve.
- Strict lints (`very_good_analysis`). `env.json` is git-ignored, with `env.example.json` as a template.
- Folder skeleton created to match the architecture (`docs/adr/0003`).
- Docs skeleton: brief, plan, 8 ADRs, `CLAUDE.md`, this log.
- GitHub remote: `mohammedakbark/vegam-delivery` (created by the developer).
