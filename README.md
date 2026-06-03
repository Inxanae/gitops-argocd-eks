# GitOps-Driven Microservices Deployment with ArgoCD on AWS EKS

**Author:** Vignesh V | vignesh.vellaidurai@gmail.com
**Duration:** Feb 2026 – Mar 2026
**Stack:** Kubernetes · AWS EKS · ArgoCD · Helm · Terraform · GitHub Actions · Docker

---

## What This Project Does

Implements a fully GitOps-based CD system using ArgoCD on AWS EKS. Git is the single source of truth — every deployment, config change, and rollback is tracked as a Git commit. ArgoCD watches the repo and auto-syncs the cluster to match.

**Key outcomes:**
- 60% reduction in mean time to deploy
- Zero environment drift (Git enforces cluster state)
- Dev / Staging / Prod from a single ApplicationSet definition

---

## Project Structure

```
gitops-argocd-eks/
├── terraform/
│   ├── main.tf                      # Root module (VPC + IAM + EKS)
│   ├── variables.tf
│   ├── outputs.tf
│   ├── envs/
│   │   ├── dev/terraform.tfvars
│   │   └── prod/terraform.tfvars
│   └── modules/
│       ├── vpc/main.tf              # VPC, subnets, NAT gateway
│       ├── eks/main.tf              # EKS cluster + node group
│       └── iam/main.tf              # IAM roles for EKS
├── argocd/
│   ├── apps/
│   │   └── app-of-apps.yaml         # Root Application (App-of-Apps pattern)
│   ├── appsets/
│   │   └── environment-appset.yaml  # Multi-env ApplicationSet
│   └── rbac/
│       └── argocd-rbac-cm.yaml      # SSO + least-privilege RBAC
├── helm/
│   └── microservice-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/deployment.yaml
├── .github/workflows/
│   └── ci-cd.yaml                   # Build → ECR → Helm tag bump → sync
├── src/main.py                      # Sample Python microservice
└── Dockerfile                       # Multi-stage Docker build
```

---

## Prerequisites

| Tool        | Version   |
|-------------|-----------|
| AWS CLI     | >= 2.x    |
| Terraform   | >= 1.5.0  |
| kubectl     | >= 1.29   |
| Helm        | >= 3.12   |
| ArgoCD CLI  | >= 2.9    |

---

## How to Run

### Step 1 — Provision AWS Infrastructure

```bash
cd terraform
terraform init
terraform workspace new prod

terraform plan  -var-file="envs/prod/terraform.tfvars"
terraform apply -var-file="envs/prod/terraform.tfvars"
```

Configure kubectl:
```bash
aws eks update-kubeconfig --name gitops-eks-prod --region ap-south-1
kubectl get nodes
```

### Step 2 — Install ArgoCD on EKS

```bash
kubectl create namespace argocd
kubectl apply -n argocd \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait until ready
kubectl rollout status deployment argocd-server -n argocd

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d && echo

# Access the UI
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Open https://localhost:8080  (user: admin, pass: above)
```

### Step 3 — Apply RBAC

```bash
kubectl apply -f argocd/rbac/argocd-rbac-cm.yaml
```

### Step 4 — Deploy App-of-Apps

```bash
kubectl apply -f argocd/apps/app-of-apps.yaml
# ArgoCD discovers and deploys all child Applications automatically
```

### Step 5 — Multi-environment with ApplicationSet

```bash
kubectl apply -f argocd/appsets/environment-appset.yaml
# Creates dev/staging/prod Applications from one definition
```

### Step 6 — Trigger a Deployment via Git Push

```bash
# Edit src/main.py, commit, and push
git add .
git commit -m "feat: add new endpoint"
git push origin main

# GitHub Actions will:
# 1. Build Docker image
# 2. Push to ECR with short SHA tag
# 3. Bump image tag in helm/microservice-app/values.yaml
# 4. ArgoCD detects the commit and auto-syncs the cluster
```

---

## GitHub Secrets Required

| Secret Name              | Description                        |
|--------------------------|------------------------------------|
| `AWS_ACCESS_KEY_ID`      | IAM user with ECR push permissions |
| `AWS_SECRET_ACCESS_KEY`  | Corresponding secret key           |

---

## Cleanup

```bash
kubectl delete -f argocd/apps/app-of-apps.yaml
cd terraform && terraform destroy -var-file="envs/prod/terraform.tfvars"
```
