---
id: TASK-2
title: Pin helmsdeep on kubernetes servers to a released tag
status: To Do
assignee: []
created_date: '2026-12-18 02:12'
labels:
  - helmsdeep
dependencies: []
ordinal: 2000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Why: a kubernetes server gets helmsdeep from HELMSDEEP_REPO at HELMSDEEP_VERSION, default master, because helmsdeep has no release tag yet (0.6.0 is untagged). Every provision can therefore get a different helmsdeep. When helmsdeep tags a release, make that tag the default of HELMSDEEP_VERSION and move it with each update, with a changelog line.
<!-- SECTION:DESCRIPTION:END -->
