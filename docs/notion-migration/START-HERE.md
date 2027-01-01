# EAX — GitHub single source of truth

Owner instruction, 2027-01-01 WIB: GitHub `main` is the active single source of truth across agents. The cutover is pinned to [be7ea81](https://github.com/aiakunriset-dot/eax-adaptive-mt5/commit/be7ea81a2bfc28b6970582f71837235d1764bc73) via [PR #4](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/4). Use Notion as a read-only historical archive and for attachment recovery.

## Read order
1. [AGENTS.md](../../AGENTS.md) and [quant-pro](../../.agents/skills/quant-pro/SKILL.md).
2. [Master Decision Register](master-decision-register.md) — authoritative imported owner decisions; latest explicit applicable owner decision wins. New owner decisions are append-only records under docs/journal/ with exact approval and supersession, not edits to historical snapshots.
3. [Active design](../spec/ACTIVE-DESIGN.md), [handoff](../spec/HANDOFF-CURRENT.md), [TS](technical-specification.md), [PRD review candidate](prd-review-candidate.md). PRD remains HOLD.
4. [SOP and shared memory](shared-memory.md), [engineering protocol and conflict register](current-design-and-protocol.md), [archive index and owner queue](archive-indexes.md).
5. [D05 latest review and WP02 dossier](d05-latest-review.md), [reference proof](d05-reference-evidence.md), and subsequent journal records. Historical grill/audit: journal-batch-01 through 12 and archive-* files here. Original Notion links are provenance, not mandatory dependencies.
6. [Codex cutover ACK and task reconciliation](../journal/20270101-codex-eax-ssot-01.md) and [recovered evidence manifest](../../reports/wp01-20270101/recovery-manifest.json).

## Cross-agent workflow
- One writer per scope, independent reviewer, isolated branch, owner merge. Local agents fetch origin, inspect status and HEAD; web agents read exact GitHub ref and record it. No automatic sync claims.
- Read existing task/decision/evidence before writing. Use one append-only journal file per task/agent, under docs/journal/YYYYMMDD-agent-task-id.md; unique filenames, no overwrite of other agent work. Include SOP ACK, WIB time, base MDR/ref/HEAD, owner authorization, scope, AC, changes, test commands/results, evidence paths, limitations, next action and status. Missing ACK = UNSYNCED.
- Pipeline remains Quant-Pro: inspect → design → develop → test → validate → audit → document → readiness; existing gates and authorization unchanged. Ideas: research → assess → GO/BLOCK. No duplicate specs, task systems or paid dependencies.
- Source/evidence artifacts in reports/ on task branch; cite commit and paths. Keep secrets, account identifiers and G7 data out of migrated evidence. No public sharing. Historical attachment references alone do not establish independent availability.
- If an agent cannot access GitHub, mark affected task BLOCKED/UNSYNCED; do not silently use an old Notion snapshot as current authority.

## Active state
Logical design FROZEN; DEVELOPMENT/PRD HOLD; G7 SEALED; NOT READY / DISARMED. D01 production writer Antigravity; Codex isolated non-trading proof only. D05-B verified scoped per independent review; D05-C JackJill(bar)_MTF candidate for technical compatibility, not production PIN selection or edge. C1–C4 plus native/custom rebind, closed-bar parity/prefix and resource isolation; provenance/license and owner scope required. F4 operational freshness and G0 research prerequisites remain open.

## Migration limitations
Source snapshots preserve original connector markup. Some attachment payloads and historical nested pages may remain unavailable; do not declare full archival parity until manifest and attachment hashes are verified. A blank source page is retained as blank. No MT5 tests rerun for migration. No changes to main until owner merge.
