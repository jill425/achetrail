class LeakageError(Exception):
    pass


def shared_subjects(train_subjects, test_subjects):
    return sorted(set(train_subjects) & set(test_subjects))


def require_subject_disjoint(train_subjects, test_subjects):
    shared = shared_subjects(train_subjects, test_subjects)
    if shared:
        raise LeakageError(f"subjects in both train and test: {shared}")


def require_train_before_test(train_times, test_times):
    if len(train_times) and len(test_times) and max(train_times) >= min(test_times):
        raise LeakageError("train data is not fully before test data")
