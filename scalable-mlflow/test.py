import mlflow

mlflow.set_tracking_uri("http://localhost:5000")
mlflow.set_experiment("smoke-test")

with mlflow.start_run():
    mlflow.log_param("source", "fargate")   # stored in RDS
    mlflow.log_metric("score", 0.9)
    mlflow.log_text("hello", "hello.txt")   # stored in S3

print("Logged. Check the run and hello.txt in the UI.")
