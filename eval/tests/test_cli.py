from achetrail_eval.cli import main


def test_synthetic_run_writes_a_report(tmp_path, capsys):
    out = tmp_path / "report.md"
    main(["--synthetic", "--out", str(out)])
    text = out.read_text()
    assert "| synthetic | watch | loso |" in text
    assert "| synthetic | full | random |" in text
