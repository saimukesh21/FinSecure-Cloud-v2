# Day 10 — Argo CD GitOps and production promotion

## Design

- Argo CD Core runs headless in the existing EKS cluster; no Argo CD LoadBalancer or extra EC2 node is provisioned.
- The `finsecure` AppProject restricts source repository, destination namespace, and namespaced resource kinds.
- The `finsecure-api` Application uses the existing Helm chart and the same Helm release name. Its image tag is stored in Git.
- Automated sync is enabled, but pruning and self-healing are disabled to avoid deleting resources or overwriting manual drift.
- The GitHub Actions `deploy-gitops` job uses the protected `production` environment. After approval, it commits the already-built image SHA into `values.yaml`; the GitOps-only commit is excluded from another CI build.
- No GitHub Actions job receives EKS credentials. Argo CD pulls the desired state from Git and applies it inside the cluster.

## One-time GitHub environment protection

In repository **Settings → Environments**, create an environment named `production`. Add at least one required reviewer and save. Do this before merging the workflow change. The `environment: production` declaration by itself does not enforce approval unless required reviewers are configured.

If the account initiating the deployment is also the only reviewer, do not enable a setting that prevents self-review unless another reviewer is available.

## Install Argo CD Core

Pinned release: `v3.6.6`.

```powershell
kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.6/manifests/core-install.yaml
# This project uses one Application, not ApplicationSets; keep the optional controller off on the 11-pod lab node.
kubectl scale deployment argocd-applicationset-controller --replicas=0 -n argocd
kubectl get pods -n argocd -w
```

Core mode has no persistent Argo CD API server, UI, Dex, or notification controller. The pinned core manifest also includes the optional ApplicationSet controller; this single-Application lab scales that controller to zero to conserve one pod slot. The application controller, repo server, and Redis remain enabled. Use Kubernetes RBAC and the Argo CD Core CLI mode if CLI interaction is needed.

## Apply the GitOps application

```powershell
kubectl apply -f .\platform\argocd\finsecure-project.yaml
kubectl apply -f .\platform\argocd\finsecure-api.yaml
kubectl get applications.argoproj.io -n argocd
kubectl describe application finsecure-api -n argocd
```

The Application uses the existing `finsecure-dev` namespace and existing `finsecure-api` Helm release. It does not manage the Day 9 ingress, ALB, DNS, Cognito, WAF, or network policies.

## Rollback demonstration

Record the previous known-good image tag before a later promotion. To roll back, revert the Git commit that changed `platform/helm/finsecure-api/values.yaml` to the previous known-good tag and push that GitOps-only change. Argo CD observes the reverted desired state and syncs the previous image. Do not delete the Application or Helm release.

## Cost and capacity guardrails

Argo CD Core is scheduled on the existing worker node. No new EC2 instance, LoadBalancer, EBS volume, or NAT resource is requested by this configuration. The existing EKS control-plane and worker charges continue. Monitor pod scheduling and node memory after installation.
