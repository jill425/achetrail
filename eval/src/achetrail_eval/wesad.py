import pickle
from pathlib import Path

import numpy as np
import pandas as pd

from .features import heart_features, skin_features

LABEL_RATE = 700
BVP_RATE = 64
EDA_RATE = 4
TEMP_RATE = 4
BASELINE, STRESS, AMUSEMENT = 1, 2, 3
KEPT_LABELS = {BASELINE, STRESS, AMUSEMENT}


def window_label(labels, purity=0.8, kept=KEPT_LABELS):
    values, counts = np.unique(np.asarray(labels), return_counts=True)
    best = counts.argmax()
    if values[best] not in kept or counts[best] / counts.sum() < purity:
        return None
    return int(values[best])


def labelled_windows(record, subject, labels, kept, window_seconds=60):
    wrist = record["signal"]["wrist"]
    bvp = np.asarray(wrist["BVP"]).ravel()
    eda = np.asarray(wrist["EDA"]).ravel()
    temp = np.asarray(wrist["TEMP"]).ravel()
    total_seconds = len(labels) // LABEL_RATE
    rows = []
    for start in range(0, total_seconds - window_seconds + 1, window_seconds):
        end = start + window_seconds
        label = window_label(labels[start * LABEL_RATE:end * LABEL_RATE], kept=kept)
        if label is None:
            continue
        rows.append({
            "subject": subject,
            "start_s": start,
            "label": label,
            **heart_features(bvp[start * BVP_RATE:end * BVP_RATE], BVP_RATE),
            **skin_features(eda[start * EDA_RATE:end * EDA_RATE], EDA_RATE, temp[start * TEMP_RATE:end * TEMP_RATE], TEMP_RATE),
        })
    return rows


def subject_windows(record, subject, window_seconds=60):
    labels = np.asarray(record["label"]).ravel()
    rows = labelled_windows(record, subject, labels, KEPT_LABELS, window_seconds)
    return [{**row, "stress": int(row["label"] == STRESS)} for row in rows]


def read_record(path):
    with open(path, "rb") as handle:
        return pickle.load(handle, encoding="latin1")


def load_wesad(root, window_seconds=60):
    rows = []
    for path in sorted(Path(root).glob("S*/S*.pkl")):
        rows.extend(subject_windows(read_record(path), path.stem, window_seconds))
    return pd.DataFrame(rows)
