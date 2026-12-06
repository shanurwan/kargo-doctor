#!/bin/bash
# Auto-promotion enabled AFTER Freight exists: Kargo waits for the Stage's next reconcile (up to 5 minutes).
# kargo-doctor reports it as "auto-promotion on ... but no Promotion yet". Remove with: kubectl delete project kd-pending
set -euo pipefail
kubectl apply -f - >/dev/null <<EOF
apiVersion: kargo.akuity.io/v1alpha1
kind: Project
metadata: {name: kd-pending}
---
apiVersion: kargo.akuity.io/v1alpha1
kind: Warehouse
metadata: {name: wh, namespace: kd-pending}
spec:
  subscriptions:
  - image: {repoURL: ghcr.io/akuity/guestbook, constraint: ^0.0.1, discoveryLimit: 1}
---
apiVersion: kargo.akuity.io/v1alpha1
kind: Stage
metadata: {name: dev, namespace: kd-pending}
spec:
  requestedFreight:
  - origin: {kind: Warehouse, name: wh}
    sources: {direct: true}
  promotionTemplate:
    spec:
      steps:
      - uses: http
        config: {url: "https://kubernetes.default.svc", insecureSkipTLSVerify: true, successExpression: "response.status == 401 || response.status == 403"}
EOF
until kubectl -n kd-pending get freight -o name 2>/dev/null | grep -q .; do sleep 2; done
sleep 8
kubectl apply -f - >/dev/null <<EOF
apiVersion: kargo.akuity.io/v1alpha1
kind: ProjectConfig
metadata: {name: kd-pending, namespace: kd-pending}
spec:
  promotionPolicies:
  - {stage: dev, autoPromotionEnabled: true}
EOF
echo "Freight exists and auto-promotion is now on. Run kargo-doctor within 5 minutes to see the finding."
