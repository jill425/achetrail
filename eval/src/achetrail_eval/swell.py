import pandas as pd

DEFAULT_COLUMNS = {
    "subject": "subject",
    "condition": "condition",
    "hr_mean": "HR",
    "sdnn": "SDRR",
    "rmssd": "RMSSD",
}
NO_STRESS = "no stress"


def load_swell(path, columns=None):
    columns = {**DEFAULT_COLUMNS, **(columns or {})}
    raw = pd.read_csv(path)
    missing = [name for name in columns.values() if name not in raw.columns]
    if missing:
        raise KeyError(f"SWELL file has no columns {missing}. Give the correct names in 'columns'.")
    return pd.DataFrame({
        "subject": raw[columns["subject"]].astype(str),
        "stress": (raw[columns["condition"]].astype(str).str.strip().str.lower() != NO_STRESS).astype(int),
        "hr_mean": raw[columns["hr_mean"]].astype(float),
        "sdnn": raw[columns["sdnn"]].astype(float),
        "rmssd": raw[columns["rmssd"]].astype(float),
    })
