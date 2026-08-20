.PHONY: install-symlinks install-project verify

install-symlinks:
	@bash scripts/install.sh

# Usage: make install-project PROJECT=/path/to/existing/dir
install-project:
	@if [ -z "$(PROJECT)" ]; then \
		echo "error: set PROJECT=/path/to/existing/directory" >&2; \
		exit 1; \
	fi
	@bash scripts/install.sh --project "$(PROJECT)"

verify:
	@bash scripts/verify.sh
