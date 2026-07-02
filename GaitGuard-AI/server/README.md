# FastAPI Server

This folder contains the backend for GaitGuard AI.

## Responsibilities

- Receive dataset CSV files from Flutter.
- Provide live CNN prediction endpoint.
- Manage doctor approval for training data.
- Build incremental mixed batches.
- Store training evaluations.
- Manage model versions and rollback.

## Run

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Open API docs:

```text
http://127.0.0.1:8000/docs
```

## Main Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Server status |
| GET | `/health` | Health check |
| POST | `/upload-dataset` | Upload CSV dataset |
| GET | `/datasets` | List uploaded datasets |
| POST | `/predict-cnn-live` | Live prediction from 128 samples |
| POST | `/train-cnn-incremental` | Incremental CNN training/evaluation |
| GET | `/training-evaluation` | Latest training evaluation |
| GET | `/ai-data-advice` | AI advice about data quality |
| GET | `/doctor/pending-training-data` | Datasets waiting approval |
| POST | `/doctor/approve-training-data` | Approve dataset for training |
| GET | `/model-versions` | List model versions |
| POST | `/rollback-model` | Rollback to a previous model version |

## Runtime Folders

These folders are generated automatically and ignored by git:

```text
datasets/
uploads/
trained_models/
evaluations/
mixed_training_batches/
approved_training_data/
```

## Important Note

The current server includes fallback/demo evaluation logic. Real TensorFlow retraining can be implemented by replacing `_train_or_simulate()` in `main.py` with actual CNN fine-tuning code.
