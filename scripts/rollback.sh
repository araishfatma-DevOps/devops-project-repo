#!/usr/bin/env bash
set -euo pipefail
namespace="${1:-sentinel}"
release="${2:-sentinel}"
helm rollback "$release" 0 --namespace "$namespace" --wait --timeout 5m
kubectl rollout status "deployment/${release}-sentinel-api" --namespace "$namespace" --timeout=5m
