# DockWM documentation

This directory follows the organization of `apps-gorm/Documentation`, with
a user manual, developer architecture notes, installation instructions, and
a GNUstep Make documentation target.

- [DockWM manual](DockWM.texi): usage, preferences, and troubleshooting.
- [Installation](INSTALL): dependencies, building, and running.
- [Architecture](Architecture.md): components and application lifecycle.
- [Testing](Testing.md): regression checks and their requirements.
- [News](NEWS): where to find the development history.
- [Man page](DockWM.1): a short command reference; view with
  `man -l Documentation/DockWM.1` from the repository root.

## Building the manual

With GNUstep Make and Texinfo available, run from the repository root:

```sh
make -C Documentation
```

GNUstep's documentation rules generate Info, HTML, and PDF output. PDF also
requires a TeX installation supporting Texinfo. These rules may ignore
converter failures, so check the output before installing it.

To generate just Info and HTML, with converter errors reported directly:

```sh
cd Documentation
makeinfo --output=DockWM.info DockWM.texi
makeinfo --html --output=DockWM DockWM.texi
```

Read the results with `info -f DockWM.info` or open `DockWM/index.html` in a
browser. Generated files are ignored by Git. The application build does not
require documentation tools.

`make -C Documentation install` installs generated manuals using GNUstep's
configured documentation paths. The man page remains available in this
directory for local viewing or packaging.

## Maintenance

Edit `DockWM.texi` for manual changes and `INSTALL` for build instructions.
Keep descriptions aligned with the implementation and existing regression
tests. Record development history in the root `CHANGELOG.md`; do not invent
release numbers. Documentation is distributed under the project's GPLv3 or
later license; see [LICENSE](../LICENSE).
