# AI Models and Training Files

This folder contains CNN and model-related files for GaitGuard AI.

## Contents

| File | Description |
|---|---|
| `fog_cnn_focal.keras` | CNN model file |
| `fog_cnn_scaler.pkl` | Scaler/preprocessing file |
| `fog_dataset (2).csv` | Dataset sample |
| `fog_final_model.pkl` | Trained model artifact |
| `fog_model.h` | Possible embedded model/exported header |
| `fog_xgboost.json` | XGBoost model file |
| `Untitled.ipynb` | Notebook used for experiments/training |

## CNN Input

The live system expects a window of sensor samples:

```text
128 samples × 3 axes
```

Usually:

```text
ax, ay, az
```

Classes:

```text
Walking
Pre-FOG
FOG
```

## Incremental Retraining Idea

Instead of training on all data every time, the server mixes:

```text
70% old approved data + 30% new patient data
```

Then it produces an evaluation report:

- Accuracy
- Loss
- Precision
- Recall
- F1-score
- Model version
- Old/new data usage

## How to Extend Real Training

Update this function in:

```text
server/main.py
```

Function:

```python
_train_or_simulate(...)
```

Replace the demo evaluation with TensorFlow/Keras fine-tuning.
