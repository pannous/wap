# Cloud landing suite: land-cloud-module-types-1 — hello FAILED, no verdict

UNFINISHED: no verdict (hello failed, the areas were not run)

## Setup warnings
none

- Branch: land-cloud-module-types-1, 0be8e847a, "chore: cloud run of module-types on main"
- First parent: 4fce1586b; main: 0deb4518c
- Areas asked: module_types use_page primitive_page types_own library_names_wanted modules rules typed_rules markup native cli
- Areas run: none
- Toolchain setup: 26 s. Native wap build / compiler pack: not reached.

Failing command: test/wap/run.sh --wait hello. Error lines:
```
wap1: lib/version.wap line 9:1: semver.wap line 9 and version.wap line 9 both define text(Version): rename one: class Version { written: text }
```
