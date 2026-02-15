# /test Command

Run the project test suite using pytest with coverage reporting.

## Usage

```
/test [options]
```

## Behavior

When invoked, execute the following steps:

1. Detect the project root by looking for `pyproject.toml`, `setup.py`, or `setup.cfg`.
2. Check if pytest is installed in the current environment. If not, report the error and suggest `pip install pytest pytest-cov`.
3. Run the test suite with coverage:

```bash
pytest --cov=src --cov-report=term-missing -v
```

If the project uses a `tests/` directory, run:

```bash
pytest tests/ --cov=src --cov-report=term-missing -v
```

4. After the run completes, summarize:
   - Total tests: passed, failed, skipped, errors
   - Coverage percentage
   - Any failing test names with a one-line description of the failure

## Options

- `/test unit` -- Run only unit tests: `pytest tests/unit/ -v`
- `/test integration` -- Run only integration tests: `pytest tests/integration/ -v`
- `/test <pattern>` -- Run tests matching a keyword: `pytest -k "<pattern>" -v`
- `/test --fast` -- Run tests without coverage for faster feedback: `pytest -v --no-header`
- `/test --failed` -- Re-run only previously failed tests: `pytest --lf -v`

## Notes

- If `pyproject.toml` contains `[tool.pytest.ini_options]`, those settings are respected automatically.
- If the project uses `src/` layout, the `--cov=src` flag targets the source directory. Adjust if the project uses a different layout.
- Coverage threshold failures (configured via `fail_under` in pyproject.toml) will cause a non-zero exit code.
