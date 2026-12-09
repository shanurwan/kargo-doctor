# --ticket: example output

Real runs against the lab. The temporary project `kd-ghost` held a Warehouse whose repoURL had a user and password in it, and a Stage whose http step called a URL with an access token and an email address. Kargo repeats both in its own error messages; the ticket redacts them.

## Whole installation

$ ./kargo-doctor --ticket

<details open><summary>output (exit code below)</summary>

```text
kargo-doctor ticket · 2026-12-09T17:39Z · all projects
Kargo server v1.12.8 · CLI v1.12.8 · Argo CD v3.6.4 · Kubernetes v1.35.8+k3s1
Mode: self-hosted (kubectl, Kargo namespace kargo)
Controller shards: kargo-controller (shard none, default)
Findings: 7 critical, 1 warning, 3 info
1. CRIT KD-009 kd-broken: Warehouse wh-bad-git is not Ready (DiscoveryFailure)
   evidence: Artifact discovery failed: error discovering artifacts: error discovering commits from git repo "https://github.com/shanu … '... fatal: could not read Username for 'https://github.com': No such device or address 
2. CRIT KD-009 kd-broken: Warehouse wh-bad-image is not Ready (DiscoveryFailure)
   evidence: Artifact discovery failed: error discovering artifacts: error discovering newest applicable images "ghcr.io/akuity/does-n … -not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
3. CRIT KD-011 kd-broken: Stage unauthorized-app: last Promotion Errored
   evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized
4. CRIT KD-018 kd-broken: Argo CD app kd-unauthorized is not authorized for Stage unauthorized-app
   evidence: annotation kargo.akuity.io/authorized-stage="<missing>"
5. CRIT KD-009 kd-ghost: Warehouse wh-creds is not Ready (DiscoveryFailure)
   evidence: Artifact discovery failed: error discovering artifacts: error discovering commits from git repo "https://<redacted>@githu … ss 'https://github.invalid/kd-org/kd-repo.git/': Could not resolve host: github.invalid 
6. CRIT KD-011 kd-ghost: Stage leaky: last Promotion Errored
   evidence: step "step-1" met error threshold of 1: error running step "step-1": error sending HTTP request: Get "https://127.0.0.1:1/hook?access_token=<redacted>&notify=<email>": dial tcp 127.0.0.1:1: connect: connection refused
7. CRIT KD-020 kd-ghost: 1 object(s) never reconciled by any Kargo controller (shard: ghost)
   evidence: Stage orphan (14 min old): empty status; the Project still reports Ready.
8. WARN KD-019 k6765: Argo CD app c6765-a has resources waiting to be pruned: ServiceAccount/extra-sa
   evidence: Auto-sync is off and argocd-update never sets the sync operation's prune flag, so Kargo promotions leave these behind while the Stage stays Healthy.
9. INFO KD-008 18× error syncing Warehouse: error discovering artifacts: error discove … g commits from git repo "…": error cloning git repo…
   evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git rep … ess 'https://github.invalid/kd-org/kd-repo.git/': Could not resolve host: github.invalid
10. INFO KD-008 2× error syncing Warehouse: error discovering artifacts: error discover … g commits from git repo "…": error cloning git repo…
   evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git rep … o'... fatal: could not read Username for 'https://github.com': No such device or address
11. INFO KD-008 1× error syncing Warehouse: error discovering artifacts: error discover … g newest applicable images "…": error listing tags:…
   evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable im … -not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
Next:
- KD-009: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).
- KD-009: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- KD-011: The Argo CD Application needs the annotation kargo.akuity.io/authorized-stage: "<project>:<stage>" (Kargo refuses to touch apps that do not opt in).
- KD-018: kubectl -n argocd annotate application kd-unauthorized kargo.akuity.io/authorized-stage=kd-broken:unauthorized-app --overwrite
- KD-020: No controller in kargo serves shard ghost. Set spec.shard to a shard that exists (or remove it to use the default controller), or deploy a controller with SHARD_NAME=ghost.
- KD-019: Prune once with: argocd app sync c6765-a --prune. To prune on every promotion, see https://github.com/shanurwan/argo-support-casebook/tree/main/cases/kargo-6765-prune-without-autosync
Finding reference: https://github.com/shanurwan/kargo-doctor#finding-reference
```

Exit code: 1

</details>
## One Stage

$ ./kargo-doctor why kd-broken/unauthorized-app --ticket

