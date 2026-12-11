from dataclasses import dataclass

import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import balanced_accuracy_score, f1_score

from .checks import require_subject_disjoint, shared_subjects
from .splits import SPLITS


@dataclass
class Result:
    dataset: str
    features: str
    split: str
    balanced_accuracy: float
    f1: float
    folds: int
    subject_overlap: bool


def new_model(seed=0):
    return RandomForestClassifier(n_estimators=200, random_state=seed, class_weight="balanced", n_jobs=-1)


def score(train, test, columns, seed=0):
    model = new_model(seed).fit(train[columns], train["stress"])
    predicted = model.predict(test[columns])
    return balanced_accuracy_score(test["stress"], predicted), f1_score(test["stress"], predicted, zero_division=0)


def evaluate_split(frame, dataset, feature_set, columns, split, seed=0):
    frame = frame.dropna(subset=columns).reset_index(drop=True)
    accuracies, f1s, overlap = [], [], False
    for train_index, test_index in SPLITS[split](frame):
        train, test = frame.iloc[train_index], frame.iloc[test_index]
        if test["stress"].nunique() < 2 and split == "random":
            continue
        if split == "loso":
            require_subject_disjoint(train["subject"], test["subject"])
        overlap = overlap or bool(shared_subjects(train["subject"], test["subject"]))
        accuracy, f1 = score(train, test, columns, seed)
        accuracies.append(accuracy)
        f1s.append(f1)
    return Result(dataset, feature_set, split, float(np.mean(accuracies)), float(np.mean(f1s)), len(accuracies), overlap)


def evaluate_cross(train_frame, test_frame, train_name, test_name, feature_set, columns, seed=0):
    train_frame = train_frame.dropna(subset=columns)
    test_frame = test_frame.dropna(subset=columns)
    require_subject_disjoint(
        [f"{train_name}:{s}" for s in train_frame["subject"]],
        [f"{test_name}:{s}" for s in test_frame["subject"]],
    )
    accuracy, f1 = score(train_frame, test_frame, columns, seed)
    return Result(f"{train_name} -> {test_name}", feature_set, "cross-dataset", float(accuracy), float(f1), 1, False)
