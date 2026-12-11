from notebooks import report


def test_marimo_notebook_runs_cleanly() -> None:
    outputs, defs = report.app.run()
    assert defs["summary"] == "Reproducible report ready."
    assert outputs is not None
