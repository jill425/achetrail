from achetrail_eval.cli import main


def test_synthetic_run_writes_a_report(tmp_path, capsys):
    out = tmp_path / "report.md"
    main(["--synthetic", "--out", str(out)])
    text = out.read_text()
    assert "| synthetic | watch | loso |" in text
    assert "| synthetic | full | random |" in text


def test_swell_run_uses_heart_features_only(tmp_path, capsys):
    rows = ["PP,C,Condition,timestamp,HR,RMSSD,SCL"]
    for subject in range(4):
        for minute in range(10):
            condition = "T" if minute % 2 else "N"
            rows.append(f"PP{subject},1,{condition},0,{70 + 10 * (minute % 2)},{0.05 - 0.01 * (minute % 2)},1")
    source = tmp_path / "swell.csv"
    source.write_text("\n".join(rows) + "\n")
    main(["--swell", str(source)])
    text = capsys.readouterr().out
    assert "| SWELL | heart | loso |" in text
    assert "| SWELL | watch |" not in text
