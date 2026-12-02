PREFIX  ?= /usr/local
DESTDIR ?=

.PHONY: all static strip test test-deps check deb install clean help

all:
	./scripts/build.sh

static:
	./scripts/build.sh --static

strip:
	./scripts/build.sh --strip

test-deps:
	./scripts/test.sh --deps-only

test:
	./scripts/test.sh

check: test

deb:
	./scripts/deb.sh

install: all
	install -d $(DESTDIR)$(PREFIX)/bin
	install -m 0755 build/bin/jcal build/bin/jdate $(DESTDIR)$(PREFIX)/bin/
	install -d $(DESTDIR)$(PREFIX)/lib
	install -m 0644 build/lib/libjalali.a $(DESTDIR)$(PREFIX)/lib/
	install -m 0755 build/lib/libjalali.so.0.0.5 $(DESTDIR)$(PREFIX)/lib/
	ln -sf libjalali.so.0.0.5 $(DESTDIR)$(PREFIX)/lib/libjalali.so.0
	ln -sf libjalali.so.0 $(DESTDIR)$(PREFIX)/lib/libjalali.so
	install -d $(DESTDIR)$(PREFIX)/include/jalali
	install -m 0644 libjalali/jalali.h libjalali/jtime.h libjalali/jconfig.h $(DESTDIR)$(PREFIX)/include/jalali/
	install -d $(DESTDIR)$(PREFIX)/share/man/man1 $(DESTDIR)$(PREFIX)/share/man/man3
	install -m 0644 man/*.1 $(DESTDIR)$(PREFIX)/share/man/man1/
	install -m 0644 man/*.3 $(DESTDIR)$(PREFIX)/share/man/man3/

clean:
	./scripts/build.sh --clean
	rm -rf dist

help:
	@echo "Targets:"
	@echo "  all        Build libjalali, jcal, and jdate (./scripts/build.sh)"
	@echo "  static     Build jcal and jdate statically linked against libjalali.a"
	@echo "  strip      Build and strip binaries and shared library"
	@echo "  test-deps  Install test dependencies such as gzip"
	@echo "  test       Build tests and run icu_compare (./scripts/test.sh)"
	@echo "  deb        Build Debian package into dist/ (./scripts/deb.sh)"
	@echo "  install    Install binaries, libraries, headers, and man pages"
	@echo "  clean      Remove build/ and dist/"
