# GaitGuard Module 7 - Incremental CNN Training + AI Data Assistant

## What changed

### Server
New FastAPI endpoints:

- `POST /train-cnn-incremental`
  - Does not train on all data at once.
  - Builds a mixed batch using default `70% old approved data + 30% new patient data`.
  - New patient data replaces part of old data each training run.

- `GET /training-evaluation`
  - Returns latest training report.
  - Includes accuracy, loss, precision, recall, F1-score, used old/new samples, labels count, model version.

- `GET /ai-data-advice`
  - AI assistant tells if the data is enough.
  - Suggests collecting more Walking / Pre-FOG / FOG samples.

### Flutter
`ServerApiService` now has:

- `trainCnnIncremental()`
- `getTrainingEvaluation()`
- `getAiDataAdvice()`

## Training idea

Instead of using all old data every time:

```text
Old approved data 70%
+
New patient data 30%
=
Training batch
```

Then on next training, another part of old data gets replaced by newer patient data.

## Run server

```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Open:

```text
http://127.0.0.1:8000/docs
```

