# Architecture decisions

## Why Helm instead of plain manifests?

Helm keeps environment-specific image references and sizing values separate from resource templates. The chart stays intentionally small so reviewers can audit it; a larger estate could layer Kustomize or GitOps (Argo CD/Flux) on top.

## Why GitHub OIDC?

OIDC avoids long-lived cloud keys in GitHub. The workflow exchanges a signed job identity for a short-lived IAM session whose role can be scoped to ECR/EKS deployment actions.

## Why immutable tags?

An immutable SHA tag makes an incident reproducible: the running workload, deployment record and source revision can all be correlated. Human-friendly release tags can be added, but should not be the deployment source of truth.
