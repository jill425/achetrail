import pickle

import numpy as np
import pandas as pd
import pytest
from sklearn.tree import DecisionTreeClassifier

from achetrail_eval import let_down
from achetrail_eval.cli import main
from achetrail_eval.features import FULL_FEATURES
from achetrail_eval.let_down import (
    AFTER_STRESS_MEDITATION,
    AFTER_STRESS_REST,
    CONTROL_MEDITATION,
    CONTROL_REST,
    MEDITATION,
    UNSCORED,
    let_down_phases,
    let_down_times,
    relative_to_baseline,
    score_events,
    self_report_change,
    subject_accuracies,
)
from achetrail_eval.synthetic import subject_specific_stress
from achetrail_eval.wesad import AMUSEMENT, BASELINE, STRESS

STRESS_FIRST = [BASELINE, 0, STRESS, 0, 6, 0, MEDITATION, 0, AMUSEMENT, 0, 7, 0, MEDITATION, 0]
AMUSEMENT_FIRST = [BASELINE, 0, AMUSEMENT, 0, 7, 0, MEDITATION, 0, STRESS, 0, 6, 0, MEDITATION, 0]


def test_time_between_stress_and_the_next_meditation_is_rest_after_stress():
    phases = let_down_phases(STRESS_FIRST)
    assert list(phases[3:6]) == [AFTER_STRESS_REST] * 3
    assert phases[6] == AFTER_STRESS_MEDITATION


@pytest.mark.parametrize("labels", [STRESS_FIRST, AMUSEMENT_FIRST])
def test_the_period_after_amusement_is_the_control_in_both_protocol_orders(labels):
    phases = let_down_phases(labels)
    after = labels.index(AMUSEMENT) + 1
    assert list(phases[after:after + 3]) == [CONTROL_REST] * 3
    assert phases[after + 3] == CONTROL_MEDITATION
    assert phases[labels.index(STRESS) + 4] == AFTER_STRESS_MEDITATION


def test_time_before_a_condition_is_not_scored():
    assert let_down_phases(STRESS_FIRST)[1] == UNSCORED


def test_let_down_is_found_when_stress_probability_falls_after_a_stress_period():
    probabilities = [0.1] * 5 + [0.9] * 6 + [0.1] * 6
    events = let_down_times([60 * i for i in range(len(probabilities))], probabilities)
    assert len(events) == 1
    assert 660 < events[0] <= 660 + 300


def test_one_stressed_window_is_not_a_stress_period():
    probabilities = [0.1] * 5 + [0.9] + [0.1] * 5
    assert let_down_times([60 * i for i in range(len(probabilities))], probabilities) == []


def test_a_detection_before_the_stress_end_is_a_false_alarm():
    assert score_events([100], stress_end=200) == (False, 1)


def test_a_detection_soon_after_the_stress_end_is_a_hit():
    assert score_events([100, 300], stress_end=200) == (True, 1)


def test_personal_baseline_has_a_mean_of_zero():
    frame = pd.DataFrame({"subject": ["a", "a", "b"], "phase": [BASELINE, STRESS, BASELINE]})
    for name in FULL_FEATURES:
        frame[name] = [10.0, 15.0, 30.0]
    assert list(relative_to_baseline(frame)["hr_mean"]) == [0.0, 5.0, 0.0]


def test_each_subject_gets_one_accuracy_from_a_model_that_did_not_see_the_subject():
    frame = subject_specific_stress(subjects=4, windows=20).rename(columns={"stress": "target"})
    assert len(subject_accuracies(frame, FULL_FEATURES)) == 4


def questionnaire(order, stressed):
    lines = ["# Subj;S2", "# ORDER;" + ";".join(order), "# START;1"]
    for value in stressed:
        answers = ["1"] * 24
        answers[20] = str(value)
        lines.append("# PANAS;" + ";".join(answers))
    return "\n".join(lines) + "\n"


def test_self_report_change_uses_the_meditation_that_follows_stress(tmp_path):
    path = tmp_path / "S2_quest.csv"
    path.write_text(questionnaire(["Base", "Fun", "Medi 1", "TSST", "Medi 2", "bRead"], [1, 1, 3, 5, 2]))
    assert self_report_change(path) == 3


def write_subject(root, name, labels, rng):
    folder = root / name
    folder.mkdir()
    label = np.repeat(labels, 60 * 700)
    seconds = len(labels) * 60
    rate = 1.2 + 0.4 * np.repeat(np.array(labels) == STRESS, 60 * 64)
    wrist = {
        "BVP": np.sin(2 * np.pi * np.cumsum(rate) / 64).reshape(-1, 1),
        "EDA": rng.normal(1, 0.1, (seconds * 4, 1)),
        "TEMP": rng.normal(33, 0.1, (seconds * 4, 1)),
    }
    with open(folder / f"{name}.pkl", "wb") as handle:
        pickle.dump({"signal": {"wrist": wrist}, "label": label}, handle)
    (folder / f"{name}_quest.csv").write_text(questionnaire(["Base", "TSST", "Medi 1", "Fun", "Medi 2"], [1, 4, 1, 1, 1]))


def test_let_down_run_writes_comparisons_events_and_self_report(tmp_path, capsys, monkeypatch):
    monkeypatch.setattr(let_down, "new_model", lambda seed: DecisionTreeClassifier(random_state=seed))
    labels = [BASELINE] * 5 + [STRESS] * 5 + [0] * 4 + [MEDITATION] * 3 + [AMUSEMENT] * 3 + [0] * 2 + [MEDITATION] * 3
    for index in range(3):
        write_subject(tmp_path, f"S{index}", labels, np.random.default_rng(index))
    main(["--wesad", str(tmp_path), "--let-down"])
    text = capsys.readouterr().out
    assert "| rest after stress vs rest after amusement | watch | raw |" in text
    assert "3 of 3" in text
    assert "decreased after the stress period in 3 of 3 subjects" in text


def test_let_down_run_needs_wesad():
    with pytest.raises(SystemExit):
        main(["--synthetic", "--let-down"])
