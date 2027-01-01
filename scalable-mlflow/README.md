<table>
  <tr>
    <td width="70" align="center" valign="middle">
      <img src="https://cdn.simpleicons.org/mlflow/0194E2" width="55" height="55" alt="MLflow Logo" />
    </td>
    <td valign="middle">
      <h1 style="border-bottom: none; margin: 0; padding: 0; line-height: 1.2;">Scalable MLflow on AWS</h1>
      <span style="font-size: 15px; color: #57606a;">An autoscaling MLflow Tracking Server on Amazon EKS Fargate, provisioned with Terraform and deployed with Helm</span>
    </td>
  </tr>
</table>

---

## Project Structure

```
scalable-mlflow/
├── deploy-mlflow.sh                    # Deploys MLflow onto the cluster Terraform created
├── test.py                             # Smoke test: logs a run, a metric and an artifact
│
├── manifests/                          # Kubernetes resources and Helm values
│   ├── db-secret.yaml                  # Template for the database connection Secret
│   ├── helm-mlflow-values.yaml         # MLflow chart values (autoscaling, resources, S3, IAM role)
│   └── helm-mlflow-ingress-rule.yaml   # Ingress rule routing the load balancer to MLflow
│
└── terraform/                          # AWS infrastructure
    ├── main.tf                         # Modules, MLflow IAM role, Load Balancer Controller
    ├── variables.tf                    # Input variables
    ├── outputs.tf                      # Values read by the deploy script
    ├── envs/                           # One variable file per environment
    │   ├── dev.tfvars
    │   ├── preprod.tfvars
    │   └── prod.tfvars
    └── modules/
        ├── vpc/                        # VPC, public and private subnets, NAT gateway
        ├── eks/                        # EKS cluster, Fargate profiles, add-ons
        ├── rds/                        # PostgreSQL backend store
        └── s3/                         # Artifact store
```

---

## Prerequisites

### AWS

- An AWS account, with permission to create VPC, EKS, RDS, S3, IAM, load balancer and Secrets Manager resources
- AWS credentials configured on your machine (`aws configure`)

> **Cost:** this project creates billable resources, including an EKS cluster, Fargate pods, a NAT gateway, a load balancer and an RDS instance. Destroy them when you finish.

### Tools

You need a Linux shell (WSL works on Windows) with:

| Tool | Used for |
|---|---|
| [Terraform](https://developer.hashicorp.com/terraform/install) 1.11 or newer | Creating the AWS infrastructure |
| [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) | Authenticating, connecting to the cluster, reading the database password |
| [kubectl](https://kubernetes.io/docs/tasks/tools/) | Managing Kubernetes resources |
| [Helm](https://helm.sh/docs/intro/install/) 3.8 or newer | Installing the NGINX Ingress Controller and MLflow from OCI registries |
| `jq` | Reading the database credentials |
| `envsubst` (from `gettext`) | Filling in the manifest templates |
| `curl` | Finding your public IP |
| Python 3.10+ with `mlflow` | Testing the deployment (optional) |

On Ubuntu, the three small utilities can be installed with:

```bash
sudo apt update && sudo apt install -y jq gettext-base curl
```

Check that everything is in place:

```bash
terraform version
aws --version
kubectl version --client
helm version
aws sts get-caller-identity   # confirms your credentials work
```