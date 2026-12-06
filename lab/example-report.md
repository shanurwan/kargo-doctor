# kargo-doctor report

Context: `laboratory` · generated 2026-12-06T17:56Z · log window 5m

## Versions
- Kargo server: `v1.12.8` · local kargo CLI: `v1.12.8` · Argo CD: `v3.6.4`

## Control plane (kargo)
- 5 Deployment(s) fully ready.

## Controller errors in the last 5m
- ℹ️ **16× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable images "…": error listing tags:…**
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable images "…": error listing tags: error listing tags for repo URL ghcr.io/akuity/does-not-exist-kd: GET https://ghcr.io/token?scope=repository%3Aakuity%2Fdoes-not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
  - Next: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- ℹ️ **10× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo…**
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo "…": error cloning repo "…" into "…": error executing cmd [/usr/bin/g … ://github.com/shanurwan/no-such-repo-kd.git /tmp/repo-N/repo]: Cloning into '/tmp/repo-N/repo'... fatal: could not read Username for 'https://github.com': No such device or address
  - Next: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).
- ℹ️ **6× error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo…**
  - Evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git repo "…": error cloning git repo "…": error cloning repo "…" into "/tmp/repo-N/repo": error executing  … ://github.com/shanurwan/no-such-repo-kd.git /tmp/repo-N/repo]: Cloning into '/tmp/repo-N/repo'... fatal: could not read Username for 'https://github.com': No such device or address
  - Next: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).

## Project `k6765`
- 1 Warehouse(s), 3 Stage(s), 1 Freight, auto-promotion on: update-only http-prune update-then-prune
- ⚠️ **Argo CD app c6765-a has resources waiting to be pruned: ServiceAccount/extra-sa**
  - Evidence: Auto-sync is off and argocd-update never sets the sync operation's prune flag, so Kargo promotions leave these behind while the Stage stays Healthy.
  - Next: Prune once with: argocd app sync c6765-a --prune. To prune on every promotion, see https://github.com/shanurwan/argo-support-casebook/tree/main/cases/kargo-6765-prune-without-autosync

## Project `kd-broken`
- 3 Warehouse(s), 1 Stage(s), 1 Freight, auto-promotion on: unauthorized-app
- ❌ **Warehouse wh-bad-git is not Ready (DiscoveryFailure)**
  - Evidence: Artifact discovery failed: error discovering artifacts: error discovering commits from git repo "https://github.com/shanurwan/no-such-repo-kd.git": error cloning git repo "https://github.com/shanurwan/no-such-repo-kd.git … rwan/no-such-repo-kd.git /tmp/repo-3993274287/repo]: Cloning into '/tmp/repo-3993274287/repo'... fatal: could not read Username for 'https://github.com': No such device or address 
  - Next: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).
- ❌ **Warehouse wh-bad-image is not Ready (DiscoveryFailure)**
  - Evidence: Artifact discovery failed: error discovering artifacts: error discovering newest applicable images "ghcr.io/akuity/does-not-exist-kd": error listing tags: error listing tags for repo URL ghcr.io/akuity/does-not-exist-kd: GET https://ghcr.io/token?scope=repository%3Aakuity%2Fdoes-not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
  - Next: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- ❌ **Stage unauthorized-app: last Promotion Errored**
  - Evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized
  - Next: The Argo CD Application needs the annotation kargo.akuity.io/authorized-stage: "<project>:<stage>" (Kargo refuses to touch apps that do not opt in).
- ❌ **Argo CD app kd-unauthorized is not authorized for Stage unauthorized-app**
  - Evidence: annotation kargo.akuity.io/authorized-stage="<missing>"
  - Next: kubectl -n argocd annotate application kd-unauthorized kargo.akuity.io/authorized-stage=kd-broken:unauthorized-app --overwrite

## Project `kd-pending`
- 1 Warehouse(s), 1 Stage(s), 1 Freight, auto-promotion on: dev
- ⚠️ **Stage dev has auto-promotion on and Freight from wh, but no Promotion yet**
  - Evidence: Kargo applies a ProjectConfig change on the Stage's next reconcile (every 5 minutes) or when new Freight arrives.
  - Next: kargo refresh stage --project=kd-pending dev

## Summary
- 4 critical, 2 warning finding(s).
