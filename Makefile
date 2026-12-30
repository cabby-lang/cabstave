# CabStave: learning to read music on the guitar, by playing along, in Cabby.
#
#   make            cabstave, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts, and its window run
#                   by a script with no screen, hearing a guitar played
#                   along (made as a sound file)
#   make install    into $(PREFIX)/bin, with a .desktop file and its icon
#   make uninstall  takes them out again
#   make apk        cabstave.apk, an Android app (Cabby's android/README.md
#                   says what that needs)
#
# Needs Cabby with a recording's pitch, filled paths with holes (#198), and
# its gui and sound libraries.

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabstave

cabstave: $(SOURCES)
	$(CABBY) -c src/cabstave.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabstave.cby --android --app-name CabStave --app-id org.cabby.cabstave -o cabstave.apk

check:
	$(CABBY) --check src/cabstave.cby
	$(CABBY) --style $(SOURCES)

test: cabstave
	tests/run.sh ./cabstave

# CabStave as a Mac app (CabStave.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabStave.app: cabstave data/cabstave.svg
	$(CABBY_MAC_APP) CabStave ./cabstave data/cabstave.svg --microphone "To hear your guitar as you play along." --category public.app-category.music

install: cabstave
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabstave $(DESTDIR)$(PREFIX)/bin/cabstave
	install -m 644 cabstave.desktop $(DESTDIR)$(PREFIX)/share/applications/cabstave.desktop
	install -m 644 data/cabstave.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabstave.svg
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabStave.app in Applications, opened from Launchpad and the Dock)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabStave.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabStave.app && \
		cp -R CabStave.app $(DESTDIR)$(APPLICATIONS)/CabStave.app && \
		echo "CabStave is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabStave.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabStave.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabstave $(DESTDIR)$(PREFIX)/share/applications/cabstave.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabstave.svg

clean:
	rm -rf cabstave cabstave.apk CabStave.app

.PHONY: all apk check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabstave apk: $(CABBY_BUILT)
