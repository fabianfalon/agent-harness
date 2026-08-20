.PHONY: install-symlinks verify

install-symlinks:
	@bash scripts/install.sh

verify:
	@bash scripts/verify.sh
