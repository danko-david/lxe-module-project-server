---
id: TASK-4
title: Provision kx again and check the ingress of helmsdeep on ports 80 and 443
status: To Do
assignee: []
created_date: '2026-12-18 02:12'
labels:
  - kubernetes
dependencies: []
ordinal: 4000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Why: 0.3.0 replaces the Traefik of the host with the Traefik of helmsdeep inside kind and forwards TCP and UDP 23-65535 to the kind node; it was tested offline (tests/offline: the rules in a network namespace, the install role on the local machine), not on a server. Run the pipeline job kubernetes-provision for kx, then check: an ingress of the cluster answers on http://<host>:80, kubectl reaches 6443 from outside, SSH stays on 22, and an image pull from inside kind (port 443 of another machine) still works. Note: helmsdeep's ingress_http serves only port 80 (entrypoint web) and only Ingresses of the class traefik; the host Traefik served every Ingress. 443 needs an ingress with TLS.
<!-- SECTION:DESCRIPTION:END -->
