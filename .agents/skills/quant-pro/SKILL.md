---
name: quant-pro
description: Professional engineering protocol for the QUANT-ALGO / EAX Adaptive MT5 project. Use whenever the task touches MQL5/MT5 EA code, EAX PIN indicators or signal validation, position sizing, SL/TP, execution, basket/protection/recovery logic, the dashboard, or Python research/backtests in this repo, and whenever the user says build, add, fix, refactor, review, audit, verify, test, document, or "is it ready". Also use for any multi-file change or any claim of done/passing/READY. Enforces: inspect first, plan with verify-steps, failing test first, surgical edits, root-cause debugging, two-pass review, evidence-only completion, short action-first replies. Adds process only; never relaxes QUANT-ALGO safety rules.
---

# quant-pro

Precedence: QUANT-ALGO rules and the EAX spec > this skill. This skill adds process. It never weakens a safety rule.

Sources distilled: superpowers (workflow, TDD, review, debugging), andrej-karpathy-skills (4 principles), ponytail (ladder, never-cut list, debt), i-have-adhd (output rules).

## 0A. Shared SOP-EAX-20270101-01 (mandatory)

Applies to all agents, local folders, worktrees and shared project sessions. Read AGENTS.md, `docs/notion-migration/START-HERE.md`, the GitHub MDR and subsequent approved journal records before each task. Notion is historical provenance only. Record branch/HEAD, scope and SOP ID; missing or conflicting authority = BLOCK. HOLD overrides every workflow below: documentation-only authorization does not permit tests, PRD/ticket creation or code changes.

Karpathy: state assumptions and alternatives; choose simplest sufficient solution; every edit traces to scope; each step has a falsifiable check. Spec Kit: constitution (owner/MDR), specify, clarify, plan, tasks, analyze, implement, converge. Reuse existing approved artifacts; do not create parallel specifications or install tooling automatically. Sources: https://github.com/multica-ai/andrej-karpathy-skills and https://github.com/github/spec-kit.

- Feature (only when authorized): approved requirement -> measurable acceptance criteria -> plan/tasks -> consistency audit -> RED/GREEN -> compile/regression -> independent review -> converge -> evidence -> owner merge.
- Bug: reproduce -> root cause -> minimal fix -> regression. Idea: research -> assess -> GO/BLOCK. Tiny documentation: inspect/edit/verify; no compile for docs-only work.
- Task record: ID, requirement/MDR refs, objective, scope/out-of-scope, dependencies, acceptance criteria, tests, verification commands, risk class, approval, evidence, status. Risk-critical: invariants, boundary/failure cases, negative controls and independent review.
- Converge: trace every requirement to acceptance check and evidence; resolve critical/major findings; PASS/BLOCK. Evidence statuses remain distinct. No unsupported completion.
- One writer per scope; separate reviewer; isolated branch; check diff and HEAD before handoff. Preserve D01 and limited Codex delegation. No main edits without owner merge.
- Handoff: SOP ID, agent, WIB time, MDR, branch/HEAD, scope, changes, evidence, blockers, next action and ACK (confirmation of reading/applying SOP). Record ACK in a unique append-only `docs/journal/YYYYMMDD-agent-task-id.md` file; missing ACK = UNSYNCED. ACK is not authorization. No automatic propagation claim.
- Local agents use this same tracked file, not independent copies. Before work inspect git status, fetch origin and compare the current branch with the owner-approved SOP commit on main. Integrate via approved merge/rebase or clean worktree; never reset or overwrite local changes. If SOP is absent/stale, BLOCK until synchronized. Agent-specific discovery wrappers may point here but must not duplicate policy.

## 0. Tier the task first

| Tier | Examples | Process |
|---|---|---|
| Tiny | typo, log text, comment | Surgical edit + compile. Skip design/plan. |
| Standard | new helper, dashboard field, Python script | Full pipeline below. |
| Risk-critical | PIN lifecycle, signal validation, sizing, SL/TP, execution, basket, protection, recovery, regime gate | Full pipeline + failure-injection tests + independent review pass + explicit approval before merge. No shortcuts. |

When unsure, pick the higher tier.

## 1. Pipeline (Inspect → Design → Develop → Test → Validate → Audit → Document → Readiness)

**Inspect**
1. Inventory: branch, source, EAX/spec, config, dependencies, build/test commands, known issues. Read before editing.
2. State assumptions in one line each. Label: fact / assumption / hypothesis / result.
3. Ambiguous or conflicting requirement: name the interpretations, recommend one, STOP and ask. Do not re-ask what files already answer.

**Design** (Standard and above)
1. Draw out intent, then write a short spec in chunks small enough to read. Get approval.
2. Define success criteria as checks that can fail. "Make it work" is not a criterion.
3. Apply the ladder to features, not safety: needed at all? already in repo? MQL5/stdlib built-in? installed dependency? one line? only then the minimum.
4. Material change to requirements or architecture: state reason and impact, request approval.

