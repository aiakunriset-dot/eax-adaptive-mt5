# AR02 execution preflight and AR03/F4 observation rule

**Status — AR02 BLOCKED before native execution. AR03/F4 rule PENDING OWNER APPROVAL.** Codex, 2027-01-02 13:32 WIB. Fresh ACK for tracked Quant-Pro SOP-EAX-20270101-01 after reading canonical AGENTS.md, MDR, DECISIONS, ACTIVE-DESIGN, HANDOFF-CURRENT and START-HERE. Isolated branch `proof/eax-ar02-immutable-ex5-20270102` at main base `be7ea81a2bfc28b6970582f71837235d1764bc73`. Owner authority is [PR #13 comment 8300715868](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/13#issuecomment-8300715868). The current PR #13 plan head is `01ccf5329af5bc8035b62217ec320499aed16f28`; [PR #12 closure](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12#issuecomment-8300725857) pins `13bc4645a4f0003fbb1c17c5aef7afaf69c18171`.

## AR02 safe preflight

The empty disposable fixture root exists at `reports/ar02-20270102/disposable-mt5-fixture` in this worktree. It is a preparation directory. The three source binaries remain at their existing terminal locations and were read only for size and SHA-256:

| Artifact | Observed bytes | Observed SHA-256 | Expected | Planned staged path under disposable Indicators |
| --- | ---: | --- | --- | --- |
| A · `TPV_PinProviderA.ex5` | 8,448 | `3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6` | Match | `EAX_AR02/v1.00/<full A digest>/TPV_PinProviderA.ex5` |
| B · `TPV_PinProviderB.ex5` | 8,324 | `c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9` | Match | `EAX_AR02/v2.00/<full B digest>/TPV_PinProviderB.ex5` |
| J · `JackJill(bar)_MTF.ex5` | 43,802 | `66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6` | Match | `EAX_AR02/v1.02/<full J digest>/JackJill(bar)_MTF.ex5` |

The existing R3 fixture records A/B output markers `1001.05` and `2002.050025` at its pinned inputs. The D05-C logs record J's compiled digest. These are archived evidence, not this run's output. Private-use J is approved for this isolated fixture. Upstream licensing remains unresolved and the binary remains private. No binary was staged or redistributed.

**Unresolved gate 1 — EURUSD history.** The previous fixture used an EURUSD historical cutoff around 2026-12-16 server time. The inspected owner directive does not identify an authorized non-G7 EURUSD history snapshot, exact approved interval and source, hash, or sealed G7 boundary for this run. Existing local tester history cannot be assumed authorized. Native AR02 execution remains blocked until the owner supplies or cites that exact approved fixture history and permits its use.

**Unresolved gate 2 — independent D05-C review.** [PR #10 comments](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/10) retain the previous Codex proof and report Claude's independent verdict pending. No later verdict appeared in inspected comments. The owner supplied a local Claude attachment package, `C:\EAX\EAX_CLAUDE_AUDIT_READY.zip`, 174,355 bytes, SHA-256 `124c092997b44454af94790cba8670894fef38947bda8d6e29edffa0eb8c1fa5`. Package availability does not satisfy independent review. The affected AR02 promotion waits for the review and disposition of material findings.

**Pending native acceptance after both gates close.** Stage each source into its own full-digest path inside the disposable root, reject preexisting differing bytes, verify source and destination hashes, pin tester dependencies, then run the targeted RED/GREEN fixture. Observe native A→B→A output, generation and consumer stale rejection, identical-request idempotence, missing/mismatch rejection, invalid reconfiguration preservation, active integrity failure, peer isolation and logical/API releases. J needs the archived closed-bar tuple at the approved cutoff. Confirm zero deals/trades. Record exact build, commands, hashes, logs and limits. Same-path hot replacement and universal cache claims remain outside scope. AR01/AR05 are preserved without a rerun.

## AR03/F4 final observation rule proposed for owner decision

**Native execution HOLD.** Approval in PR #13 covers preparation of contemporaneous reference and controlled fault cases. The owner must approve this rule, the exact demo account identity privately, EURUSD symbol and session, and reference method before any AR03 native call.

At each decision, entry eligibility requires `Connected && Synchronized && ValidCausalData && FreshnessVerified`. Bind evidence to the current connection/session epoch, binding generation, exact quote identity and closed source-bar cutoff. Capture broker quote event time, local monotonic receive time and decision time, independent same-feed reference observation time, reference identity, clock offset/resolution/uncertainty, and observed delivery order. The reference must be independently sampled from the approved Afterprime demo feed and must not derive its timing or quote from the subject fixture's own attestation. Report the reference's own latency and missing observations.

`FreshnessVerified` holds only when the owner-approved same-feed comparison establishes that the exact subject quote belongs to the current epoch and was delivered in the observed current feed sequence within the measured uncertainty. If the reference is unavailable, timestamps cannot be reconciled, delivery order is ambiguous, or the reference itself is stale, freshness is unknown and new risk is blocked. A quote may remain usable across several decisions only while the same evidence and reference observation remain valid under the approved expiry rule. The owner must specify that expiry rule using measured feed behavior. This proposal assigns no numeric age.

Invalidate the attestation on disconnect, reconnect, reinitialization, rebind, generation change, quote change, reference discontinuity, clock resynchronization or expiry. Reconnect alone does not restore eligibility. Require current connection and symbol/series sync, causal closed-bar data, a new current-epoch reference and valid timing evidence. Existing valid protection obligations follow their independent authority.

The approved fixture should record healthy feed, frozen subject against advancing reference, delayed subject delivery, a backlogged ordered burst, disconnect, reconnect before synchronization, rejection of old-epoch observations, and independently confirmed recovery. Separate actual demo observations from controlled faults and tester replay. RED controls must show that a timestamp-only attestation or reused prior-epoch attestation would admit a bad observation, and the GREEN gate rejects it. If the reference cannot distinguish a scenario, record INCONCLUSIVE and keep new risk blocked. No numeric timeout or production input is introduced here.

## Independent review and continuity

For Claude, the readable dossier is this journal together with [the pinned AR02–AR04 plan](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/871d6f5002cbb0ab509a54e2b2eba644299690da/docs/journal/20270102-codex-eax-core-technical-proof-plan.md), the source/digest table and any future authorized proof output. File attachment is owner-mediated. For each received finding, identify affected acceptance clause, pinned evidence, root cause, VALID/INVALID/INCONCLUSIVE disposition, minimal approved remedy, negative control and independent re-review. Architecture review is assigned to ChatGPT. No Claude finding has yet been received.

Preserved checkpoints are PR #5/#6/#7 provenance; PR #10 D05-C evidence `9cf39f050e4f1c03b07e5c953a4627594ca3287f` and continuation `4fea851f088b9634569af50ef426f4af5b850350`; PR #11/#12/#13 documentation; WP01 F3/F4/F5; scoped D05-B; AR04 HOLD; WP02/G0 BLOCKED; Dukascopy downloader and Antigravity optimization ownership; and deferred OPS-LOCAL-01/02 and OPS-ICM-01. No repository synchronization or merge was performed. D01, Quant-Pro, owner merge, logical design FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED and DISARMED remain in force.

## Complete continuation prompt

```text
Resume from this AR02 preflight journal, current canonical main, PR #13 owner comment 8300715868 and PR #12 closure comment 8300725857. Read tracked Quant-Pro SOP-EAX-20270101-01, AGENTS.md, MDR, DECISIONS, ACTIVE-DESIGN, HANDOFF-CURRENT, START-HERE and current GitHub refs. Record a fresh ACK.

AR02 executor is Codex. The isolated proof worktree is proof/eax-ar02-immutable-ex5-20270102. A/B/J source hashes and lengths were verified. The disposable fixture root exists but no binaries were staged and no native proof ran. Before execution obtain the exact authorized non-G7 EURUSD fixture-history source, hash, interval and sealed boundary, then receive and disposition the independent Claude PR #10 review. Preserve the local private Claude ZIP digest and request owner-mediated attachment. If both gates close, stage immutable full-digest paths and execute only the approved AR02 RED/GREEN acceptance in the existing plan, recording zero-deal evidence and limitations.

Submit the AR03/F4 observation rule in this journal for a separate owner decision naming the exact Afterprime demo account, EURUSD session, independently timed same-feed reference and evidence expiry. AR03 native execution remains HOLD. Keep AR04 HOLD and WP02/G0 BLOCKED. Antigravity owns the downloader and optimization. Preserve PR #5–#13, WP01 F3/F4/F5, D05-B, and deferred OPS/ICM. Do not rerun AR01/AR05, merge, access G7, develop production EA or trade. D01, Quant-Pro, frozen design and DISARMED remain.
```
