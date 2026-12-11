from sklearn.model_selection import KFold, LeaveOneGroupOut


def random_folds(frame, folds=5, seed=0):
    return list(KFold(n_splits=folds, shuffle=True, random_state=seed).split(frame))


def leave_one_subject_out(frame):
    return list(LeaveOneGroupOut().split(frame, groups=frame["subject"]))


SPLITS = {"random": random_folds, "loso": leave_one_subject_out}
