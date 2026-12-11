import numpy as np
import pandas as pd

DEFAULT_COLUMNS = {
    "subject": "PP",
    "condition": "Condition",
    "hr_mean": "HR",
    "rmssd": "RMSSD",
}
NO_STRESS = {"R", "N"}
MISSING = 999
SECONDS_TO_MS = 1000.0


def load_swell(path, columns=None):
    columns = {**DEFAULT_COLUMNS, **(columns or {})}
    raw = pd.read_csv(path)
    missing = [name for name in columns.values() if name not in raw.columns]
    if missing:
        raise KeyError(f"SWELL file has no columns {missing}. Give the correct names in 'columns'.")
    heart = raw[[columns["hr_mean"], columns["rmssd"]]].astype(float).replace(MISSING, np.nan)
    return pd.DataFrame({
        "subject": raw[columns["subject"]].astype(str),
        "stress": (~raw[columns["condition"]].astype(str).str.strip().str.upper().isin(NO_STRESS)).astype(int),
        "hr_mean": heart[columns["hr_mean"]],
        "rmssd": heart[columns["rmssd"]] * SECONDS_TO_MS,
    })
