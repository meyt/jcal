jcal
====
[![release][release-badge]][release-url]


[release-badge]: https://github.com/meyt/jcal/actions/workflows/release.yml/badge.svg
[release-url]: https://github.com/meyt/jcal/actions/workflows/release.yml
[lint-badge]: https://github.com/meyt/jcal/actions/workflows/lint.yml/badge.svg
[lint-url]: https://github.com/meyt/jcal/actions/workflows/lint.yml

Jalali calendar is a small and portable free software library to manipulate
date and time in the Jalali calendar system. It is written in C and has
zero external dependencies, working on top of any POSIX.1-2001 (and later)
compatible libc implementation. It provides an API similar to libc's
timezone, date, and time functions.

The package consists of the `libjalali` library and two command-line tools,
`jcal` and `jdate`, with functionality similar to UNIX `cal` and `date`.
Both tools automatically use Persian digits and names when a Persian locale
(`LC_ALL`/`LC_TIME`/`LANG` starting with `fa`) is active.

This fork reorganizes the project into a clean layout, drops the old Python
bindings and tooling, and keeps plain C with the original algorithms plus
accuracy fixes and locale-aware output.

## Download

Prebuilt Linux binaries (`amd64`, `arm64`, `armhf`) and `.deb` packages are
available on the [GitHub Releases][latest-release] page.

[latest-release]: https://github.com/meyt/jcal/releases/latest

## Usage

### `jcal` switches in brief
- `-y` Display a calendar for the current year.
- `-p` Display Farsi names and numbers.
- `-P` Display year based on Pahlavi epoch.
- `-e` Display English names for weekdays.
- `-j` Display Julian dates (days one-based, numbered from Farvardin 1).
- `-1` Display single month output. (This is the default.)
- `-3` Display prev/current/next months output.
- `-V` Display calendar version.

See `man jcal` for more information.

### `jdate` switches in brief
- `-a` Display the last access time for a file.
- `-r` Display the last modification time for a file.
- `-d` Interpret date according to date-string instead of `now`.
- `-R` Output in RFC2822 format.
- `-u` Display Coordinated Universal Time.
- `-h` Display help.
- `-V` Display version.

See `man jdate` for more information.

## Build, Test, and Install

```bash
# Build libjalali, jcal, and jdate
make

# Build standalone binaries statically linked against libjalali.a
make static

# Run tests (installs gzip if needed, builds tests, runs test suite)
make test

# Build a .deb package in dist/
make deb

# Install binaries, libraries, headers, and man pages
sudo make install PREFIX=/usr

# Clean build artifacts
make clean
```

---

This library was written and maintained by Ashkan Ghasemi, who passed away
in an [accident](https://jadi.net/2017/10/ashkan-ghasemi/). Because there is
no way to migrate the original repository to another maintainer, this fork
exists to keep the project alive.
