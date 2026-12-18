---
id: TASK-3
title: Install instructions on a proxmox server are untested
status: To Do
assignee: []
created_date: '2026-12-18 02:12'
labels:
  - install
dependencies: []
ordinal: 3000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Why: provision_proxmox runs playbook-install.yml when INSTALL_SRC is set, over SSH as root with the password of hosts.yml. That password is the one the systemd image sets (docker/ssh-systemd-target); whether the proxmox image (rtedpro/proxmox) accepts it, and has python3 for ansible, was not checked. Try it once with INSTALL_SRC='echo ok' on a proxmox server and fix hosts.yml or the image settings if it is refused.
<!-- SECTION:DESCRIPTION:END -->
