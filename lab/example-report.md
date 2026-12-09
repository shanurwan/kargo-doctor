# kargo-doctor report

Context: `laboratory` · generated 2026-12-09T17:40Z · log window 30m

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4` · Kubernetes: `v1.35.8+k3s1`
- Controllers: kargo-controller (shard none, default)

## Control plane (kargo)
- 5 Deployment(s) fully ready.

## Controller errors in the last 30m
- ℹ️ **18× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo…** · [KD-008](https://github.com/shanurwan/kargo-doctor#kd-008)
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo "…": error cloning repo "…" into "/tmp/repo-N/repo": error executing  … d-org/kd-repo.git /tmp/repo-N/repo]: Cloning into '/tmp/repo-N/repo'... fatal: unable to access 'https://github.invalid/kd-org/kd-repo.git/': Could not resolve host: github.invalid
- ℹ️ **12× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error obtaining credentials for image repo "ghcr.io/akuity/guestboo…** · [KD-008](https://github.com/shanurwan/kargo-doctor#kd-008)
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error obtaining credentials for image repo "ghcr.io/akuity/guestbook"…"kd-ghost"…"system:serviceaccount:kargo:kargo-controller" cannot list resource "secrets" in API group "" in the namespace "…"
  - Next: RBAC: the Kargo controller cannot read in this namespace. Usually transient right after a Project is created; if it persists, check the Project is Ready and the controller's RoleBindings exist.
- ℹ️ **1× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable images "…": error listing tags:…** · [KD-008](https://github.com/shanurwan/kargo-doctor#kd-008)
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable images "…": error listing tags: error listing tags for repo URL ghcr.io/akuity/does-not-exist-kd: GET https://ghcr.io/token?scope=repository%3Aakuity%2Fdoes-not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
  - Next: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- ℹ️ **1× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo…** · [KD-008](https://github.com/shanurwan/kargo-doctor#kd-008)
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo "…": error cloning repo "…" into "/tmp/repo-N/repo": error executing  … ://github.com/shanurwan/no-such-repo-kd.git /tmp/repo-N/repo]: Cloning into '/tmp/repo-N/repo'... fatal: could not read Username for 'https://github.com': No such device or address
  - Next: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).

## Project `k6765`
- 1 Warehouse(s), 3 Stage(s), 1 Freight, auto-promotion on: update-only http-prune update-then-prune
- ⚠️ **Argo CD app c6765-a has resources waiting to be pruned: ServiceAccount/extra-sa** · [KD-019](https://github.com/shanurwan/kargo-doctor#kd-019)
  - Evidence: Auto-sync is off and argocd-update never sets the sync operation's prune flag, so Kargo promotions leave these behind while the Stage stays Healthy.
  - Next: Prune once with: argocd app sync c6765-a --prune. To prune on every promotion, see https://github.com/shanurwan/argo-support-casebook/tree/main/cases/kargo-6765-prune-without-autosync

## Project `kd-broken`
- 3 Warehouse(s), 1 Stage(s), 1 Freight, auto-promotion on: unauthorized-app
- ❌ **Warehouse wh-bad-git is not Ready (DiscoveryFailure)** · [KD-009](https://github.com/shanurwan/kargo-doctor#kd-009)
  - Evidence: Artifact discovery failed: error discovering artifacts: error discovering commits from git repo "https://github.com/shanurwan/no-such-repo-kd.git": error cloning git repo "https://github.com/shanurwan/no-such-repo-kd.git … rwan/no-such-repo-kd.git /tmp/repo-1051083331/repo]: Cloning into '/tmp/repo-1051083331/repo'... fatal: could not read Username for 'https://github.com': No such device or address 
  - Next: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).
- ❌ **Warehouse wh-bad-image is not Ready (DiscoveryFailure)** · [KD-009](https://github.com/shanurwan/kargo-doctor#kd-009)
  - Evidence: Artifact discovery failed: error discovering artifacts: error discovering newest applicable images "ghcr.io/akuity/does-not-exist-kd": error listing tags: error listing tags for repo URL ghcr.io/akuity/does-not-exist-kd: GET https://ghcr.io/token?scope=repository%3Aakuity%2Fdoes-not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
  - Next: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- ❌ **Stage unauthorized-app: last Promotion Errored** · [KD-011](https://github.com/shanurwan/kargo-doctor#kd-011)
  - Evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized
  - Next: The Argo CD Application needs the annotation kargo.akuity.io/authorized-stage: "<project>:<stage>" (Kargo refuses to touch apps that do not opt in).
- ❌ **Argo CD app kd-unauthorized is not authorized for Stage unauthorized-app** · [KD-018](https://github.com/shanurwan/kargo-doctor#kd-018)
  - Evidence: annotation kargo.akuity.io/authorized-stage="<missing>"
  - Next: kubectl -n argocd annotate application kd-unauthorized kargo.akuity.io/authorized-stage=kd-broken:unauthorized-app --overwrite

## Project `kd-pending`
- 1 Warehouse(s), 1 Stage(s), 1 Freight, auto-promotion on: dev

## Summary
- 4 critical, 1 warning finding(s).
