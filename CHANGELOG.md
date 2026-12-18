# Changelog

Versions before `1.0.0` are prototypes. Versions up to `0.2.0` were reconstructed from the git
history and are not tagged.

0.3.0:
	Kubernetes servers get their ingress from helmsdeep instead of a Traefik of their own.
	- Kubernetes servers no longer run Traefik on the host. Every TCP and UDP port from 23 up (the API on 6443, 80 and 443, the NodePorts) is forwarded to the same port of the kind node, port 22 stays the server's SSH; before, only 6443 and 30000-32767 were. Only connections to the server's own addresses are forwarded, so the containers on it still reach other machines on any port.
	- INSTALL_SRC: install instructions, shell code evaluated as root on the server at the end of provision, on every type of server. On kubernetes they run with hammerhand of helmsdeep on the PATH and K8S_CLUSTER set to the kind cluster; the default there installs the Traefik of helmsdeep (hammerhand u ingress/traefik ingress_http). On systemd, docker and proxmox the default is nothing. The new command install runs them alone.
	- Kubernetes servers get helmsdeep (HELMSDEEP_REPO, HELMSDEEP_VERSION, default master of the public repository) in /opt/helmsdeep and helm (HELM_VERSION, default 3.15.2).
	- The image registry in the namespace kube-registry (NodePort 30100) is no longer installed; helmsdeep has one: INSTALL_SRC='hammerhand u ingress/traefik ingress_http; hammerhand u service/registry deploy_registry'.
	- The networking script moved from /storage/ingress to /usr/local/sbin/kind-networking; /storage/ingress is no longer used.
	- run_tests: offline tests of the networking (in a network namespace of their own), of the install instructions and of the playbooks.
	- A changelog, and open work as Backlog.md tickets in backlog/ (the TODO of the README is one now).
	- The INSTALL_SRC field of the pipeline form explains with an example how to install Traefik and the registry with hammerhand.
	- Fix: the install instructions failed on kubernetes with "envsubst: command not found": the server now gets every runtime requirement of helmsdeep (bash, grep, envsubst of gettext-base, openssl, beside kubectl and helm).
	- Fix: run_tests failed in the pipeline with "Permission denied": tests/offline was not executable in git.

0.2.0:
	Project networks, delegated DNS, GitLab runners and service discovery.
	- PROJECT_NETWORK_ROUTE and PROJECT_NETWORK_SIZE: a routed network for the machines inside a project server.
	- PROJECT_DNS_MODE delegated: the DNS of the server's names is forwarded to the server (for routed networks); static resolves them to the server.
	- GITLAB_RUNNER_TOKEN registers a GitLab runner on a docker based server, only when it is set.
	- SERVICE_DISCOVERY_PORT installs a service listing page on a docker based server.
	- Fixes: the zone file is updated atomically and reloaded, the storage of the server is on ECORP_HOST_STORAGE_ROOT, the runner resolves names, the build image is the public one.

0.1.0:
	Project servers as containers of the ecorp infrastructure.
	- create, provision and destroy a server of PROJECT_TYPE proxmox, systemd, docker or kubernetes, from the pipeline (create, provision and destroy jobs per type).
	- Provisioning with ansible waits until the server's name resolves.
	- Kubernetes servers run kind, with kubectl, Traefik on the host in front of it, an image registry, and the API (6443) and NodePorts forwarded to the kind node.
