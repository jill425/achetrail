import numpy as np
import pandas as pd


def subject_specific_stress(subjects=15, windows=80, seed=0):
    rng = np.random.default_rng(seed)
    rows = []
    for index in range(subjects):
        baseline = rng.normal([75, 50, 40, 2.0, 33.0], [8, 12, 10, 0.8, 0.6])
        response = rng.normal([4, -6, -5, 0.6, -0.1], [9, 12, 10, 0.9, 0.3])
        for window in range(windows):
            stress = int(window % 4 == 0)
            values = baseline + stress * response + rng.normal(0, [2, 4, 3, 0.2, 0.1])
            rows.append({
                "subject": f"syn{index:02d}",
                "start_s": window * 60,
                "stress": stress,
                "hr_mean": values[0],
                "sdnn": values[1],
                "rmssd": values[2],
                "eda_mean": values[3],
                "eda_std": abs(values[3]) * 0.1,
                "eda_slope": 0.0,
                "temp_mean": values[4],
                "temp_slope": 0.0,
            })
    return pd.DataFrame(rows)
