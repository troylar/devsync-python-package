# pytest Best Practices and Patterns

## Test File Organization

Place tests in a top-level `tests/` directory mirroring the source structure:

```
src/myapp/
    auth/
        service.py
    orders/
        service.py
tests/
    auth/
        test_service.py
    orders/
        test_service.py
    conftest.py
```

Name test files with the `test_` prefix. Name test functions with `test_` prefix followed by a description of the behavior being tested, not the function name. Good: `test_login_fails_with_expired_token`. Bad: `test_login_3`.

## Fixtures

Define fixtures in `conftest.py` files at the appropriate directory level. Fixtures in the root `conftest.py` are available to all tests. Fixtures in subdirectory `conftest.py` files are scoped to that directory.

Use the narrowest fixture scope that works:

- `function` (default) -- created fresh for each test
- `class` -- shared across tests in a class
- `module` -- shared across tests in a file
- `session` -- shared across the entire test run

Use `session` scope for expensive setup like database connections or Docker containers. Always clean up resources with `yield` fixtures:

```python
@pytest.fixture(scope="session")
def db_connection() -> Generator[Connection, None, None]:
    conn = create_connection()
    yield conn
    conn.close()
```

Use `tmp_path` (function-scoped) or `tmp_path_factory` (session-scoped) for filesystem operations. Never write to fixed paths in tests.

## Parametrize

Use `@pytest.mark.parametrize` for testing multiple inputs against the same logic. Provide descriptive IDs:

```python
@pytest.mark.parametrize(
    "input_value,expected",
    [
        ("valid@example.com", True),
        ("missing-at-sign", False),
        ("", False),
    ],
    ids=["valid-email", "missing-at", "empty-string"],
)
def test_email_validation(input_value: str, expected: bool) -> None:
    assert validate_email(input_value) == expected
```

Stack multiple `@pytest.mark.parametrize` decorators to create a cartesian product of test cases when testing combinations of independent parameters.

## Assertions

Use plain `assert` statements. pytest rewrites assertions to provide detailed failure output. Do not use `assertEqual` or other unittest-style methods.

For exception testing, use `pytest.raises` as a context manager and verify the message:

```python
with pytest.raises(ValueError, match="must be positive"):
    calculate_price(-1)
```

For approximate floating point comparisons, use `pytest.approx`:

```python
assert calculate_tax(100.0) == pytest.approx(7.25, abs=0.01)
```

## Mocking

Use `unittest.mock.patch` or `pytest-mock`'s `mocker` fixture. Patch where the object is used, not where it is defined:

```python
def test_send_notification(mocker: MockerFixture) -> None:
    mock_client = mocker.patch("myapp.notifications.email_client")
    send_notification("user@example.com", "Hello")
    mock_client.send.assert_called_once()
```

Prefer dependency injection over patching when possible. If a function is hard to test without extensive mocking, refactor the function.

Never mock what you do not own. Wrap third-party APIs in thin adapter classes and mock the adapter.

## Markers

Use built-in and custom markers to categorize tests:

```python
@pytest.mark.slow
def test_full_data_pipeline() -> None: ...

@pytest.mark.integration
def test_database_roundtrip() -> None: ...
```

Register custom markers in `pyproject.toml` to avoid warnings:

```toml
[tool.pytest.ini_options]
markers = [
    "slow: marks tests that take more than 10 seconds",
    "integration: marks tests requiring external services",
]
```

## Test Structure

Follow the Arrange-Act-Assert pattern. Separate the three phases with blank lines for readability:

```python
def test_order_total_applies_discount() -> None:
    order = Order(items=[Item(price=100), Item(price=50)])
    discount = Discount(percentage=10)

    total = order.calculate_total(discount=discount)

    assert total == pytest.approx(135.0)
```

Each test should verify one behavior. If a test has multiple unrelated assertions, split it into separate tests.

## Coverage

Run tests with coverage enabled:

```bash
pytest --cov=src --cov-report=term-missing --cov-fail-under=80
```

Configure coverage in `pyproject.toml`:

```toml
[tool.coverage.run]
source = ["src"]
omit = ["*/tests/*", "*/migrations/*"]

[tool.coverage.report]
fail_under = 80
show_missing = true
```

Do not chase 100% coverage. Focus coverage on business logic and edge cases. Exclude configuration files, migrations, and trivial boilerplate.

## Common Pitfalls

- Do not share mutable state between tests. Each test must be independent.
- Do not rely on test execution order. Tests must pass when run individually or in any order.
- Do not use `time.sleep` in tests. Use polling utilities or event-based synchronization.
- Do not make network calls in unit tests. Use `responses`, `httpx-mock`, or `pytest-httpserver` for HTTP mocking.
- Do not import test utilities from other test files. Put shared helpers in `conftest.py` or a `tests/helpers/` package.
