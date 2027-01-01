# MLOPS Made Easy: From Infrastructure to Fully Automated ML Deployments

A hands-on collection of MLOps projects. Each one solves a real part of the machine learning lifecycle, from training a model to running the platform it depends on, and can be run, broken and extended.

## The lifecycle

```
 Data ─► Experiment ─► Pipeline ─► Registry ─► Deploy ─► Monitor
  │          │            │           │          │          │
  └──────────┴────────────┴───────────┴──────────┴──────────┘
                    feedback: retrain, rollback, improve
```

## Projects

| # | Project | What it shows | Key tools |
|---|---------|---------------|-----------|
| 1 | [Experiment tracking](notebooks/) | A baseline model with tracked runs and a registered model, logged to a remote MLflow server | MLflow, scikit-learn, EC2, RDS, S3 |
| 2 | [Scalable MLflow on AWS](scalable-mlflow/) | MLflow as a shared, autoscaling service, with the infrastructure defined as code | Terraform, EKS Fargate, Helm, RDS, S3, NGINX Ingress, HPA |

More projects will be added for orchestration, model deployment and monitoring.

## Running example

The modelling work uses one problem: predicting the trip duration of NYC green taxi rides. It is small enough to run on a laptop, yet realistic enough to raise real MLOps questions such as changing data, retraining and drift.

## Getting started

Prerequisites:

- Python 3.10+
- Git
- An AWS account for the cloud projects (these create resources that cost money, so destroy them when you finish)

```bash
git clone https://github.com/lihandafabius/MLOPS-MADE-EASY.git
cd MLOPS-MADE-EASY
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

Then open the project you want. Infrastructure projects list their own extra tools.

## Repository layout

```
MLOPS-MADE-EASY/
├── notebooks/          # project 1: experiment tracking
├── scalable-mlflow/    # project 2: MLflow on EKS Fargate
├── images/             # screenshots and diagrams
└── requirements.txt    # Python packages for the notebooks
```

## Acknowledgements

Inspired by the open-source [MLOps Zoomcamp](https://github.com/DataTalksClub/mlops-zoomcamp) from DataTalks.Club. Go and take the course too.

## Contributing

Issues and pull requests are welcome. Please keep each project runnable end to end.

## License

[MIT](LICENSE)
