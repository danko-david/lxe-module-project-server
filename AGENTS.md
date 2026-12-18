# Agent instructions for project-server

Written by Claude on 2026-12-18 when the repository was taken under the global policy. Proposal,
pending David's review.

- The global policy in `~/.claude/CLAUDE.md` applies. `./project-server` is the helper script, its
  RH template blocks stay as they are. `./project-server run_tests` runs the offline tests.
- The servers are changed only by the pipeline (`provision` jobs), never by running ansible against
  them from a shell.
- What a server runs inside kind is installed through `INSTALL_SRC` with helmsdeep, not with files
  of this repository: a deployment that is useful elsewhere goes into helmsdeep as a unit.
- The repository is published on GitHub: no internal host names, addresses or credentials beyond
  the test defaults that are already here.
