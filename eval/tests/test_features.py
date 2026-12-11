import numpy as np
import pytest

from achetrail_eval.features import FEATURE_SETS, heart_features


def pulse(bpm, seconds, rate):
    t = np.arange(seconds * rate) / rate
    return np.sin(2 * np.pi * bpm / 60 * t)


def test_heart_rate_is_recovered_from_a_regular_pulse():
    features = heart_features(pulse(75, 60, 64), 64)
    assert features["hr_mean"] == pytest.approx(75, abs=1.5)


def test_a_regular_pulse_has_low_variability():
    features = heart_features(pulse(60, 60, 64), 64)
    assert features["rmssd"] < 20


def test_too_few_beats_give_missing_values():
    assert np.isnan(heart_features(np.zeros(64), 64)["hr_mean"])


def test_watch_feature_set_has_no_skin_signals():
    assert not any(name.startswith(("eda", "temp")) for name in FEATURE_SETS["watch"])
