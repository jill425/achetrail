import csv
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pandas as pd

from .checks import require_subject_disjoint
from .evaluate import new_model
from .features import FEATURE_SETS, FULL_FEATURES
from .splits import leave_one_subject_out
from .wesad import AMUSEMENT, BASELINE, LABEL_RATE, STRESS, labelled_windows, read_record

MEDITATION = 4
AFTER_STRESS_REST, AFTER_STRESS_MEDITATION = 11, 12
CONTROL_REST, CONTROL_MEDITATION = 13, 14
UNSCORED = 0
PHASES = {UNSCORED, BASELINE, STRESS, AMUSEMENT, AFTER_STRESS_REST, AFTER_STRESS_MEDITATION, CONTROL_REST, CONTROL_MEDITATION}

COMPARISONS = {
    "rest after stress vs stress": (AFTER_STRESS_REST, STRESS),
    "meditation after stress vs stress": (AFTER_STRESS_MEDITATION, STRESS),
    "rest after stress vs rest after amusement": (AFTER_STRESS_REST, CONTROL_REST),
    "meditation after stress vs meditation after amusement": (AFTER_STRESS_MEDITATION, CONTROL_MEDITATION),
}

SMOOTHING_WINDOWS = 3
STRESS_WINDOWS = 3
CALM_WINDOWS = 2
STRESS_THRESHOLD = 0.5
HIT_SECONDS = 600

PANAS_STRESSED = 20


@dataclass
class ComparisonResult:
    comparison: str
    features: str
    scale: str
    balanced_accuracy: float
    low: float
    high: float
    subjects: int


@dataclass
class EventResult:
    features: str
    scale: str
    detected: int
    subjects: int
    false_alarms: int
    hours: float
    expected_by_chance: float


def segments(labels):
    edges = np.flatnonzero(np.diff(labels)) + 1
    starts = np.r_[0, edges]
    ends = np.r_[edges, len(labels)]
    return [(int(labels[start]), int(start), int(end)) for start, end in zip(starts, ends)]


def let_down_phases(labels):
    labels = np.asarray(labels).ravel()
    phases = np.where(np.isin(labels, [BASELINE, STRESS, AMUSEMENT]), labels, UNSCORED).astype(int)
    found = segments(labels)
    for condition, rest, meditation in (
        (STRESS, AFTER_STRESS_REST, AFTER_STRESS_MEDITATION),
        (AMUSEMENT, CONTROL_REST, CONTROL_MEDITATION),
    ):
        condition_end = max((end for label, _, end in found if label == condition), default=None)
        if condition_end is None:
            continue
        following = [(start, end) for label, start, end in found if label == MEDITATION and start >= condition_end]
        if not following:
            continue
        start, end = following[0]
        phases[condition_end:start] = rest
        phases[start:end] = meditation
    return phases


def load_let_down(root, window_seconds=60):
    rows, stress_ends = [], {}
    for path in sorted(Path(root).glob("S*/S*.pkl")):
        record = read_record(path)
        phases = let_down_phases(record["label"])
        rows.extend(labelled_windows(record, path.stem, phases, PHASES, window_seconds))
        stress_ends[path.stem] = max(end for phase, _, end in segments(phases) if phase == STRESS) / LABEL_RATE
    return pd.DataFrame(rows).rename(columns={"label": "phase"}), stress_ends


def relative_to_baseline(frame):
    frame = frame.copy()
    baseline = frame[frame["phase"] == BASELINE].groupby("subject")[FULL_FEATURES].mean()
    frame[FULL_FEATURES] = frame[FULL_FEATURES] - baseline.loc[frame["subject"]].to_numpy()
    return frame


def subject_accuracies(frame, columns, seed=0):
    frame = frame.reset_index(drop=True)
    accuracies = {}
    for train_index, test_index in leave_one_subject_out(frame):
        train, test = frame.iloc[train_index], frame.iloc[test_index]
        require_subject_disjoint(train["subject"], test["subject"])
        predicted = new_model(seed).fit(train[columns], train["target"]).predict(test[columns])
        correct = pd.Series(predicted == test["target"].to_numpy()).groupby(test["target"].to_numpy()).mean()
        if len(correct) == 2:
            accuracies[test["subject"].iloc[0]] = correct.mean()
    return accuracies


def interval(values, seed=0, draws=10000):
    values = np.asarray(values, dtype=float)
    picks = np.random.default_rng(seed).integers(0, len(values), (draws, len(values)))
    return np.percentile(values[picks].mean(axis=1), [2.5, 97.5])


