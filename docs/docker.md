# Local and Docker Test Workflow

This project uses `uv` to manage the local virtual environment and run tests.

## Local test run with uv

Run all local tests (including html5lib fixtures and unit tests):

```bash
make test-local
```

This target:

1. Creates/updates `.venv` with `uv`.
2. Installs/syncs dependencies with `uv sync --extra dev`.
3. Ensures html5lib fixture symlinks exist.
4. Runs `run_tests.py` with the uv-managed interpreter.

Test output is written to:

- `logs/tests.log`

## Build and run tests in Docker

Build the Docker test image:

```bash
make docker-test-build
```

Run the test suite in the container and verify logs:

```bash
make docker-test-run
```

Or run both steps:

```bash
make docker-test
```

The Docker image includes project source and test code, then runs tests with uv inside the container.  
Container execution verifies that `logs/tests.log` exists and is non-empty before finishing.
