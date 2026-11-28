# ePad Makefile
#
#   make                        build translations (locale/) and build/epad.desktop
#   sudo make install           install under PREFIX (default /usr/local)
#   make install DESTDIR=DIR PREFIX=/usr
#                               staged install, used for packaging
#   make uninstall              remove what "make install" put under PREFIX
#   make check                  syntax checks, desktop file and man page lint
#   make pot                    regenerate po/epad.pot from the sources
#   make update-po              pot + merge the new strings into po/*.po
#   make clean
#
# Build time: GNU make and gettext (msgfmt; xgettext/msgmerge for pot/update-po).
# Run time:   python3 and python3-efl.
#
# Tip: run "make" as your normal user first, then "sudo make install", so the
# generated files in locale/ and build/ do not end up owned by root.

PREFIX       ?= /usr/local
DESTDIR      ?=
BINDIR       ?= $(PREFIX)/bin
DATADIR      ?= $(PREFIX)/share
APPDIR       ?= $(DATADIR)/epad
MANDIR       ?= $(DATADIR)/man/man1
APPSDIR      ?= $(DATADIR)/applications
ICONDIR      ?= $(DATADIR)/icons/hicolor/256x256/apps
LOCALEDIR    ?= $(DATADIR)/locale
DOCDIR       ?= $(DATADIR)/doc/epad
# Packaging can pass INSTALL_DOCS=0 and ship the licence files its own way
INSTALL_DOCS ?= 1
INSTALL      ?= install

# Version taken from the script (__version__ = "x.y.z")
VERSION := $(shell sed -n 's/^__version__ *= *"\(.*\)".*/\1/p' epad)

# Languages come from po/LINGUAS (one per line, "#" starts a comment)
LANGS    := $(shell grep -hv '^\#' po/LINGUAS 2>/dev/null)
MO_FILES := $(foreach l,$(LANGS),locale/$(l)/LC_MESSAGES/epad.mo)

.PHONY: all install uninstall check pot update-po clean help

all: $(MO_FILES) build/epad.desktop

help:
	@sed -n '2,12p' Makefile

# po/<lang>.po -> locale/<lang>/LC_MESSAGES/epad.mo
# (epad looks for ./locale when it is run from the source tree)
locale/%/LC_MESSAGES/epad.mo: po/%.po
	@mkdir -p $(dir $@)
	msgfmt --check --statistics -o $@ $<

# data/epad.desktop.in + po/*.po -> translated .desktop
build/epad.desktop: data/epad.desktop.in po/LINGUAS $(wildcard po/*.po)
	@mkdir -p build
	msgfmt --desktop --template $< -d po -o $@

install: all
	$(INSTALL) -d $(DESTDIR)$(APPDIR)/epad_ext $(DESTDIR)$(BINDIR) \
	  $(DESTDIR)$(MANDIR) $(DESTDIR)$(APPSDIR) $(DESTDIR)$(ICONDIR)
# Script and its private modules live together in APPDIR; bin/epad is a
# symlink to the script. Python follows the symlink, so "import epad_ext" works.
	$(INSTALL) -m 755 epad $(DESTDIR)$(APPDIR)/epad
	$(INSTALL) -m 644 epad_ext/*.py $(wildcard epad_ext/LICENSE* epad_ext/README*) \
	  $(DESTDIR)$(APPDIR)/epad_ext/
	target=$$(realpath -m --relative-to=$(BINDIR) $(APPDIR)/epad 2>/dev/null || echo $(APPDIR)/epad); \
	  ln -sf "$$target" $(DESTDIR)$(BINDIR)/epad
	$(INSTALL) -m 644 epad.1 $(DESTDIR)$(MANDIR)/epad.1
	$(INSTALL) -m 644 build/epad.desktop $(DESTDIR)$(APPSDIR)/epad.desktop
	$(INSTALL) -m 644 data/icons/epad.png $(DESTDIR)$(ICONDIR)/epad.png
	for l in $(LANGS); do \
	  $(INSTALL) -d $(DESTDIR)$(LOCALEDIR)/$$l/LC_MESSAGES; \
	  $(INSTALL) -m 644 locale/$$l/LC_MESSAGES/epad.mo \
	    $(DESTDIR)$(LOCALEDIR)/$$l/LC_MESSAGES/epad.mo; \
	done
	if [ "$(INSTALL_DOCS)" = 1 ]; then \
	  $(INSTALL) -d $(DESTDIR)$(DOCDIR); \
	  $(INSTALL) -m 644 COPYING README.md $(DESTDIR)$(DOCDIR)/; \
	fi
# Refresh caches only on a real install (packages use dpkg triggers)
	if [ -z "$(DESTDIR)" ]; then \
	  if command -v update-desktop-database >/dev/null 2>&1; then \
	    update-desktop-database -q $(APPSDIR) 2>/dev/null || true; fi; \
	  if command -v gtk-update-icon-cache >/dev/null 2>&1; then \
	    gtk-update-icon-cache -q -t -f $(DATADIR)/icons/hicolor 2>/dev/null || true; fi; \
	fi

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/epad $(DESTDIR)$(MANDIR)/epad.1 \
	  $(DESTDIR)$(APPSDIR)/epad.desktop $(DESTDIR)$(ICONDIR)/epad.png
	rm -rf $(DESTDIR)$(APPDIR) $(DESTDIR)$(DOCDIR)
	for l in $(LANGS); do rm -f $(DESTDIR)$(LOCALEDIR)/$$l/LC_MESSAGES/epad.mo; done

check: all
	python3 -c 'import ast, sys; [ast.parse(open(f, encoding="utf-8").read(), f) for f in sys.argv[1:]]' \
	  epad epad_ext/*.py
	@echo "Python syntax OK"
	@if command -v desktop-file-validate >/dev/null 2>&1; then \
	  desktop-file-validate build/epad.desktop && echo "desktop file OK"; \
	else echo "desktop-file-validate not found: skipped"; fi
	@if command -v groff >/dev/null 2>&1; then \
	  groff -man -Tutf8 -ww -z epad.1 && echo "man page OK"; \
	else echo "groff not found: skipped"; fi

pot:
	xgettext --language=Python --keyword=_ --from-code=UTF-8 \
	  --package-name=ePad --package-version=$(VERSION) -o po/epad.pot epad
	xgettext --from-code=UTF-8 -j -o po/epad.pot data/epad.desktop.in

update-po: pot
	for l in $(LANGS); do \
	  msgmerge --update --backup=none po/$$l.po po/epad.pot || exit 1; \
	done

clean:
	rm -rf build locale
	find . -name __pycache__ -type d -prune -exec rm -rf {} +
