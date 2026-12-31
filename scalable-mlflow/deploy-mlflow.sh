#!/usr/bin/env bash
set -euo pipefail

REGION="eu-north-1"
DB_HOST="$(terraform output -raw db_host)"
SECRET_ARN="$(terraform output -raw db_secret_arn)"
CLUSTER="$(terraform output -raw cluster_name)"

aws eks update-kubeconfig --region "$REGION" --name "$CLUSTER"
kubectl create namespace mlflow --dry-run=client -o yaml | kubectl apply -f -

# 1. Database Secret
SECRET="$(aws secretsmanager get-secret-value --secret-id "$SECRET_ARN" \
  --region "$REGION" --query SecretString --output text)"
DB_URI_B64="$(printf '%s' "$SECRET" | jq -j --arg host "$DB_HOST" \
  '"postgresql://\(.username|@uri):\(.password|@uri)@\($host):5432/mlflow?sslmode=require"' \
  | base64 -w0)"
export DB_URI_B64
envsubst '${DB_URI_B64}' < ../manifests/db-secret.yaml | kubectl apply -f -
unset SECRET DB_URI_B64

# 2. NGINX ingress controller, open only to the listed IPs
MY_IP="$(curl -fsS https://checkip.amazonaws.com)"
ALLOWED="$MY_IP/32${SERVER_IP:+,$SERVER_IP/32}"

helm upgrade --install nginx-ingress oci://ghcr.io/nginx/charts/nginx-ingress \
  --namespace nginx-ingress --create-namespace \
  --set controller.service.type=LoadBalancer \
  --set controller.service.annotations."service\.beta\.kubernetes\.io/aws-load-balancer-type"="external" \
  --set controller.service.annotations."service\.beta\.kubernetes\.io/aws-load-balancer-nlb-target-type"="ip" \
  --set controller.service.annotations."service\.beta\.kubernetes\.io/aws-load-balancer-scheme"="internet-facing" \
  --set "controller.service.loadBalancerSourceRanges={$ALLOWED}"

# 3. Wait for the load balancer's DNS name
MLFLOW_HOST=""
for _ in {1..60}; do
  MLFLOW_HOST="$(kubectl get svc -n nginx-ingress \
    -o jsonpath='{.items[?(@.spec.type=="LoadBalancer")].status.loadBalancer.ingress[0].hostname}')"
  [[ -n "$MLFLOW_HOST" ]] && break
  sleep 10
done
[[ -n "$MLFLOW_HOST" ]] || { echo "No load balancer hostname yet" >&2; exit 1; }
export MLFLOW_HOST

# 4. MLflow, told to trust that hostname
helm upgrade --install mlflow oci://ghcr.io/mlflow/charts/mlflow \
  --version 3.19.0 -n mlflow \
  -f ../manifests/helm-mlflow-values.yaml \
  -f - <<EOF
server:
  value_options:
    allowed_hosts: "$MLFLOW_HOST,localhost:*,127.0.0.1:*,10.*"
    cors_allowed_origins: "http://$MLFLOW_HOST,http://localhost:5000"
EOF

kubectl rollout restart deployment/mlflow -n mlflow
kubectl rollout status deployment/mlflow -n mlflow --timeout=10m

# 5. Ingress rule
envsubst '${MLFLOW_HOST}' < ../manifests/helm-mlflow-ingress-rule.yaml | kubectl apply -f -

kubectl get pods -n mlflow -o wide
echo "MLflow: http://$MLFLOW_HOST"