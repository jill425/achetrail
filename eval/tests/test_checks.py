import pytest

from achetrail_eval.checks import LeakageError, require_subject_disjoint, require_train_before_test


def test_shared_subject_is_rejected():
    with pytest.raises(LeakageError, match="s2"):
        require_subject_disjoint(["s1", "s2"], ["s2", "s3"])


def test_disjoint_subjects_are_accepted():
    require_subject_disjoint(["s1", "s2"], ["s3"])


def test_test_data_before_train_data_is_rejected():
    with pytest.raises(LeakageError):
        require_train_before_test([0, 60, 120], [90, 180])


def test_train_data_before_test_data_is_accepted():
    require_train_before_test([0, 60], [120, 180])
