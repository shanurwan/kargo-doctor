# Example: Kargo on the Akuity Platform

`kargo-doctor --api` against a trial Kargo instance (v1.12.8-ak.0), with its agent in a test cluster and the same faults as [`broken.yaml`](broken.yaml) and [`pending-auto-promotion.sh`](pending-auto-promotion.sh).

## 1. Agent created without --default-shard

Nothing had reconciled the Warehouses and Stages; both Projects reported Ready.

```markdown
# kargo-doctor report

Kargo API: `https://<instance>.kargo.akuity.cloud` · agent context: `lab-cluster` · generated 2026-12-06T23:33Z · log window 30m

## Versions
- Kargo server: `v1.12.8-ak.0` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4-ak.113`

## Control plane (akuity)
- 11 Deployment(s) fully ready.

## Controller errors in the last 30m
- No ERROR lines.

## Project `kd-broken`
- 3 Warehouse(s), 1 Stage(s), 0 Freight, auto-promotion on: unauthorized-app
- ❌ **4 object(s) never reconciled by any Kargo controller (shard: <none>)**
  - Evidence: Warehouse wh-bad-git (10 min old), Warehouse wh-bad-image (10 min old), Warehouse wh-ok (10 min old), Stage unauthorized-app (10 min old): empty status; the Project still reports Ready.
  - Next: Objects without a shard are handled only by the default controller. On the Akuity Platform make one agent the default shard (akuity kargo agent update --default-shard), or set spec.shard to an agent's name.

## Project `kd-pending`
- 1 Warehouse(s), 1 Stage(s), 0 Freight, auto-promotion on: none
- ❌ **2 object(s) never reconciled by any Kargo controller (shard: <none>)**
  - Evidence: Warehouse wh (9 min old), Stage dev (9 min old): empty status; the Project still reports Ready.
  - Next: Objects without a shard are handled only by the default controller. On the Akuity Platform make one agent the default shard (akuity kargo agent update --default-shard), or set spec.shard to an agent's name.

## Summary
- 2 critical, 0 warning finding(s).
```

## 2. After akuity kargo agent update --default-shard

```markdown
# kargo-doctor report

Kargo API: `https://<instance>.kargo.akuity.cloud` · agent context: `lab-cluster` · generated 2026-12-06T23:37Z · log window 30m

## Versions
- Kargo server: `v1.12.8-ak.0` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4-ak.113`

## Control plane (akuity)
- 11 Deployment(s) fully ready.

## Controller errors in the last 30m
- ℹ️ **16× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable images "…": error listing tags:…**
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable images "…": error listing tags: error listing tags for repo URL ghcr.io/akuity/does-not-exist-kd: GET https://ghcr.io/token?scope=repository%3Aakuity%2Fdoes-not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
  - Next: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- ℹ️ **16× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo…**
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo "…": error cloning repo "…" into "/tmp/repo-N/repo": error executing cmd [/usr/bin/git clone --no-tags --branch main --single-branch https://github.com/shanurwan/no-such-repo-kd.git /tmp/repo-N/repo]: Cloning into '/tmp/repo-N/repo'...

## Project `kd-broken`
- 3 Warehouse(s), 1 Stage(s), 1 Freight, auto-promotion on: unauthorized-app
- ❌ **Warehouse wh-bad-git is not Ready (DiscoveryFailure)**
  - Evidence: Artifact discovery failed: error discovering artifacts: error discovering commits from git repo "https://github.com/shanurwan/no-such-repo-kd.git": error cloning git repo "https://github.com/shanurwan/no-such-repo-kd.git … rwan/no-such-repo-kd.git /tmp/repo-1311090625/repo]: Cloning into '/tmp/repo-1311090625/repo'... fatal: could not read Username for 'https://github.com': No such device or address 
  - Next: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).
- ❌ **Warehouse wh-bad-image is not Ready (DiscoveryFailure)**
  - Evidence: Artifact discovery failed: error discovering artifacts: error discovering newest applicable images "ghcr.io/akuity/does-not-exist-kd": error listing tags: error listing tags for repo URL ghcr.io/akuity/does-not-exist-kd: GET https://ghcr.io/token?scope=repository%3Aakuity%2Fdoes-not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
  - Next: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- ❌ **Stage unauthorized-app: last Promotion Errored**
  - Evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized
  - Next: The Argo CD Application needs the annotation kargo.akuity.io/authorized-stage: "<project>:<stage>" (Kargo refuses to touch apps that do not opt in).
- ℹ️ **Argo CD app kd-unauthorized not checked**
  - Next: Set ARGOCD_SERVER and ARGOCD_AUTH_TOKEN (a read-only account token) to include Argo CD apps.

## Project `kd-pending`
- 1 Warehouse(s), 1 Stage(s), 1 Freight, auto-promotion on: dev
- ⚠️ **Stage dev has auto-promotion on and Freight from wh, but no Promotion yet**
  - Evidence: Kargo applies a ProjectConfig change on the Stage's next reconcile (every 5 minutes) or when new Freight arrives.
  - Next: kargo refresh stage --project=kd-pending dev

## Summary
- 3 critical, 1 warning finding(s).
```
