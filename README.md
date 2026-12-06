# kargo-doctor

Two read-only ways to answer "what is wrong with my Kargo?" before anyone has to ask for logs.

- **`kargo-doctor`**: a script that checks a live installation and prints a Markdown report. Each finding has a level, the evidence Kargo itself recorded, and the next command to run.
- **`kargo-support-bundle.yaml`**: a [troubleshoot.sh](https://troubleshoot.sh) spec that collects the Kargo control plane, its logs and Kargo's resources into one archive, and analyzes them. It uses the same format as the support bundle Akuity documents for its Argo CD agent, which does not cover Kargo.

Both were built against failures reproduced on a lab cluster (k3s v1.35.8, Kargo v1.12.8, Argo CD v3.6.4). See [`lab/`](lab). `kargo-doctor --api` also checks Kargo on the Akuity Platform, where the control plane is hosted and only the agent runs in your cluster; it was tested against a trial instance (Kargo v1.12.8-ak.0).

## What it catches

| Finding | How it shows up for users | Check |
|---|---|---|
| Warehouse cannot reach a git repo | `fatal: could not read Username for 'https://github.com'`. This looks like an auth problem, but GitHub returns the same 401 when the URL is wrong | Warehouse `Ready=False`, translated hint |
| Warehouse cannot list image tags | `error listing tags … DENIED` | Warehouse `Ready=False`, translated hint |
| Subscription matches nothing | `No references discovered for image repository …`: the registry is reachable, but the constraint or tag prefix excludes every tag | Warehouse `Ready=False`, translated hint |
| Argo CD app not opted in to the Stage | Promotion `Errored`: `Application "…" is not authorized` | Compares the app's `kargo.akuity.io/authorized-stage` annotation with the Stage, and prints the exact `kubectl annotate` fix |
| Auto-promotion "not working" | Policy enabled, Freight present, no Promotion. Kargo applies a ProjectConfig change only on the Stage's next reconcile, up to 5 minutes later ([#5590](https://github.com/akuity/kargo/discussions/5590)) | Prints `kargo refresh stage` |
| Removed resources never pruned | Promotion Succeeded and Stage Healthy, but the Argo CD app stays OutOfSync because `argocd-update` never prunes ([#6765](https://github.com/akuity/kargo/discussions/6765)) | Argo CD resources with `requiresPruning` on apps without auto-sync |
| CLI and server versions differ | The CLI cannot connect, or promotions fail, after an upgrade ([#5645](https://github.com/akuity/kargo/issues/5645), [#5697](https://github.com/akuity/kargo/issues/5697), [#6134](https://github.com/akuity/kargo/issues/6134)) | Client vs server minor version |
| Objects nobody reconciles | Warehouses and Stages sit with no status and no error, while the Project says Ready. With sharded controllers (each Akuity Platform agent is a shard) nothing handles unsharded objects until one agent is the default shard | Empty status after 2 minutes, grouped by shard, with the fix |
| Control plane not healthy | Anything | Deployment readiness, restarts and OOMKills, cert-manager Certificates for the webhooks |
| Repeating controller errors | Logs are long and repetitive | Groups the last N minutes of `ERROR` lines by cause, with a hint per group |

Example outputs from the lab: [`lab/example-report.md`](lab/example-report.md), [`lab/example-bundle-analysis.md`](lab/example-bundle-analysis.md), and on the Akuity Platform [`lab/example-report-akuity.md`](lab/example-report-akuity.md).

## Use

```bash
# live check (needs kubectl and jq; read-only)
./kargo-doctor                     # all Projects
./kargo-doctor --project my-project --since 2h

# Kargo on the Akuity Platform: log in to the instance with the kargo CLI, point kubectl at the
# cluster running the agent; Argo CD apps are checked if ARGOCD_SERVER and ARGOCD_AUTH_TOKEN are set
kargo login https://<instance>.kargo.akuity.cloud --admin   # or --sso
./kargo-doctor --api                # agent namespace defaults to akuity

# support bundle (add your Project namespaces in the spec first)
kubectl krew install support-bundle
kubectl support-bundle ./kargo-support-bundle.yaml
```

`kargo-doctor` exits 1 if it found a critical problem, so it can gate a CI job or an upgrade.

## Limits

- Promotion steps are read from each Stage's inline `promotionTemplate`. Steps inside `PromotionTask`s are not expanded yet.
- The hints are heuristics drawn from real failures; the evidence line always shows Kargo's own message, so you can judge.
- The support bundle collects only the namespaces you list. Secrets are not collected. It is for self-hosted Kargo; on the Akuity Platform the Kargo resources are not in your cluster.
- With `--api`, the kargo CLI must be logged in to the same instance you want checked.

## Reproduce the lab

```bash
kubectl apply -f lab/broken.yaml          # bad image, bad git repo, Argo CD app without authorization
./lab/pending-auto-promotion.sh           # auto-promotion enabled after Freight exists
./kargo-doctor
```

The pruning finding comes from [argo-support-casebook](https://github.com/shanurwan/argo-support-casebook/tree/main/cases/kargo-6765-prune-without-autosync).
