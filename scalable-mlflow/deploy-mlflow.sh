export REGION="eu-north-1"
export DB_HOST="$(terraform output -raw db_host)"
export SECRET_ARN="$(terraform output -raw db_secret_arn)"
echo "DB_HOST=$DB_HOST"
echo "SECRET_ARN=$SECRET_ARN"

SECRET="$(aws secretsmanager get-secret-value --secret-id "$SECRET_ARN" \
  --region "$REGION" --query SecretString --output text)"
DB_URI_B64="$(printf '%s' "$SECRET" | jq -j --arg host "$DB_HOST" \
  '"postgresql://\(.username|@uri):\(.password|@uri)@\($host):5432/mlflow?sslmode=require"' \
  | base64 -w0)"
export DB_URI_B64
envsubst '${DB_URI_B64}' < ../manifests/db-secret.yaml | kubectl apply -f -
unset SECRET DB_URI_B64

helm upgrade --install mlflow oci://ghcr.io/mlflow/charts/mlflow \
  -n mlflow \
  -f ../manifests/helm-mlflow-values.yaml

kubectl rollout restart deployment/mlflow-mlflow -n mlflow
kubectl rollout status deployment/mlflow-mlflow -n mlflow --timeout=180s

kubectl get pods -n mlflow -o wide