def compare(frame, comparison, feature_set, scale, seed=0):
    positive, negative = COMPARISONS[comparison]
    columns = FEATURE_SETS[feature_set]
    kept = frame[frame["phase"].isin([positive, negative])].dropna(subset=columns)
    kept = kept.assign(target=(kept["phase"] == positive).astype(int))
    values = list(subject_accuracies(kept, columns, seed).values())
    low, high = interval(values, seed)
    return ComparisonResult(comparison, feature_set, scale, float(np.mean(values)), float(low), float(high), len(values))


def let_down_times(times, probabilities, window_seconds=60):
    smoothed = pd.Series(probabilities).rolling(SMOOTHING_WINDOWS, min_periods=1).median().to_numpy()
    stressed = smoothed >= STRESS_THRESHOLD
    events, stress_run, calm_run, armed = [], 0, 0, False
    for time, is_stressed in zip(times, stressed):
        stress_run = stress_run + 1 if is_stressed else 0
        calm_run = 0 if is_stressed else calm_run + 1
        armed = armed or stress_run >= STRESS_WINDOWS
        if armed and calm_run >= CALM_WINDOWS:
            events.append(time + window_seconds)
            armed = False
    return events


def score_events(events, stress_end):
    hits = [event for event in events if 0 <= event - stress_end <= HIT_SECONDS]
    return bool(hits), len(events) - len(hits[:1])


def detect_let_down(frame, stress_ends, feature_set, scale, seed=0):
    columns = FEATURE_SETS[feature_set]
    frame = frame.dropna(subset=columns).reset_index(drop=True)
    detected, false_alarms, windows, chance = 0, 0, 0, 0.0
    for train_index, test_index in leave_one_subject_out(frame):
        train, test = frame.iloc[train_index], frame.iloc[test_index].sort_values("start_s")
        require_subject_disjoint(train["subject"], test["subject"])
        train = train[train["phase"].isin([BASELINE, STRESS, AMUSEMENT])]
        model = new_model(seed).fit(train[columns], train["phase"] == STRESS)
        events = let_down_times(test["start_s"].to_numpy(), model.predict_proba(test[columns])[:, 1])
        hit, extra = score_events(events, stress_ends[test["subject"].iloc[0]])
        detected += hit
        false_alarms += extra
        windows += len(test)
        chance += 1 - (1 - min(1.0, HIT_SECONDS / 60 / len(test))) ** len(events)
    return EventResult(feature_set, scale, detected, frame["subject"].nunique(), false_alarms, windows / 60, chance)


def self_reported_stress(path):
    with open(path, encoding="latin1") as handle:
        rows = [[cell.strip() for cell in row] for row in csv.reader(handle, delimiter=";") if row]
    order = next(row for row in rows if row[0] == "# ORDER")[1:]
    conditions = [name for name in order if name and not name.endswith("Read")]
    panas = [row[1:] for row in rows if row[0] == "# PANAS"]
    return {condition: float(answers[PANAS_STRESSED]) for condition, answers in zip(conditions, panas)}


def self_report_change(path):
    stressed = self_reported_stress(path)
    conditions = list(stressed)
    after = conditions[conditions.index("TSST") + 1]
    return stressed["TSST"] - stressed[after]


def load_self_report_changes(root):
    return {path.parent.name: self_report_change(path) for path in sorted(Path(root).glob("S*/S*_quest.csv"))}


def run_let_down(root, seed=0):
    raw, stress_ends = load_let_down(root)
    comparisons, events = [], []
    for scale, frame in (("raw", raw), ("personal baseline", relative_to_baseline(raw))):
        for feature_set in ("watch", "full"):
            comparisons.extend(compare(frame, name, feature_set, scale, seed) for name in COMPARISONS)
            events.append(detect_let_down(frame, stress_ends, feature_set, scale, seed))
    return comparisons, events, load_self_report_changes(root)


def let_down_markdown(comparisons, events, changes):
    lines = [
        "| Comparison | Features | Scale | Balanced accuracy | 95% interval | Subjects |",
        "|---|---|---|---|---|---|",
    ]
    for r in comparisons:
        lines.append(f"| {r.comparison} | {r.features} | {r.scale} | {r.balanced_accuracy:.3f} | {r.low:.3f} to {r.high:.3f} | {r.subjects} |")
    lines += [
        "",
        "| Features | Scale | Let-down detected | Expected by chance | False alarms | False alarms per hour |",
        "|---|---|---|---|---|---|",
    ]
    for r in events:
        lines.append(f"| {r.features} | {r.scale} | {r.detected} of {r.subjects} | {r.expected_by_chance:.1f} | {r.false_alarms} | {r.false_alarms / r.hours:.2f} |")
    decreased = sum(change > 0 for change in changes.values())
    lines += ["", f"Self-reported stress decreased after the stress period in {decreased} of {len(changes)} subjects."]
    return "\n".join(lines) + "\n"
