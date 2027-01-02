# EAX-AR02-NATIVE-SYNTH-REMEDIATION-01 · Claude delta review

Review the frozen subject 48e520b3e6f6bcd0aa8cbc6ad6d4f50ea3890599, QA baseline 0473f0557a89702c8b7723c25d78c4306d688b23 and oracle a561d25bb12d735901325f83c2b282ac1b0b3810. The outer package contains exact prior audit.py and the original AG ZIP alongside the delta. No Git, network, MT5 installation or binaries required for review.

Check the outer SHA-256 from the PR before safe extraction. Inspect scripts. Run in the extracted directory with Python 3.14 and standard library.

```text
python -B -I verify_delta.py
```

Expect exit 0 and stdout JSON equal to verification.json. The verifier authenticates the original archive before extracting it into temporary storage, invokes its existing subject checks and extends the pinned QA replay. The delta manifest uses UTF-8 with LF. Verification output and manifest are excluded from self-hashing. Check external pins separately. Independently reproduce the eight counterexamples, ordering and incomplete retirement failures, compare the two sets of 90 raw rows, and review the exact failed IDs. Inspect DeltaChecks.mqh and kernel.diff for causal vs baseline discrimination. Trace ND02 NEXT to ND03 START and verify the positive baseline bypass in DeltaBaseline. Review the negative compile and dedicated seam. Report limitations and an independent disposition. No runtime request.

## Recorded build and dispatch

Historical reproduction details only. Use the approved offline sandbox with its enforced account filters and disposable roots. No production configuration. The local build folder EAX-AR02-Delta01 held unmodified fixture/Manufactured.mqh and subject/AR02SubjectKernel.mqh from the inner archive. DeltaRed includes that kernel, with its OnStart renamed by the wrapper. Only after ND01 RED, add DeltaKernel.mqh and DeltaChecks.mqh. Compile each wrapper individually with the existing pinned editor. Actual PowerShell invocation with target set to the absolute mq5 path follows.

```powershell
$editor=Join-Path $env:TEMP 'TPV29Lab/MetaEditor64.exe'
$p=Start-Process -FilePath $editor -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -PassThru -Wait
```

Build order was Red, Green, Forbidden, Restart, Baseline, Reconfirm, Auth, Ready, Commit, Owner, Causal, Ledger, Forget, all prefixed Delta. MetaEditor reported exit 1 on valid compiles and 0 on the deliberate negative. Use the log Result and EX5 presence. Local compiler paths removed from published logs.

Four separate empty roots ND01 through ND04 under the existing disposable-mt5-fixture. Verified terminal hash from NSG01 and read-only indicator copies from NSS0 at the same version and digest paths against the sealed pins. Staged only the service EX5 listed per process in provenance.json. Redirected child profile, Documents, roaming, local and temp under each root, checked SHGetFolderPathW and no inherited account/chart. Python subprocess.Popen with hidden startup, working directory root, arguments [absolute terminal64.exe, /portable]. PID-scoped Navigator Services, cancel account wizard, Add Service with Allow Algo Trading unchecked. Remove each stopped instance with confirmation, check zero instances, close that terminal and observe exit. No use of the active terminal. ND02 and ND04 required a second UI attachment to the same PID after the first probe preceded window readiness. ND01 Enter on the service first logged missing mq5 in the disposable Services directory. Add Service then executed the compiled EX5 once.

Native files are UTF-16 logs converted to UTF-8 LF. Terminal projections retain services, indicators, MCP bind errors, compiler notices, failed community authorization and exit events. Raw log digests, local binary hashes and process observations are operator evidence. No original binary or machine-private log redistribution. Reproducing these observations independently requires the host. This fixture uses a generated continuous minute grid from epoch, never broker sessions. No edge, wall clock freshness, crash recovery, persistence or physical memory claim.
