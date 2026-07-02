# API Documentation

Base URL example:

```text
http://192.168.1.6:8000
```

## Health

```http
GET /health
```

## Upload Dataset

```http
POST /upload-dataset
Content-Type: multipart/form-data
```

Field:

```text
file: CSV file
```

## Live CNN Prediction

```http
POST /predict-cnn-live
Content-Type: application/json
```

Body:

```json
{
  "samples": [[0.1, 0.2, 9.8], [0.2, 0.1, 9.7]]
}
```

Response:

```json
{
  "ok": true,
  "label": "Walking",
  "prediction": "Walking",
  "probability": 0.87,
  "source": "cnn"
}
```

## Incremental Training

```http
POST /train-cnn-incremental
```

Body:

```json
{
  "old_ratio": 0.7,
  "new_ratio": 0.3,
  "max_windows": 600,
  "epochs": 3,
  "batch_size": 32
}
```

## Evaluation

```http
GET /training-evaluation
```

## Doctor Approval

```http
GET /doctor/pending-training-data
POST /doctor/approve-training-data
```

Approval body:

```json
{
  "filename": "dataset.csv"
}
```

## Model Versioning

```http
GET /model-versions
POST /rollback-model
```

Rollback body:

```json
{
  "version": "cnn_inc_20260702_120000"
}
```
