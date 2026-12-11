def to_markdown(results):
    lines = [
        "| Dataset | Features | Split | Balanced accuracy | F1 | Folds | Subject overlap |",
        "|---|---|---|---|---|---|---|",
    ]
    for r in results:
        lines.append(
            f"| {r.dataset} | {r.features} | {r.split} | {r.balanced_accuracy:.3f} | {r.f1:.3f} | {r.folds} | {'yes' if r.subject_overlap else 'no'} |"
        )
    return "\n".join(lines) + "\n"


def shrinkage(results):
    by_key = {(r.dataset, r.features, r.split): r.balanced_accuracy for r in results}
    rows = []
    for (dataset, features, split), value in by_key.items():
        if split == "random" and (dataset, features, "loso") in by_key:
            rows.append((dataset, features, value, by_key[(dataset, features, "loso")]))
    return rows
