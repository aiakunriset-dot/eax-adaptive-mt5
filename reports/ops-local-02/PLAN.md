# EAX-OPS-LOCAL-02 · Synthetic remote proof

Risk-critical infrastructure evidence under SOP-EAX-20270101-01 and the [owner mandate](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/8#issuecomment-8292144614). Base is OPS-LOCAL-01 with GitHub main as SSOT.

1. Preserve the existing local profile and audited scope. Verify current client access from actual configuration and authenticated evidence. Keep an independent client blocked where entitlement, login, or device access is missing.
2. Test first against an authenticated, loopback-only HTTPS Streamable HTTP proof. Reuse the fixed-file stdio gateway as the only reader. Start with a generated synthetic fixture, an ephemeral issuer, per-client machine credentials and a trust-pinned HTTPS certificate. Require audience, scope, client identity, lifetime and revocation checks before every request.
3. Verify request refusal, forked links, old tokens, client isolation, disconnect, clean restart and exact same-file SHA-256 across a nonce update. Fail closed before the file read on any authentication or authorization error. Publish only sanitized observations.
4. Hand off source and evidence to a separate reviewer. Propose explicit real EAX paths for a future approved read-only rollout. Real files and mobile/public reachability remain separate approval and deployment steps.
