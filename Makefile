# Dynamic Island — panel plasmoid + headless collector
PREFIX      ?= $(HOME)/.local
PLUGIN_ID   ?= com.arvin.dynamicisland
SRC         := dynamic-island
SHARE_DIR   ?= $(PREFIX)/share/plasma-dynamic-island
BIN_DIR     ?= $(PREFIX)/bin

.PHONY: install uninstall plasma check

# Reload plasmashell safely. A bare `plasmashell --replace` inherits the
# calling shell's environment; from a tty/ssh shell (no DISPLAY or
# WAYLAND_DISPLAY) Qt aborts in createEventDispatcher and dumps core.
# Prefer the systemd user service (it owns the session environment);
# only fall back to --replace when a display environment exists.
define reload_plasmashell
	if systemctl --user cat plasma-plasmashell.service >/dev/null 2>&1; then \
		systemctl --user restart plasma-plasmashell; \
	elif [ -n "$$WAYLAND_DISPLAY" ] || [ -n "$$DISPLAY" ]; then \
		{ plasmashell --replace >/dev/null 2>&1 </dev/null & }; \
	else \
		echo "warning: no plasma-plasmashell.service and no display environment;"; \
		echo "         skipping plasmashell reload (run 'make plasma' from your desktop terminal)"; \
	fi
endef

check:
	@command -v kpackagetool6 >/dev/null || { \
		echo "error: kpackagetool6 not found. On Arch/Manjaro install plasma-workspace / plasma-desktop."; \
		exit 1; \
	}
	@command -v python3 >/dev/null || { \
		echo "error: python3 not found. On Arch/Manjaro: pacman -S python"; \
		exit 1; \
	}
	@command -v plasmashell >/dev/null || { \
		echo "error: plasmashell not found. Install KDE Plasma 6 first."; \
		exit 1; \
	}
	@echo "Dependencies OK (kpackagetool6, python3, plasmashell)"

install: check
	@if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx '$(PLUGIN_ID)'; then \
		kpackagetool6 -t Plasma/Applet -u "$(CURDIR)/$(SRC)"; \
	else \
		kpackagetool6 -t Plasma/Applet -i "$(CURDIR)/$(SRC)"; \
	fi
	mkdir -p "$(SHARE_DIR)/scripts" "$(BIN_DIR)" "$(HOME)/.config/autostart"
	# v1.3 collector only — the legacy collector is not shipped
	install -m 755 scripts/di-v13-collector.sh "$(SHARE_DIR)/scripts/di-v13-collector.sh"
	install -m 644 scripts/di-gpu.py "$(SHARE_DIR)/scripts/di-gpu.py"
	install -m 755 scripts/di-activate-pid.sh "$(BIN_DIR)/di-activate-pid.sh"
	install -m 644 data/plasma-dynamic-island-autostart.desktop \
		"$(HOME)/.config/autostart/plasma-dynamic-island-collector.desktop"
	@# Seed the greeting-name env file; never clobber an existing user-edited copy
	@if [ -f .env ] && [ ! -f "$(HOME)/.config/dynamic-island.env" ]; then \
		install -m 644 .env "$(HOME)/.config/dynamic-island.env"; \
	fi
	@# Kill existing collectors via pidfile / exact argv (avoid pkill -f matching this shell)
	@if [ -f "$(SHARE_DIR)/collector.pid" ]; then \
		kill "$$(cat "$(SHARE_DIR)/collector.pid")" 2>/dev/null || true; \
		rm -f "$(SHARE_DIR)/collector.pid"; \
	fi
	@ps -eo pid=,args= | awk '/\/plasma-dynamic-island\/scripts\/di-v13-collector\.sh($$| )/ {print $$1}' | while read -r pid; do kill "$$pid" 2>/dev/null || true; done
	@sleep 0.2
	@nohup "$(SHARE_DIR)/scripts/di-v13-collector.sh" >/tmp/di-v13-collector.log 2>&1 </dev/null & echo $$! > "$(SHARE_DIR)/collector.pid"
	@# Soft reload — do not fail install if the reload is denied
	@$(reload_plasmashell)
	@echo "Installed $(PLUGIN_ID)"; \
		echo ""; \
		echo "Add to panel: right-click panel → Add Widgets → search \"Dynamic Island\""; \
		echo "Collector log: /tmp/di-v13-collector.log"; \
		echo "Autostart: ~/.config/autostart/plasma-dynamic-island-collector.desktop"

uninstall:
	@command -v kpackagetool6 >/dev/null && kpackagetool6 -t Plasma/Applet -r "$(PLUGIN_ID)" 2>/dev/null || true
	@if [ -f "$(SHARE_DIR)/collector.pid" ]; then kill "$$(cat "$(SHARE_DIR)/collector.pid")" 2>/dev/null || true; fi
	@ps -eo pid=,args= | awk '/\/plasma-dynamic-island\/scripts\/di-v13-collector\.sh($$| )/ {print $$1}' | while read -r pid; do kill "$$pid" 2>/dev/null || true; done
	rm -rf "$(SHARE_DIR)"
	rm -f "$(BIN_DIR)/di-activate-pid.sh"
	rm -f "$(HOME)/.config/autostart/plasma-dynamic-island-collector.desktop"
	@$(reload_plasmashell)
	@echo "Removed $(PLUGIN_ID), collector scripts, and autostart entry"

plasma:
	@$(reload_plasmashell)
	@echo "plasmashell reload requested"