<details open><summary>output (exit code below)</summary>

```text
kargo-doctor ticket · 2026-12-09T17:39Z · why kd-broken/unauthorized-app
Kargo server v1.12.8 · CLI v1.12.8 · Argo CD v3.6.4 · Kubernetes v1.35.8+k3s1
Mode: self-hosted (kubectl, Kargo namespace kargo)
Controller shards: kargo-controller (shard none, default)
Gates: G0✓ G1✓ G2✓ G3✓ G4✓ G5✗ G6–
Blocked at G5: Latest Promotion unauthorized-app.01m967scyn579b0pmwc6brvkg4.84f4d0c Errored: Argo CD app kd-unauthorized is not authorized
Findings: 1 critical, 0 warning, 0 info
1. CRIT KD-018 Argo CD app argocd/kd-unauthorized is not authorized for Stage unauthorized-app
   evidence: step "step-1" met error threshold of 1: error running step "step-1": Argo CD Application "kd-unauthorized" in namespace "argocd" is not authorized (annotation kargo.akuity.io/authorized-stage="<missing>")
Next:
- KD-018: kubectl -n argocd annotate application kd-unauthorized kargo.akuity.io/authorized-stage=kd-broken:unauthorized-app --overwrite
  then: kargo promote --project=kd-broken --freight=84f4d0cae824d4b793e4845ba2230cc791deff64 --stage=unauthorized-app
Finding reference: https://github.com/shanurwan/kargo-doctor#finding-reference
```

Exit code: 1

</details>
## With --redact-names

$ ./kargo-doctor --project kd-ghost --ticket --redact-names

<details open><summary>output (exit code below)</summary>

```text
kargo-doctor ticket · 2026-12-09T17:39Z · project proj-6d0f4e
Kargo server v1.12.8 · CLI v1.12.8 · Argo CD v3.6.4 · Kubernetes v1.35.8+k3s1
Mode: self-hosted (kubectl, Kargo namespace kargo)
Controller shards: kargo-controller (shard none, default)
Findings: 3 critical, 0 warning, 3 info
1. CRIT KD-009 proj-6d0f4e: Warehouse wh-de99fa is not Ready (DiscoveryFailure)
   evidence: Artifact discovery failed: error discovering artifacts: error discovering commits from git repo "https://<redacted>@githu … ss 'https://github.invalid/kd-org/kd-repo.git/': Could not resolve host: github.invalid 
2. CRIT KD-011 proj-6d0f4e: Stage stage-ab9955: last Promotion Errored
   evidence: step "step-1" met error threshold of 1: error running step "step-1": error sending HTTP request: Get "https://127.0.0.1:1/hook?access_token=<redacted>&notify=<email>": dial tcp 127.0.0.1:1: connect: connection refused
3. CRIT KD-020 proj-6d0f4e: 1 object(s) never reconciled by any Kargo controller (shard: ghost)
   evidence: Stage stage-af746b (14 min old): empty status; the Project still reports Ready.
4. INFO KD-008 18× error syncing Warehouse: error discovering artifacts: error discove … g commits from git repo "…": error cloning git repo…
   evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git rep … ess 'https://github.invalid/kd-org/kd-repo.git/': Could not resolve host: github.invalid
5. INFO KD-008 1× error syncing Warehouse: error discovering artifacts: error discover … g newest applicable images "…": error listing tags:…
   evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering newest applicable im … -not-exist-kd%3Apull&service=ghcr.io: DENIED: requested access to the resource is denied
6. INFO KD-008 1× error syncing Warehouse: error discovering artifacts: error discover … g commits from git repo "…": error cloning git repo…
   evidence: error syncing Warehouse: error discovering artifacts: error discovering artifacts: error discovering commits from git rep … o'... fatal: could not read Username for 'https://github.com': No such device or address
Next:
- KD-020: No controller in kargo serves shard ghost. Set spec.shard to a shard that exists (or remove it to use the default controller), or deploy a controller with SHARD_NAME=ghost.
- KD-008: The registry did not return tags for this image. Check the repoURL spelling, and for private images add an image credential Secret (label kargo.akuity.io/cred-type: image) in the Project namespace.
- KD-008: Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist) or it is private and the Project has no matching git credential Secret (label kargo.akuity.io/cred-type: git).
Finding reference: https://github.com/shanurwan/kargo-doctor#finding-reference
```

Exit code: 1

</details>
