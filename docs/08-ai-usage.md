# 08 · AI Usage

This is an honest record of how AI was used to build this project. As agreed with the developer,
**the app has no AI features**. AI was used for the *development workflow*: planning, implementation,
review and documentation. The developer stayed in charge of decisions, scope and verification.

## Tools
| Tool | Used for |
|---|---|
| **Claude Code** (Anthropic CLI agent, Claude Opus 5.5) | Requirements analysis, planning, architecture decisions, code, SQL migrations, tests, docs, git commits |
| Claude Code **sub-agents** | Two parallel feature tracks (shop owner app, admin panel), run on 18 Dec |
| Claude Code **skills** (superpowers: brainstorming, planning, verification) | A structured process: design before code, evidence before claiming something is done |

No AI service is called at runtime. No user data was sent to any AI service; only the
code and docs in this repository.

## Workflow

```mermaid
flowchart LR
  B[Brief] --> Q["Clarify<br/>(backend, state mgmt,<br/>AI scope, timeline)"]
  Q --> P["Plan + ADRs<br/>reviewed by developer"]
  P --> F["Foundation<br/>DB → core → design system → auth"]
  F --> T["Parallel tracks<br/>(sub-agents, strict folders)"]
  T --> R["Review + integrate<br/>analyze · tests · read diff"]
  R --> V["Verify<br/>security_check · E2E · builds"]
  V --> D["Docs + submission"]
```

1. **Clarify before building.** The agent read the brief, asked about the decisions only the
   developer could make (backend, state management, whether "AI-driven" meant an in-app feature,
   the deadline), and recorded the answers.
2. **Plan with the developer.** The plan (`docs/plan/implementation-plan.md`) was rejected and
   revised twice before approval:
   - The first revision added senior-level quality, the developer's green reference design, and
     "document everything".
   - The second cut the deadline to the evening of Dec 19 and set a strict out-of-scope list.
3. **Record the decisions** in 8 ADRs, so every major choice can be explained in an interview.
4. **Build the foundation in sequence**:
   - database: migrations, RLS, triggers, the stats RPC;
   - core: errors, realtime, validators, written test-first;
   - design system;
   - auth and routing.

   Each phase ended with `flutter analyze` at 0 issues, all tests green, a conventional commit and
   a push.
5. **Build features in parallel.** Once the shared contracts were frozen, two sub-agents built the
   **shop owner app** and the **admin panel** at the same time. The shared contracts were:
   - repository interfaces and providers;
   - routes and page class names;
   - design-system components;
   - shared feature widgets.

   Each agent could only write inside its own folders. It had to reach zero analyzer issues and
   pass its own tests, and it reported anything outside its scope instead of changing it.
6. **Review and integrate.** The main session re-ran analysis and tests for each track, read the
   controllers and key widgets, then committed each track separately.
7. **Verify against the real backend.** `tool/security_check.dart` attacks the live API with
   the shipped anon key. The end-to-end checklist is run on an emulator and in Chrome.

## Guardrails used
- **`CLAUDE.md`:** rules every agent must follow:
  - layering, design tokens only, security in the DB;
  - no service-role key in the repo, bytes instead of `File`;
  - validators that mirror the DB, scope guard.
- **Strict lints** (`very_good_analysis`, `unawaited_futures: error`) catch the mistakes AI often
  makes: unawaited futures, missing types, unused code.
- **Database-enforced security** means a UI bug, whether written by an AI or a person, can't become
  a data leak. `security_check.dart` proves this.
- **Secrets:** the agent never asked for the service-role key in chat. It lives only in the
  git-ignored `tool/.env`.
- **Scope guard:** the out-of-scope list (OTP, ordering, push, map picker, …) stopped the agents
  from adding unrequested features.

## Problems AI got wrong and how they were caught
| Issue | How it was caught | Fix |
|---|---|---|
| The planned code-generation stack (`riverpod_generator`, `freezed`, `json_serializable`) can't be resolved on Flutter 3.38's pinned `meta`/`test_api` | `flutter pub get` failed | Dropped code generation; hand-written providers and models (ADR-0004) |
| Riverpod 3 API drift: `ProviderListenable` moved to `misc.dart`; family notifiers; nullable `AsyncValue.value` | Analyzer errors | Updated the imports and the patterns noted in `CLAUDE.md`/progress log |
| Supabase 2.18 deprecated `anonKey` in favour of `publishableKey` | Analyzer deprecation info | Renamed |
| Flutter 3.38 changed `SemanticsFlags.isEnabled` to a tri-state | A failing widget test | Used the `containsSemantics` matcher |
| A sub-agent named a controller method `update`, which clashes with `AsyncNotifier.update` | Analyzer `invalid_override` while the track was running | Renamed inside the track |
| Doc claims that drifted from the code (sanitiser characters, component variants) | Main session grepped the code before committing the docs | Corrected the docs |

## What the developer did
- Chose the backend, state management, single codebase and AI scope.
- Supplied the visual direction (reference screens).
- Set the deadline and scope cuts.
- Reviewed the plan twice.
- Created the GitHub repository and the Supabase project.
- Ran the interactive logins (Supabase, Firebase) and accepted the Android licences.
- Tested by hand: signed up an owner on the emulator and signed in to the live admin panel.
- Recorded the demo and sent it to the reviewers.
