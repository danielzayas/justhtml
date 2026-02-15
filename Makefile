.PHONY: docs check-uv uv-venv uv-sync test-fixtures test-local test-local-quiet docker-test-build docker-test-run docker-test

UV ?= uv
VENV ?= .venv
HTML5LIB_TESTS_REF ?= issue-191-quote-attributes
HTML5LIB_TESTS_DIR ?= ../html5lib-tests
DOCKER_TEST_IMAGE ?= danielzayas/harbor.arm.justhtml.oracle.7f92821c:latest
DOCKER_TEST_DOCKERFILE ?= docker/Dockerfile.oracle

docs:
	docker run --rm --network host -v "$$PWD":/srv/jekyll -w /srv/jekyll ruby:3.3 bash -lc 'set -e; gem install github-pages; export PATH="$$(ruby -e '\''print Gem.bindir'\'')":$$PATH; jekyll serve --source docs --baseurl /justhtml --host 0.0.0.0'

check-uv:
	@command -v "$(UV)" >/dev/null 2>&1 || { echo "ERROR: uv is required but not installed."; exit 1; }

uv-venv: check-uv
	$(UV) venv $(VENV)

uv-sync: uv-venv
	$(UV) sync --extra dev

test-fixtures:
	@if [ ! -d "$(HTML5LIB_TESTS_DIR)/.git" ]; then \
		echo "Cloning html5lib-tests ($(HTML5LIB_TESTS_REF)) into $(HTML5LIB_TESTS_DIR)"; \
		git clone --branch "$(HTML5LIB_TESTS_REF)" https://github.com/EmilStenstrom/html5lib-tests.git "$(HTML5LIB_TESTS_DIR)"; \
	else \
		echo "Using existing html5lib-tests at $(HTML5LIB_TESTS_DIR)"; \
	fi
	@mkdir -p tests
	@[ -e tests/html5lib-tests-tokenizer ] || ln -s ../../html5lib-tests/tokenizer tests/html5lib-tests-tokenizer
	@[ -e tests/html5lib-tests-tree ] || ln -s ../../html5lib-tests/tree-construction tests/html5lib-tests-tree
	@[ -e tests/html5lib-tests-serializer ] || ln -s ../../html5lib-tests/serializer tests/html5lib-tests-serializer
	@[ -e tests/html5lib-tests-encoding ] || ln -s ../../html5lib-tests/encoding tests/html5lib-tests-encoding

test-local: uv-sync test-fixtures
	$(UV) run --python $(VENV)/bin/python run_tests.py

test-local-quiet: uv-sync test-fixtures
	$(UV) run --python $(VENV)/bin/python run_tests.py -q

docker-test-build:
	docker build -f $(DOCKER_TEST_DOCKERFILE) -t $(DOCKER_TEST_IMAGE) .

docker-test-run:
	docker run --rm $(DOCKER_TEST_IMAGE) bash -lc 'uv run --python .venv/bin/python run_tests.py || true; test -s logs/tests.log && echo "Verified logs/tests.log exists and is non-empty."'

docker-test: docker-test-build docker-test-run
