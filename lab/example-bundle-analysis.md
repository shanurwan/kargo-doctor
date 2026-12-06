Kargo v1.12.8 lab with lab/broken.yaml and lab/pending-auto-promotion.sh applied; collected namespaces: kargo, kd-broken, kd-pending. File-based checks report once per collected file.

| Result | Check | Message |
|---|---|---|
| fail | Argo CD Applications not authorized for a Stage | A promotion tried to update an Argo CD Application that does not carry the annotation kargo.akuity.io/authorized-stage "<project>:<stage>". |
| fail | Warehouses failing discovery | At least one Warehouse is failing artifact discovery; its Ready condition holds the error. |
| warn | Git credentials or repo URL | Git asked for credentials. Either the repo URL is wrong (GitHub answers 401 for repos that do not exist), or it is private and the Project has no git credential Secret. |
| warn | Image registry access | A Warehouse cannot list image tags. Check the repoURL, or add an image credential Secret for private registries. |
| warn | Promotions errored | At least one Promotion errored; see its status.message. |
| pass | Kargo CRDs installed | Kargo CRDs are present. |
| pass | Required Kubernetes Version | Kubernetes version is in range. |
| pass | TLS trust | No TLS trust errors. (x6) |
| pass | Warehouses failing discovery | No Warehouse is failing discovery (in the collected namespaces). |
| pass | kargo-api Status | kargo-api is ready. |
| pass | kargo-controller Status | kargo-controller is ready. |
| pass | kargo-management-controller Status | kargo-management-controller is ready. |
| pass | kargo-webhooks-server Status | kargo-webhooks-server is ready. |
