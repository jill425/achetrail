import numpy as np
from scipy.signal import find_peaks

HEART_FEATURES = ["hr_mean", "rmssd"]
WATCH_FEATURES = ["hr_mean", "sdnn", "rmssd"]
FULL_FEATURES = WATCH_FEATURES + ["eda_mean", "eda_std", "eda_slope", "temp_mean", "temp_slope"]
FEATURE_SETS = {"heart": HEART_FEATURES, "watch": WATCH_FEATURES, "full": FULL_FEATURES}

MIN_BEAT_SECONDS = 0.33


def beat_intervals(bvp, rate):
    peaks, _ = find_peaks(np.asarray(bvp, dtype=float), distance=max(1, int(MIN_BEAT_SECONDS * rate)))
    return np.diff(peaks) / rate


def heart_features(bvp, rate):
    intervals = beat_intervals(bvp, rate)
    if len(intervals) < 3:
        return {"hr_mean": np.nan, "sdnn": np.nan, "rmssd": np.nan}
    return {
        "hr_mean": 60.0 / intervals.mean(),
        "sdnn": intervals.std(ddof=1) * 1000.0,
        "rmssd": np.sqrt(np.mean(np.diff(intervals) ** 2)) * 1000.0,
    }


def slope(values, rate):
    values = np.asarray(values, dtype=float)
    if len(values) < 2:
        return np.nan
    seconds = np.arange(len(values)) / rate
    return np.polyfit(seconds, values, 1)[0]


def skin_features(eda, eda_rate, temp, temp_rate):
    eda = np.asarray(eda, dtype=float)
    temp = np.asarray(temp, dtype=float)
    return {
        "eda_mean": eda.mean(),
        "eda_std": eda.std(),
        "eda_slope": slope(eda, eda_rate),
        "temp_mean": temp.mean(),
        "temp_slope": slope(temp, temp_rate),
    }
