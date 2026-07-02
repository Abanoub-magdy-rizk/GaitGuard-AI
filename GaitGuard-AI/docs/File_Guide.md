# File Guide

## Root Files

| File | Purpose |
|---|---|
| `README.md` | Main project documentation |
| `README_AR.md` | Arabic quick guide |
| `.gitignore` | Prevents generated/local files from being pushed |
| `LICENSE` | MIT license |

## Flutter App

| Path | Purpose |
|---|---|
| `flutter_app/lib/main.dart` | Flutter entry point |
| `flutter_app/lib/screens/` | UI screens |
| `flutter_app/lib/services/` | Bluetooth, Firebase, server, AI, and dataset services |
| `flutter_app/assets/images/` | UI assets |
| `flutter_app/assets/models/` | App AI model assets |
| `flutter_app/pubspec.yaml` | Flutter dependencies |

## ESP32

| Path | Purpose |
|---|---|
| `esp32/ESP32_GaitGuard_Final/ESP32_GaitGuard_Final.ino` | Main firmware |
| `esp32/FOG_Device_Components.xlsx` | Hardware component list |
| `esp32/README.md` | Hardware running guide |

## Server

| Path | Purpose |
|---|---|
| `server/main.py` | FastAPI backend |
| `server/requirements.txt` | Python dependencies |
| `server/README.md` | Server running guide |

## AI

| Path | Purpose |
|---|---|
| `ai/fog_cnn_focal.keras` | CNN model |
| `ai/fog_dataset (2).csv` | Dataset sample |
| `ai/fog_xgboost.json` | XGBoost model |
| `ai/Untitled.ipynb` | Training/experiment notebook |

## Docs

| Path | Purpose |
|---|---|
| `docs/Architecture.md` | System architecture |
| `docs/API_Documentation.md` | API endpoints |
| `docs/Dataset.md` | Dataset format and collection |
| `docs/Training.md` | Retraining workflow |
| `docs/GitHub_Upload_Guide.md` | GitHub upload steps |
