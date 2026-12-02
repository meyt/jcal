jcal
====
<a href="https://repology.org/project/jcal/versions">
    <img src="https://repology.org/badge/vertical-allrepos/jcal.svg" alt="Packaging status" align="right">
</a>

Jalali calendar is a small and portable free software library to manipulate date and time in Jalali calendar system.
It's written in C and has absolutely zero dependencies. It works on top of any POSIX.1-2001 (and later) compatible
libc implementations. Jalali calendar provides an API similar to that of libc's timezone, date and time functions.

Jalali calendar package consists of a library namely `libjalali` and two simple and easy to use terminal tools, `jcal`
and `jdate` with functionality similar to UNIX `cal` and `date`.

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

You can run the scripts directly (no `make` required) or use the `Makefile` catalog:

```bash
# Build libjalali, jcal, and jdate
./scripts/build.sh          # or: make

# Build standalone binaries statically linked against libjalali.a
./scripts/build.sh --static # or: make static

# Run tests (installs gzip if needed, builds tests, runs icu_compare)
./scripts/test.sh           # or: make test

# Build a .deb package in dist/
./scripts/deb.sh            # or: make deb

# Install binaries, libraries, headers, and man pages
sudo make install PREFIX=/usr
```

---

This library was written and maintained by Ashkan Ghasemi, he passed away in an [accident](https://jadi.net/2017/10/ashkan-ghasemi/).
Therefore there is no way to migrate the original repository to another person, so this fork is for keep the project alive.
