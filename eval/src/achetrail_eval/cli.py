import argparse
from pathlib import Path

from .evaluate import evaluate_cross, evaluate_split
from .features import FEATURE_SETS, HEART_FEATURES
from .let_down import let_down_markdown, run_let_down
from .report import to_markdown
from .swell import load_swell
from .synthetic import subject_specific_stress
from .wesad import load_wesad


def datasets(arguments):
    found = {}
    if arguments.synthetic:
        found["synthetic"] = (subject_specific_stress(seed=arguments.seed), list(FEATURE_SETS))
    if arguments.wesad:
        found["WESAD"] = (load_wesad(arguments.wesad), list(FEATURE_SETS))
    if arguments.swell:
        found["SWELL"] = (load_swell(arguments.swell), ["heart"])
    return found


def run(arguments):
    found = datasets(arguments)
    results = []
    for name, (frame, feature_sets) in found.items():
        for feature_set in feature_sets:
            for split in ("random", "loso"):
                results.append(evaluate_split(frame, name, feature_set, FEATURE_SETS[feature_set], split, arguments.seed))
    if "WESAD" in found and "SWELL" in found:
        wesad, swell = found["WESAD"][0], found["SWELL"][0]
        results.append(evaluate_cross(wesad, swell, "WESAD", "SWELL", "heart", HEART_FEATURES, arguments.seed))
        results.append(evaluate_cross(swell, wesad, "SWELL", "WESAD", "heart", HEART_FEATURES, arguments.seed))
    return results


def main(argv=None):
    parser = argparse.ArgumentParser(prog="achetrail-eval")
    parser.add_argument("--synthetic", action="store_true")
    parser.add_argument("--wesad", type=Path)
    parser.add_argument("--swell", type=Path)
    parser.add_argument("--let-down", action="store_true")
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--out", type=Path)
    arguments = parser.parse_args(argv)
    if not (arguments.synthetic or arguments.wesad or arguments.swell):
        parser.error("give --synthetic, --wesad, or --swell")
    if arguments.let_down and not arguments.wesad:
        parser.error("--let-down needs --wesad")
    if arguments.let_down:
        table = let_down_markdown(*run_let_down(arguments.wesad, arguments.seed))
    else:
        table = to_markdown(run(arguments))
    if arguments.out:
        arguments.out.parent.mkdir(parents=True, exist_ok=True)
        arguments.out.write_text(table)
    print(table)
