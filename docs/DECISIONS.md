# Decisions — active pointer and historical record

**Current baseline: MDR-20261231-29, logically frozen by MDR-20270101-01 · physical contract PARTIALLY VERIFIED.**

Canonical owner decisions: [GitHub MDR](notion-migration/master-decision-register.md) plus subsequent explicitly approved entries under `docs/journal/`. Start at [GitHub SSOT](notion-migration/START-HERE.md). Notion is historical provenance only. Active repo mirror: [ACTIVE-DESIGN.md](spec/ACTIVE-DESIGN.md). Technical handoff: [HANDOFF-CURRENT.md](spec/HANDOFF-CURRENT.md). Do not treat this index as a second decision register.

LOGICAL DESIGN FROZEN · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.

| ID | Current reading |
| --- | --- |
| D01 | Antigravity remains the designated code writer; owner merges. Repository is the versioned implementation/evidence record; the MDR is authoritative for owner decisions. Documentation-only sync explicitly requested by owner. |
| D02–D03 | Historical proposals for v2.1 / v1.3 and a thin PRD are not a current authorization. Use MDR-29 and FDC; PRD remains HOLD. No new PRD decision made here. |
| D04 | V1 ends at demo (MDR Q6); demo still HOLD; no live. |
| D05 | D05-B native compatibility proof VERIFIED in its bounded scope. D05-C is the owner-authorized isolated custom proof. Production PIN selection and operational F4 freshness remain open. See the [D05 review](notion-migration/d05-latest-review.md) and [Codex task handoff](journal/20270101-codex-eax-ssot-01.md). |

## Historical decisions as recorded on 2026-12-27

The original rows below are retained for provenance; do not apply them in place of the current MDR.

| Date | ID | Decision | Status |
|---|---|---|---|
| 2026-12-27 | D01 | Antigravity is the only code writer; repo is the source of truth | agreed |
| 2026-12-27 | D02 | v2.1 is the PRD base | OPEN |
| 2026-12-27 | D03 | PRD is thin and references v2.1/v1.3 | OPEN |
| 2026-12-27 | D04 | v1 ends at demo, no live | OPEN |
| 2026-12-27 | D05 | First PIN source (.mq5 or .ex5) | OPEN |
