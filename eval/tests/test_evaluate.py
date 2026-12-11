from achetrail_eval.evaluate import evaluate_cross, evaluate_split
from achetrail_eval.features import FEATURE_SETS
from achetrail_eval.report import shrinkage, to_markdown
from achetrail_eval.synthetic import subject_specific_stress

WATCH = FEATURE_SETS["watch"]


def test_random_split_scores_higher_than_leave_one_subject_out():
    frame = subject_specific_stress(seed=1)
    random = evaluate_split(frame, "syn", "watch", WATCH, "random")
    loso = evaluate_split(frame, "syn", "watch", WATCH, "loso")
    assert random.balanced_accuracy - loso.balanced_accuracy > 0.1


def test_random_split_reports_subject_overlap():
    frame = subject_specific_stress(subjects=4, windows=20)
    assert evaluate_split(frame, "syn", "watch", WATCH, "random").subject_overlap


def test_leave_one_subject_out_has_no_subject_overlap():
    frame = subject_specific_stress(subjects=4, windows=20)
    result = evaluate_split(frame, "syn", "watch", WATCH, "loso")
    assert not result.subject_overlap
    assert result.folds == 4


def test_cross_dataset_trains_on_one_dataset_and_tests_on_the_other():
    a = subject_specific_stress(subjects=4, windows=20, seed=2)
    b = subject_specific_stress(subjects=4, windows=20, seed=3)
    result = evaluate_cross(a, b, "A", "B", "watch", WATCH)
    assert result.dataset == "A -> B"
    assert result.split == "cross-dataset"


def test_report_has_one_row_per_result():
    frame = subject_specific_stress(subjects=4, windows=20)
    results = [evaluate_split(frame, "syn", "watch", WATCH, split) for split in ("random", "loso")]
    assert to_markdown(results).count("| syn |") == 2
    assert len(shrinkage(results)) == 1
