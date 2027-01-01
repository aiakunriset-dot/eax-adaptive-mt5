# D05-C promotion blockers AR02–AR04

**NOT VERIFIED. Owner approval pending.** Risk-critical plan under SOP-EAX-20270101-01, MDR-20270101-01/02, TS-03 and the [D05-C architecture review](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/8fa692e992979d298167befa48cf15809558fdc1/docs/journal/20270101-chatgpt-eax-d05c-review-01.md). Anchor future proof to `9cf39f050e4f1c03b07e5c953a4627594ca3287f`. Use one isolated proof branch and one writer per scope. Scope is a non-trading native fixture and read-only analysis of development evidence. The approval must identify the allowed demo feed, history sources and fault capture methods. Production parameters, original provider source, readiness and owner merge authority are outside scope.

## AR02 · Custom artifact identity

**Proposed mechanism:** use an immutable versioned EX5 path for each approved artifact, with the path tied to an expected digest. At controlled staging, confirm the file bytes match the expected SHA-256 and the target path is new or byte-identical. The proof deployment owner controls writes to the staged directory through the run. A different artifact gets a different path even when its display name stays the same. Include the resolved path and verified digest in the binding identity alongside version, typed inputs, symbol and timeframe. Reuse generation invalidation and scoped ownership at the existing rebind boundary. If immutability or exact identity cannot be established, reject the candidate. If a binding's existing artifact is known or suspected to have lost integrity, inhibit delivery for that binding and reject its pending observations pending a trusted rebind. Peer bindings with independent valid identities must retain their own generation and observations.

**Alternative assessed:** same-path change detection can compare hashes at staging and rebind, but those checks establish bytes only at those boundaries. A runtime watcher or periodic hash introduces a detection gap and still needs proof about the artifact loaded by an existing terminal handle and any cached instance. Same-path replacement is outside the proposed proof. Return it to owner review if it becomes a hard requirement.

| Check | Falsifiable expected result |
| --- | --- |
| Stage known A and B with distinct observable fixture payloads under separate digest-qualified paths, then A → B → A | Log actual path, digest, typed config, handle ownership, generation and payload marker. Each accepted artifact switch invalidates observations from the previous generation. Same exact config is a no-op. Native output identifies the current loaded fixture independently of the path string. |
| Different bytes under A's claimed identity, or missing/unverified file | Staging fails before new delivery. Verified A can be preserved after an invalid request for another target. A itself becoming untrusted blocks that binding until verified rebind. An unaffected peer and retained shared native references remain usable. |
| RED stale-identity or stale-generation control | An intentionally bypassed check admits the faulty observation. GREEN rejects it in the same native fixture and preserves peer state. |

## AR03 · Operational F4

Record demo broker observations with native connection state, terminal/session epoch, symbol and series synchronization, server quote timestamp, local monotonic receive/decision order, the exact quote tuple, closed source-bar timestamp and binding generation. Keep clock domains separate and disclose timestamp resolution and any offset evidence. Compare feed receipt with an independently timed authorized reference of the same feed or an approved controlled interruption with observed release order. Reuse the existing eligibility boundary. Require all four conditions on the same observation: `Connected && Synchronized && ValidCausalData && FreshnessVerified`. Bind freshness evidence to the current quote, epoch and generation. Clear it across disconnect/reconnect, reinit and rebind before evaluating new eligibility. A valid causal timestamp and a changing quote do not establish delivery timeliness by themselves.

| Case | Evidence and expected result |
| --- | --- |
| Healthy reference | Match the broker quote and causal source bar on a synchronized current connection. Eligibility can pass only once freshness is independently supported under the owner-approved rule. |
| Frozen | Observe a controlled hold or a reference feed that advances while the subject retains a quote. Old evidence cannot authorize entry. If no reference establishes a freeze, record the scenario as inconclusive and block eligibility. |
| Delayed and backlogged | Capture separately the controlled delayed delivery and the ordered burst of older ticks after a stall. Log event time and arrival/decision order. Advancing arrivals, backlog drain and a server timestamp after bar close are insufficient by themselves. Block until current-epoch evidence establishes recovery. |
| Disconnect and recovery | Demonstrate native loss of connection and stale epoch rejection. Reconnect alone leaves the gate closed until symbol/series sync and valid, causal and fresh data are re-established. |
| RED control | Reuse a prior-epoch attestation or treat causal timestamp alone as freshness. The control must produce an eligibility violation detected by the verifier. |

Keep actual demo broker captures distinct from injected controls and tester replay. If the scenario cannot be observed or the evidence cannot discriminate timely from late input, mark it **BLOCKED** or **NOT VERIFIED** and keep the gate closed. Collect evidence for owner review of the decision rule. The plan defines no timeout, age threshold or production parameter.

## AR04 · Independent historical causality

Select authorized development-only history snapshots before execution. Record hashes, symbol and bar metadata, server timezone/session schedule, actual first loaded bar, cutoff, exact overlap and warmup contract. Create separate native contexts for a longer history, an independently left-truncated history and a run with the same prefix plus a controlled future suffix. Confirm the terminal did not backfill the truncated left side. Compare matching closed source bars for the active M1/M5/M15 frames. Use exact time/shift identity and report direction and numeric differences. Apply the established fixture tolerance only to comparisons for which it is valid. Attribute early differences to observed warmup or initialization evidence and retain unexplained mature divergence for review.

| Check | Falsifiable expected result |
| --- | --- |
| Warmup and independent history start | Capture load/init boundaries, below-minimum, exact-minimum and mature overlap. Insufficient or unconfirmed source data is ineligible. Report direction/value results by loaded history start. A material difference after declared readiness blocks any equivalent-history claim. |
| Closed-bar grid, missing bars and session boundaries | Exercise cutoff on each active TF boundary, before and after the boundary, and around a session gap or reopen. Log source open/close, shift, expected grid and copy count. Reject a forming, missing, misaligned or substituted bar; a valid prior session bar is eligible only when it is the exact approved source for that decision. |
| Prefix invariance and RED | Compare causal observations through a common cutoff before and after independently appended/perturbed future data in a separate context. Inject one future-dependent path or closed-bar revision in the fixture and show the comparison detects it. Scope conclusions to the tested symbols, windows, TFs and provider build. |

## Execution and handoff gate

After approval, pin the approved artifact paths, demo host/build, allowed development history manifests and F4 observation method in a new isolated branch. Use the archived native driver in `../run_native.py` and reuse `../delta-01/verify.py` for compatible evidence checks. Review exact source changes before issuing execution commands. Record the RED/GREEN commands, results, negative controls, source and log hashes, raw-to-derived lineage, and zero-deal/trade tester report with the branch and commit. Submit to Architecture Desk and Claude for separate review. Keep all unavailable evidence and unresolved causality explicit. Owner approval of this plan is the next gate for native work.
