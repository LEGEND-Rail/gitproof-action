.PHONY: help
help: ## Show the targets
	@awk -F ':.*## ' '/^[a-z-]+:.*## /{printf "%-24s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: architecture-pictures
architecture-pictures: ## Put the typed labels (<name>.typ) on the isometric drawings (<name>-base.jpg) of docs/architecture/diagrams
	@command -v typst >/dev/null 2>&1 || { echo >&2 "typst is not installed. Run 'brew install typst' and try again."; exit 1; }
	@set -e; for b in docs/architecture/diagrams/*-base.jpg; do n="$${b%-base.jpg}"; \
		typst compile --ppi 72 "$$n.typ" "$$n.tmp.png"; \
		sips -s format jpeg -s formatOptions 88 "$$n.tmp.png" --out "$$n.jpg" >/dev/null; rm "$$n.tmp.png"; \
		echo "--> $$n.jpg"; done
