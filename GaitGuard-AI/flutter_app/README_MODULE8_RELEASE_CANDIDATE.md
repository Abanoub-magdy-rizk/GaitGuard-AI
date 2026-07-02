# GaitGuard Module 8 - Release Candidate Additions

This module builds on Module 7 and adds the requested final workflow pieces:

## Added
- Doctor approval workflow before uploaded CSV enters the approved training memory.
- Incremental CNN training uses approved old data + new patient data.
- Model version registry.
- Active model tracking.
- Rollback endpoint to return to any previous model version.
- Fixed Flutter server API URLs for incremental training/evaluation/advice.
- Added Flutter client methods for pending datasets, approval, model versions, and rollback.
- Replaced default launcher icon with a GaitGuard-style icon in Android mipmap folders.

## New Server APIs
- GET `/doctor/pending-training-data`
- POST `/doctor/approve-training-data` with `{ "filename": "...csv" }`
- GET `/model-versions`
- POST `/rollback-model` with `{ "version": "cnn_inc_..." }`

## Existing Training APIs
- POST `/train-cnn-incremental`
- GET `/training-evaluation`
- GET `/ai-data-advice`

## Run
```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Then run Flutter:
```powershell
flutter clean
flutter pub get
flutter run
```

## Important
This module prepares the backend and client service layer for the final approval/model-management flow.
If you want visible buttons/screens for doctor approval and rollback, the next step is adding these actions to Doctor Dashboard UI.
