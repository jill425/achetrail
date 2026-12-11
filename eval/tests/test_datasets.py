import pickle
from pathlib import Path

import numpy as np

from achetrail_eval.swell import load_swell
from achetrail_eval.wesad import BASELINE, STRESS, load_wesad, window_label

FIXTURES = Path(__file__).parent / "fixtures"


def test_window_label_takes_the_majority_label():
    assert window_label([STRESS] * 9 + [BASELINE]) == STRESS


def test_window_label_skips_mixed_windows():
    assert window_label([STRESS] * 6 + [BASELINE] * 4) is None


def test_window_label_skips_unused_labels():
    assert window_label([0] * 10) is None


def wesad_record(labels_per_minute):
    minutes = len(labels_per_minute)
    t = np.arange(minutes * 60 * 64) / 64
    return {
        "signal": {"wrist": {
            "BVP": np.sin(2 * np.pi * 1.2 * t).reshape(-1, 1),
            "EDA": np.ones((minutes * 60 * 4, 1)),
            "TEMP": np.full((minutes * 60 * 4, 1), 33.0),
        }},
        "label": np.repeat(labels_per_minute, 60 * 700),
    }


def test_wesad_loader_makes_one_row_per_labelled_minute(tmp_path):
    folder = tmp_path / "S2"
    folder.mkdir()
    with open(folder / "S2.pkl", "wb") as handle:
        pickle.dump(wesad_record([BASELINE, STRESS, 0]), handle)
    frame = load_wesad(tmp_path)
    assert list(frame["stress"]) == [0, 1]
    assert set(frame["subject"]) == {"S2"}


def test_swell_loader_marks_time_pressure_and_interruption_as_stress():
    frame = load_swell(FIXTURES / "swell_sample.csv")
    assert list(frame["stress"]) == [0, 1, 0, 1]
    assert list(frame.columns) == ["subject", "stress", "hr_mean", "rmssd"]


def test_swell_loader_reads_999_as_missing():
    frame = load_swell(FIXTURES / "swell_sample.csv")
    assert frame[["hr_mean", "rmssd"]].iloc[2].isna().all()


def test_swell_loader_gives_rmssd_in_milliseconds():
    frame = load_swell(FIXTURES / "swell_sample.csv")
    assert abs(frame["rmssd"].iloc[0] - 61.42) < 1e-6
