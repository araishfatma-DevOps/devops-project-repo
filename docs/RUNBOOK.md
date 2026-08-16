# Operations runbook

## First checks

```bash
kubectl -n sentinel get deploy,pods,hpa,pdb
kubectl -n sentinel describe pod <pod-name>
kubectl -n sentinel logs deploy/sentinel-sentinel-api --tail=100
```

## High error rate

1. Confirm the alert against the Grafana error-rate panel and correlate application logs by timestamp.
2. Check the latest rollout: `kubectl -n sentinel rollout history deploy/sentinel-sentinel-api`.
3. If the error coincides with a release, roll back: `bash scripts/rollback.sh sentinel sentinel`.
4. Preserve evidence: deployment revision, image digest, affected routes and log samples. Open an incident ticket before retrying the release.

## High latency

1. Check CPU throttling, memory pressure and HPA replica count.
2. Check downstream dependency latency in application logs/traces.
3. Temporarily scale only if capacity is the cause: `kubectl -n sentinel scale deploy/sentinel-sentinel-api --replicas=4`.
4. Record the decision and restore normal autoscaling after mitigation.

## Rollback safety

The Helm deployment uses `--atomic`, so an unsuccessful upgrade automatically restores the previous release. For an already-completed bad release, use the rollback script. Verify `/readyz` after rollback and close the alert only after its evaluation window has passed.