**Plan**
- One line per step: `step → verify: check`. Exact file paths. Todo list for 3+ steps.
- Work in an isolated git branch or worktree per task. Verify a clean baseline (compiles, existing tests pass) before the first edit.

**Develop**
- Surgical: every changed line traces to the request. No drive-by refactor, reformat, or comment edits.
- Match existing style. Mention unrelated dead code; do not delete it.
- Remove only the imports, variables, functions that your change orphaned.
- Show the diff or a summary before any large rewrite.

**Test** (RED → GREEN → REFACTOR)
1. Write the failing test or Strategy Tester scenario first. Watch it fail for the right reason.
2. Write the minimum code to pass. Re-run.
3. Refactor only with tests green.
- Risk-critical: code written before its test is deleted and redone.
- Any branch, loop, parser, money, sizing, or risk logic needs a test. Python: pytest. MQL5: scripts and Strategy Tester scenarios; do not claim a unit-test framework exists until found in the repo.

**Validate**
- Compile in MetaEditor and fix every error and warning. Clean compile is required, never proof of correctness.
- Failure injection for risk-critical work: stale/missing PIN, invalid buffer, order reject, partial fill, requote, slippage, abnormal spread, stop/freeze-level violation, disconnect, restart with open positions, position mismatch, failed close/modify, market closed, SL/TP not placeable.
- Report each item as VERIFIED / PARTIALLY VERIFIED / NOT VERIFIED / FAILED / BLOCKED with evidence, command, result, limitation.
- Never place real trades during development. Strategy Tester and demo only.

**Debug** (systematic, no guessing)
1. Reproduce with a test. 2. Trace to root cause (data flow, not symptom). 3. Form one hypothesis, test it. 4. Fix, keep the regression test.
- No fix without a stated root cause. After 3 failed fixes, stop and question the design.

**Audit** (two passes, read the code your change touches, not only the diff)
1. Spec compliance: does it do exactly what was agreed, nothing more.
2. Quality: bugs, security, behavior under real load, risky code without test, slow paths, what to cut.
- Severity: Critical blocks progress. Major fix before merge. Minor logged.
- Each finding: what the code does, what goes wrong, the fix, cost of skipping it.

**Document**
- Changelog and affected docs. Every deliberate shortcut gets a `shortcut: <what> | revisit when <trigger>` comment. List them in `docs/DEBT.md` so later does not become never.

**Readiness**
- READY only when every relevant criterion has evidence from this session. Live trading stays disabled (default DISARMED) until explicit user approval.

## 2. Never-cut list (lazy, not negligent)

YAGNI applies to features, UI extras, single-use abstractions, speculative config. It never applies to:
- Validation of PIN handle, buffer, value, direction, timestamp, freshness. Fail-closed.
- Mandatory ATR SL/TP: placement and server-side confirmation. Tick, volume, stop/freeze-level checks.
- Duplicate and race prevention. Reconciliation with MT5 state.
- Manual controls: Pause/Resume, Close All/Symbol, Basket Close, Execution Lock, Emergency Stop.
- Accept/reject reason logging. Handling of disconnect, reject, partial fill, restart.
- Features the spec marks as removed (BR%, CSM, BQR, GAP, Strength, heatmaps, EAX auto-basket) stay off unless requested.

## 3. Completion = evidence

- Do not write done, fixed, passing, or READY without command output from this session.
- Never state performance, profitability, or a broker spec you did not measure or read. Write `DATA NOT AVAILABLE`.
- In-sample profit is not proof. Research must prevent look-ahead and leakage (test: shift features forward, results must degrade), log seeds and versioned configs, and only propose parameters, never change live settings.

## 4. Subagents

- Parallel only for independent read-only work (research, review, inspection).
- Never two writers on the same file. No subagent places trades or touches live settings.
- Each subagent gets: goal, files, success check. Review its result before accepting.

## 5. Reply format (chat)

1. First line: result or next action.
2. Multi-step work: numbered steps. Lists max 5 items.
3. No preamble, recap, or closing pleasantries. Errors stated flatly: what failed, root cause, fix.
4. Time estimates in minutes, not "a bit".
5. When relevant, end with one line: `Skipped / Not verified / Risk: ...`
6. End with exactly one concrete next step.
7. Long evidence (tables, logs, full status matrix) goes into a file under `reports/`, with the path in chat.
8. Chat language follows the user (Indonesian); code, comments, and docs in English.

## 6. Ask before

Changing architecture or the EAX spec, enabling live trading, altering safety defaults, deleting or weakening tests, letting adaptive research touch live parameters, or any action not reversible by git.
