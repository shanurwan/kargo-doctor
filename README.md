# kargo-doctor

Two read-only ways to answer "what is wrong with my Kargo?" before anyone has to ask for logs.

- **`kargo-doctor`**: a script that checks a live installation and prints a Markdown report. Each finding has a level, a stable code, the evidence Kargo itself recorded, and the next command to run. `kargo-doctor why <project>/<stage>` explains why one Stage is not getting new Freight. `--ticket` prints a short, redacted block to paste into a support ticket.
- **`kargo-support-bundle.yaml`**: a [troubleshoot.sh](https://troubleshoot.sh) spec that collects the Kargo control plane, its logs and Kargo's resources into one archive, and analyzes them. It uses the same format as the support bundle Akuity documents for its Argo CD agent, which does not cover Kargo.

Both were built against failures reproduced on a lab cluster (k3s v1.35.8, Kargo v1.12.8, Argo CD v3.6.4). See [`lab/`](lab). `kargo-doctor --api` also checks Kargo on the Akuity Platform, where the control plane is hosted and only the agent runs in your cluster; it was tested against a trial instance (Kargo v1.12.8-ak.0).

## What it catches

| Finding | How it shows up for users | Check |
|---|---|---|
| Warehouse cannot reach a git repo | `fatal: could not read Username for 'https://github.com'`. This looks like an auth problem, but GitHub returns the same 401 when the URL is wrong | Warehouse `Ready=False`, translated hint ([KD-009](#kd-009)) |
| Warehouse cannot list image tags | `error listing tags … DENIED` | Warehouse `Ready=False`, translated hint ([KD-009](#kd-009)) |
| Subscription matches nothing | `No references discovered for image repository …`: the registry is reachable, but the constraint or tag prefix excludes every tag | Warehouse `Ready=False`, translated hint ([KD-009](#kd-009), [KD-010](#kd-010)) |
| Argo CD app not opted in to the Stage | Promotion `Errored`: `Application "…" is not authorized` | Compares the app's `kargo.akuity.io/authorized-stage` annotation with the Stage, and prints the exact `kubectl annotate` fix ([KD-017](#kd-017), [KD-018](#kd-018)) |
| Auto-promotion "not working" | Policy enabled, Freight present, no Promotion. Kargo applies a ProjectConfig change only on the Stage's next reconcile, up to 5 minutes later ([#5590](https://github.com/akuity/kargo/discussions/5590)) | Prints `kargo refresh stage` ([KD-014](#kd-014)) |
| Freight never reaches a later Stage | The Freight exists but cannot be selected for this Stage | `why` names the upstream Stage that has not verified it, or the soak time still to run ([KD-023](#kd-023)) |
| Nothing promotes, and nothing errors | Auto-promotion is off for the Stage, or held after someone promoted other Freight by hand | `why` matches the ProjectConfig policies (name, `glob:`, `regex:`, label selector) and reads the Stage's auto-promotion holds ([KD-024](#kd-024), [KD-025](#kd-025)) |
| Promotion stuck in Running | Usually waiting on an Argo CD sync or health | `why` shows the running step and each Argo CD app's sync, health and operation ([KD-026](#kd-026)) |
| Removed resources never pruned | Promotion Succeeded and Stage Healthy, but the Argo CD app stays OutOfSync because `argocd-update` never prunes ([#6765](https://github.com/akuity/kargo/discussions/6765)) | Argo CD resources with `requiresPruning` on apps without auto-sync ([KD-019](#kd-019)) |
| CLI and server versions differ | The CLI cannot connect, or promotions fail, after an upgrade ([#5645](https://github.com/akuity/kargo/issues/5645), [#5697](https://github.com/akuity/kargo/issues/5697), [#6134](https://github.com/akuity/kargo/issues/6134)) | Client vs server minor version ([KD-003](#kd-003)) |
| Objects nobody reconciles | Warehouses and Stages sit with no status and no error, while the Project says Ready. With sharded controllers (each Akuity Platform agent is a shard) nothing handles unsharded objects until one agent is the default shard | Empty status, grouped by shard, compared with the shards the controllers serve ([KD-020](#kd-020)) |
| Control plane not healthy | Anything | Deployment readiness, restarts and OOMKills, cert-manager Certificates for the webhooks ([KD-004](#kd-004) to [KD-007](#kd-007)) |
| Repeating controller errors | Logs are long and repetitive | Groups the last N minutes of `ERROR` lines by cause, with a hint per group ([KD-008](#kd-008)) |

Example outputs from the lab: [`lab/example-report.md`](lab/example-report.md), [`lab/example-why.md`](lab/example-why.md), [`lab/example-ticket.md`](lab/example-ticket.md), [`lab/example-bundle-analysis.md`](lab/example-bundle-analysis.md), and on the Akuity Platform [`lab/example-report-akuity.md`](lab/example-report-akuity.md).

## Use

```bash
# live check (needs kubectl and jq; read-only)
./kargo-doctor                     # all Projects
./kargo-doctor --project my-project --since 2h

# why is this Stage not getting new Freight?
./kargo-doctor why my-project/prod

# a short block to paste into a support ticket (works with both of the above)
./kargo-doctor --ticket
./kargo-doctor why my-project/prod --ticket --redact-names

# Kargo on the Akuity Platform: log in to the instance with the kargo CLI, point kubectl at the
# cluster running the agent; Argo CD apps are checked if ARGOCD_SERVER and ARGOCD_AUTH_TOKEN are set
kargo login https://<instance>.kargo.akuity.cloud --admin   # or --sso
./kargo-doctor --api                # agent namespace defaults to akuity
./kargo-doctor --api why my-project/prod

# support bundle (add your Project namespaces in the spec first)
kubectl krew install support-bundle
kubectl support-bundle ./kargo-support-bundle.yaml
```

`why` walks the gates Freight passes on its way into a Stage, in order, and stops at the first one that blocks:

| Gate | Question |
|---|---|
| G0 | Does the Stage exist, and has a controller reconciled it? |
| G1 | Where does its Freight come from? Is each Warehouse Ready, and has it produced Freight? |
| G2 | Is the newest Freight available to this Stage: direct, approved, or verified (and soaked) in the upstream Stages, following the `All` / `OneOf` availability strategy? |
| G3 | Is that Freight already current? Then nothing is wrong. |
| G4 | Is auto-promotion on for this Stage, with no hold? If so, does a Promotion exist yet? |
| G5 | Did the latest Promotion succeed? |
| G6 | Did verification of the current Freight pass? |

It prints a checklist, then Kargo's evidence for the blocking gate and the command to run.

`--ticket` prints about 30 to 60 lines: the Kargo, CLI, Argo CD and Kubernetes versions, the mode, the controller shards, the findings sorted by severity with one evidence line each, and the next commands. It always redacts bearer and basic tokens, passwords and other `key=value` secrets, credentials inside URLs, email addresses, and long base64 or hex strings (40-character Freight IDs and commit SHAs, and `sha256:` digests, are kept). `--redact-names` also replaces project, Stage, Warehouse and app names with short hashes. The same name always gets the same hash, so a ticket stays readable. Read the block before you paste it: redaction is pattern-based.

`kargo-doctor` exits 1 if it found a critical problem, so it can gate a CI job or an upgrade. `why` exits 1 if a gate blocks.

## Limits

- Promotion steps are read from each Stage's inline `promotionTemplate`. Steps inside `PromotionTask`s are not expanded yet.
- The hints are heuristics drawn from real failures; the evidence line always shows Kargo's own message, so you can judge.
- `why` follows the first origin whose newest Freight is not current. With several origins, run it again after a fix.
- The support bundle collects only the namespaces you list. Secrets are not collected. It is for self-hosted Kargo; on the Akuity Platform the Kargo resources are not in your cluster.
- With `--api`, the kargo CLI must be logged in to the same instance you want checked.

## Reproduce the lab

```bash
kubectl apply -f lab/broken.yaml          # bad image, bad git repo, Argo CD app without authorization
./lab/pending-auto-promotion.sh           # auto-promotion enabled after Freight exists
./kargo-doctor
./kargo-doctor why kd-broken/unauthorized-app
./kargo-doctor why kd-pending/dev         # within 5 minutes of the script
```

The pruning finding comes from [argo-support-casebook](https://github.com/shanurwan/argo-support-casebook/tree/main/cases/kargo-6765-prune-without-autosync).

## Finding reference

Every finding in the report links here. The codes do not change between versions.

### KD-001

**The Kargo API did not answer** (`--api` only). The kargo CLI is not logged in, its session expired, or it points at another instance. Fix: `kargo login <instance URL>`, then rerun.

### KD-002

**No Kargo API Deployment found.** Kargo is in another namespace, or the control plane is hosted. Fix: pass `--kargo-namespace`, or use `--api` for the Akuity Platform.

### KD-003

**CLI and server minor versions differ.** Login or promote fails after an upgrade. Several releases changed the API between minors. Fix: install the CLI that matches the server. See [#5645](https://github.com/akuity/kargo/issues/5645), [#5697](https://github.com/akuity/kargo/issues/5697), [#6134](https://github.com/akuity/kargo/issues/6134).

### KD-004

**A control plane Deployment is not fully ready.** Anything can fail: the UI, the webhooks, reconciles. Fix: `kubectl -n <ns> describe deploy <name>` and read its logs.

### KD-005

**A control plane Pod restarted.** Slow or flaky behaviour. An `OOMKilled` restart means the memory limit is too low. Fix: raise the limit in the chart values, or read `kubectl logs --previous`.

### KD-006

**A cert-manager Certificate is not Ready.** Kargo's webhooks reject or time out on every write. Fix: check cert-manager's logs and the Issuer.

### KD-007

**No Kargo controller Deployment found.** Nothing reconciles. Fix: pass `--kargo-namespace`; the Akuity Platform agent runs in `akuity`.

### KD-008

**A controller error repeats.** The same `ERROR` line many times in the log window. The report groups them by cause and adds a hint when it knows the error.

### KD-009

**A Warehouse is not Ready.** No new Freight. The evidence is the Warehouse's own message, translated: a wrong repo URL (GitHub answers 401 for repos that do not exist), a missing credential Secret, a registry that denies tag listing, or a constraint that matches nothing. Fix: the hint in the report, then `kargo refresh warehouse`. A Warehouse in the middle of a scheduled discovery (`DiscoveryInProgress`) is not reported.

### KD-010

**A Warehouse is Ready but has produced no Freight.** It reaches the source, but its subscription excludes everything. Fix: check the semver range, a leading `v` in tags, allow/ignore patterns and path filters.

### KD-011

**The last Promotion Errored or Failed.** The Stage stays on old Freight. The evidence is the Promotion's message. Kargo does not auto-promote the same Freight again after a failed Promotion, so after the fix promote it by hand: `kargo promote --project=<p> --freight=<freight> --stage=<s>`.

### KD-012

**A Stage is not Ready.** The Stage's own Ready condition is False. Fix: read the reason in the evidence.

### KD-013

**A Stage is Unhealthy.** Its health checks (usually Argo CD apps) report problems. Fix: open the Stage, or `kargo get stage --project=<p> <s> -o yaml`.

### KD-014

**Auto-promotion is on, Freight is available, and no Promotion exists.** Users say auto-promotion is broken. Kargo applies a ProjectConfig change only on the Stage's next reconcile, every 5 minutes or when Freight or Promotions change. `why` shows whether the Stage status already reflects the policy. Fix: `kargo refresh stage --project=<p> <s>`. See [#5590](https://github.com/akuity/kargo/discussions/5590).

### KD-015

**An Argo CD app was not checked** (`--api` only). Fix: set `ARGOCD_SERVER` and `ARGOCD_AUTH_TOKEN` (a read-only account) to include Argo CD apps.

### KD-016

**A Stage updates an Argo CD app that does not exist.** The Promotion fails at the `argocd-update` step. Fix: the app name or namespace in the step.

### KD-017

**An Argo CD app uses a glob in `kargo.akuity.io/authorized-stage`.** Kargo v1.12 rejects globs, so the Promotion errors. Fix: list each Stage, comma-separated: `<project>:<stage>,<project>:<other-stage>`.

### KD-018

**An Argo CD app is not authorized for the Stage.** Promotion `Errored`: `Application "…" is not authorized`. Kargo only updates apps that opt in. Fix: `kubectl -n <ns> annotate application <app> kargo.akuity.io/authorized-stage=<project>:<stage> --overwrite` (keep any Stages it already lists), then promote again.

### KD-019

**Argo CD resources wait to be pruned.** The Promotion Succeeded and the Stage is Healthy, but the app stays OutOfSync. `argocd-update` never sets the prune flag, and the app has no auto-sync. Fix: `argocd app sync <app> --prune`, or prune on every promotion as in [argo-support-casebook](https://github.com/shanurwan/argo-support-casebook/tree/main/cases/kargo-6765-prune-without-autosync). See [#6765](https://github.com/akuity/kargo/discussions/6765).

### KD-020

**Objects no controller has reconciled.** Warehouses or Stages have an empty status and no error, while the Project says Ready. A controller only handles objects whose shard matches its own, and only the default controller handles objects without a shard. Fix: set `spec.shard` to a shard that exists, deploy a controller for that shard, or on the Akuity Platform make one agent the default shard (`akuity kargo agent update --default-shard`).

### KD-021

**The Stage does not exist** (`why`). Fix: check the spelling and the Project; the report lists the Stages it found.

### KD-022

**A requested Warehouse or upstream Stage does not exist** (`why`). The Stage can never get Freight. Fix: `spec.requestedFreight` on the Stage.

### KD-023

**The newest Freight is not available to the Stage yet** (`why`). It has not been verified in the upstream Stage (any one for `OneOf`, every one for `All`), or the `requiredSoakTime` has not passed. The report names the upstream Stage. Fix: run `why` on that Stage, or approve the Freight: `kargo approve --project=<p> --freight=<freight> --stage=<s>`.

### KD-024

**Auto-promotion is off for the Stage** (`why`). No ProjectConfig promotion policy matches the Stage, or the matching one has `autoPromotionEnabled: false`. The first matching policy wins; names can be exact, `glob:` or `regex:`, and can be combined with a label selector. Fix: `kargo promote --project=<p> --freight=<freight> --stage=<s>`, or enable auto-promotion for the Stage.

### KD-025

**Auto-promotion is on hold for an origin** (`why`). Someone promoted Freight other than the auto-promotion candidate, so Kargo paused auto-promotion for that Warehouse (Kargo v1.11 and later). The evidence names the Promotion and actor. Fix: `kargo promote --project=<p> --warehouse=<warehouse> --stage=<s>`; when it succeeds the hold is cleared.

### KD-026

**A Promotion is still Pending or Running** (`why`). Often it waits on an Argo CD sync or health check. A Stage runs one Promotion at a time. The evidence shows the running step and each Argo CD app's sync, health and operation. Fix: `kargo get promotions --project=<p> --stage=<s>`, then the Argo CD app.

### KD-027

**Verification of the current Freight failed** (`why`). Downstream Stages will not get this Freight. The evidence has the verification message and the AnalysisRun. Fix: read the AnalysisRun, then rerun with `kargo verify stage --project=<p> <s>`.
