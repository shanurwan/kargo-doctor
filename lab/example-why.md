# kargo why: example output

Real runs against the lab (k3s v1.35.8, Kargo v1.12.8, Argo CD v3.6.4). Each section shows the command and its full output.

## 1. Promotion errors: Argo CD app not authorized (blocks at G5)

$ ./kargo-doctor why kd-broken/unauthorized-app

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `kd-broken/unauthorized-app`

Context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `kd-broken/unauthorized-app` not getting new Freight?
- ✓ G0 Stage exists and is reconciled (shard default; Ready=False LastPromotionErrored)
- ✓ G1 Freight sources: Warehouse wh-ok (Ready, 1 Freight; direct)
- ✓ G2 Newest Freight is available: bold-owl (84f4d0c) from wh-ok (direct from the Warehouse)
- ✓ G3 Not current yet: Stage has nothing from wh-ok, newest is bold-owl (84f4d0c)
- ✓ G4 A Promotion exists for 84f4d0c (ProjectConfig policy stage: unauthorized-app, autoPromotionEnabled: true)
- ✗ **G5 Latest Promotion unauthorized-app.01m967scyn579b0pmwc6brvkg4.84f4d0c Errored: Argo CD app kd-unauthorized is not authorized**
- – G6 Verification: not checked

### Blocked at G5
- ❌ **Argo CD app argocd/kd-unauthorized is not authorized for Stage unauthorized-app** · [KD-018](https://github.com/shanurwan/kargo-doctor#kd-018)
  - Evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized (annotation kargo.akuity.io/authorized-stage="<missing>")
  - Next: kubectl -n argocd annotate application kd-unauthorized kargo.akuity.io/authorized-stage=kd-broken:unauthorized-app --overwrite; then: kargo promote --project=kd-broken --freight=84f4d0cae824d4b793e4845ba2230cc791deff64 --stage=unauthorized-app

## Summary
- Blocked at G5. 1 critical, 0 warning finding(s).

Exit code: 1

</details>
## 2. Auto-promotion enabled after Freight exists (blocks at G4)

Set up with `./lab/pending-auto-promotion.sh`, then run straight away:

$ ./kargo-doctor why kd-pending/dev

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `kd-pending/dev`

Context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `kd-pending/dev` not getting new Freight?
- ✓ G0 Stage exists and is reconciled (shard default; Ready=False NoFreight)
- ✓ G1 Freight sources: Warehouse wh (Ready, 1 Freight; direct)
- ✓ G2 Newest Freight is available: plundering-butterfly (e522eaf) from wh (direct from the Warehouse)
- ✓ G3 Not current yet: Stage has nothing from wh, newest is plundering-butterfly (e522eaf)
- ✗ **G4 Auto-promotion is on, Freight is available, but no Promotion yet**
- – G5 Latest Promotion: not checked
- – G6 Verification: not checked

### Blocked at G4
- ⚠️ **Stage dev has auto-promotion on and available Freight, but no Promotion yet** · [KD-014](https://github.com/shanurwan/kargo-doctor#kd-014)
  - Evidence: ProjectConfig policy stage: dev, autoPromotionEnabled: true, but the Stage status still says autoPromotionEnabled: false, so the Stage has not reconciled since the policy changed. The Stage reconciles every 5 minutes, or when Freight or Promotions change (#5590).
  - Next: kargo refresh stage --project=kd-pending dev

## Summary
- Blocked at G4. 0 critical, 1 warning finding(s).

Exit code: 1

</details>
Then the command it prints:

```
$ kargo refresh stage --project=kd-pending dev
Stage 'kd-pending/dev' refreshed
```

$ ./kargo-doctor why kd-pending/dev

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `kd-pending/dev`

Context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `kd-pending/dev` not getting new Freight?
- ✓ G0 Stage exists and is reconciled (shard default; Ready=True Verified)
- ✓ G1 Freight sources: Warehouse wh (Ready, 1 Freight; direct)
- ✓ G2 Newest Freight is available: plundering-butterfly (e522eaf) from wh (direct from the Warehouse)
- ✓ G3 Already current: plundering-butterfly (e522eaf) is current. Nothing is waiting to be promoted.
- – G4 Auto-promotion: not needed
- ✓ G5 Latest Promotion dev.01m9dy6cws3t3e4hsj8vkqr4ee.e522eaf Succeeded
- ✓ G6 Verification not configured; Kargo marked the current Freight verified

Nothing is blocking.

## Summary
- Nothing is blocking. 0 critical, 0 warning finding(s).

Exit code: 0

</details>
## 3. Healthy Stage, newest Freight already current

$ ./kargo-doctor why k6765/http-prune

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `k6765/http-prune`

Context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `k6765/http-prune` not getting new Freight?
- ✓ G0 Stage exists and is reconciled (shard default; Ready=True Verified)
- ✓ G1 Freight sources: Warehouse wh (Ready, 1 Freight; direct)
- ✓ G2 Newest Freight is available: banking-starfish (e522eaf) from wh (direct from the Warehouse)
- ✓ G3 Already current: banking-starfish (e522eaf) is current. Nothing is waiting to be promoted.
- – G4 Auto-promotion: not needed
- ✓ G5 Latest Promotion http-prune.01m9667mbq8dt4k0rbeq2p7stn.e522eaf Succeeded
- ✓ G6 Verification not configured; Kargo marked the current Freight verified

Nothing is blocking.

## Summary
- Nothing is blocking. 0 critical, 0 warning finding(s).

Exit code: 0

</details>
## 4. Stage that no controller owns (blocks at G0)

A temporary Stage with `spec.shard: ghost` (Kargo copies it to the `kargo.akuity.io/shard` label); this lab has only the default controller.

$ ./kargo-doctor why kd-ghost/orphan

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `kd-ghost/orphan`

Context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `kd-ghost/orphan` not getting new Freight?
- ✗ **G0 Stage orphan has never been reconciled (shard: ghost)**
- – G1 Freight sources: not checked
- – G2 Newest Freight is available: not checked
- – G3 Already current: not checked
- – G4 Auto-promotion: not checked
- – G5 Latest Promotion: not checked
- – G6 Verification: not checked

### Blocked at G0
- ❌ **Stage orphan has never been reconciled by any Kargo controller (shard: ghost)** · [KD-020](https://github.com/shanurwan/kargo-doctor#kd-020)
  - Evidence: Empty status, created 14 min ago. Controllers seen: kargo-controller (shard none, default).
  - Next: No controller in kargo serves shard ghost. Set spec.shard to a shard that exists (or remove it to use the default controller), or deploy a controller with SHARD_NAME=ghost.

## Summary
- Blocked at G0. 1 critical, 0 warning finding(s).

Exit code: 1

</details>
## 5. Freight waiting on an upstream Stage (blocks at G2)

$ ./kargo-doctor why kd-ghost/downstream

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `kd-ghost/downstream`

Context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `kd-ghost/downstream` not getting new Freight?
- ✓ G0 Stage exists and is reconciled (shard default; Ready=False NoFreight)
- ✓ G1 Freight sources: Warehouse wh (Ready, 1 Freight; after leaky (OneOf))
- ✗ **G2 Newest Freight torrid-billygoat (e522eaf) from wh is not available to downstream yet**
- – G3 Already current: not checked
- – G4 Auto-promotion: not checked
- – G5 Latest Promotion: not checked
- – G6 Verification: not checked

### Blocked at G2
- ❌ **Newest Freight from wh is waiting on upstream Stage leaky** · [KD-023](https://github.com/shanurwan/kargo-doctor#kd-023)
  - Evidence: Availability OneOf: leaky: not verified
  - Next: Check the upstream Stage first: kargo-doctor why kd-ghost/leaky. Or approve it for downstream: kargo approve --project=kd-ghost --freight=e522eafc49e264d5f8d9dd17e6022c6e80b37d98 --stage=downstream

## Summary
- Blocked at G2. 1 critical, 0 warning finding(s).

Exit code: 1

</details>
## 6. Same Stage as 1, read through the Kargo API (`--api`)

The kargo CLI is logged in to the lab's Kargo API. Argo CD apps are not read in this mode unless ARGOCD_SERVER and ARGOCD_AUTH_TOKEN are set, so the fix is given as an annotation to add.

$ ./kargo-doctor --api --kargo-namespace kargo why kd-broken/unauthorized-app

<details open><summary>output (exit code below)</summary>

# kargo-doctor report: why `kd-broken/unauthorized-app`

Kargo API: `https://localhost:18443` · agent context: `laboratory` · generated 2026-12-09T17:39Z

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Why is `kd-broken/unauthorized-app` not getting new Freight?
- ✓ G0 Stage exists and is reconciled (shard default; Ready=False LastPromotionErrored)
- ✓ G1 Freight sources: Warehouse wh-ok (Ready, 1 Freight; direct)
- ✓ G2 Newest Freight is available: bold-owl (84f4d0c) from wh-ok (direct from the Warehouse)
- ✓ G3 Not current yet: Stage has nothing from wh-ok, newest is bold-owl (84f4d0c)
- ✓ G4 A Promotion exists for 84f4d0c (ProjectConfig policy stage: unauthorized-app, autoPromotionEnabled: true)
- ✗ **G5 Latest Promotion unauthorized-app.01m967scyn579b0pmwc6brvkg4.84f4d0c Errored: Argo CD app kd-unauthorized is not authorized**
- – G6 Verification: not checked

### Blocked at G5
- ❌ **Argo CD app argocd/kd-unauthorized is not authorized for Stage unauthorized-app** · [KD-018](https://github.com/shanurwan/kargo-doctor#kd-018)
  - Evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized (annotation kargo.akuity.io/authorized-stage="<missing>", app not readable from here)
  - Next: Add the annotation kargo.akuity.io/authorized-stage: "kd-broken:unauthorized-app" to the Application in Git or in its Akuity manifest (akuity argocd apply); then: kargo promote --project=kd-broken --freight=84f4d0cae824d4b793e4845ba2230cc791deff64 --stage=unauthorized-app

## Summary
- Blocked at G5. 1 critical, 0 warning finding(s).

Exit code: 1

</details>
