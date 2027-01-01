# EAX-D05C-DELTA-01

Risk-critical isolated PIN proof. SOP-EAX-20270101-01. Owner authorized AR01 and AR05 against `bdfabaffb0de39ec4a1121a6ae6c4224b896255c` and the independent architecture review `8fa692e992979d298167befa48cf15809558fdc1`.

1. Derive RED from the exact previously compiled D05CProof source, then inject provider-specific assertions using live sample metadata and controlled buffer values. Reject invalid eligibility and prove an invalid sample cannot consume the first otherwise valid delivery.
2. Add a shared buffer-to-direction predicate at Read and Accept. GREEN chart/tester must pass the same assertions and retain C1–C4, alignment, right-extension and resource controls.
3. Strengthen evidence verification with exact assertion inventories and outcomes per host, final resource balance, strict journal checks, and a sealed path/hash inventory. Mutations must fail for their intended reasons in disposable in-memory copies.
4. Verify archived baseline hashes, publish immutable delta artifacts and request distinct Architecture Desk and Claude review. AR02–AR04 remain promotion blockers.
