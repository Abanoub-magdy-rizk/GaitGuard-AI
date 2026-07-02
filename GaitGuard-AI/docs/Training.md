# Training and Retraining Guide

## Goal

Improve the CNN model gradually using new patient data without replacing all old data at once.

## Pipeline

```text
Collect data → Upload CSV → Doctor approval → Mix old/new data → Train → Evaluate → Version model → Rollback if needed
```

## Incremental Mixing

Default:

```text
70% old approved data + 30% new patient data
```

This prevents the model from forgetting old patterns while learning from new patient-specific data.

## Evaluation Metrics

After each training run, save:

- Accuracy
- Loss
- Precision
- Recall
- F1-score
- Label distribution
- Old/new sample count
- Model version

## Current Implementation

The server currently prepares mixed batches and creates demo evaluation reports. To enable real CNN fine-tuning, replace `_train_or_simulate()` in `server/main.py` with TensorFlow/Keras training code.
