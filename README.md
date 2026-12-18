# Project server

Creates a project server target, which is basically a docker container acting as
a stangalone server, depending on the type, it can be a:
- proxmox: A proxmox virtualisation platform you can run emulated virtual machines
- systemd: A standalone server you can customize trough ssh(+ansible)
- docker: Like systemd + docker preinstalled
- kibernetes: like docker but with kind (kuberrnetes in docker) installed, and helmsdeep to
  install into it (see below)

If you deploy into the ecorp infrastructure you can deepen the complexity of
your infrasturcure, you can route subnets there and use DNS names inside these
networks.

## Commands

`./project-server` is the helper script; `./project-server help` lists its commands. The pipeline
(`.gitlab-ci.yml`) runs the same commands, with the settings as its variables.

| Command | What it does |
| --- | --- |
| `create` | Creates the server of `PROJECT_TYPE` as a container on this host, then provisions it. |
| `provision` | Provisions an existing server (ansible, `playbook-<type>.yml`), ending with its install instructions. |
| `install` | Runs only the install instructions (`INSTALL_SRC`) on the server again. |
| `destroy` | Stops and removes the server and its storage. |
| `run_tests` | The offline tests (`tests/offline`): no server, no network. The networking tests need `iptables` and a network namespace for an unprivileged user (`unshare -rn`), and are skipped where that is missing; the ansible tests need `ansible-playbook`. |

## Settings

`PROJECT_SERVER_NAME`, `PROJECT_TYPE`, `PROJECT_DNS_MODE`, `PROJECT_NETWORK_ROUTE`,
`PROJECT_NETWORK_SIZE`, `GITLAB_RUNNER_TOKEN` and `SERVICE_DISCOVERY_PORT` are described in the
variables of `.gitlab-ci.yml`; the `ECORP_*` ones come from the ecorp infrastructure. Their defaults
and those below are in one place at the top of the helper script.

| Variable | Default | Meaning |
| --- | --- | --- |
| `INSTALL_SRC` | kubernetes: `hammerhand u ingress/traefik ingress_http`; other types: none | Install instructions: shell code (bash) evaluated as root on the server, in `/root`, at the end of provision; a failing command fails the provision. On kubernetes it runs with `hammerhand` of helmsdeep on the `PATH` and `K8S_CLUSTER` set to the kind cluster, so it can install any unit of helmsdeep, for example also `hammerhand u service/registry deploy_registry`. Give `:` to install nothing on kubernetes. |
| `HELMSDEEP_REPO` | `https://github.com/danko-david/helmsdeep.git` | Where a kubernetes server gets helmsdeep (into `/opt/helmsdeep`). |
| `HELMSDEEP_VERSION` | `master` | The branch or tag of helmsdeep. |
| `HELM_VERSION` | `3.15.2` | The helm a kubernetes server gets for helmsdeep. |

## Kubernetes servers

The server runs one kind cluster named after it. It has no ingress of its own: every TCP and UDP
port of the server from 23 up (the API on 6443, 80 and 443, the NodePorts 30000-32767) is forwarded
to the same port of the kind node, port 22 stays the server's SSH. Only connections to the server's
own addresses are forwarded, so the containers on it still reach other machines on any port.
`/usr/local/sbin/kind-networking` sets this up (iptables) and the route of the pod network, and cron
runs it every minute, so it follows the node to a new address.

The ingress is installed into the cluster by the install instructions; the default deploys the
Traefik of helmsdeep, which listens on port 80 of the node and so answers on the server's address.

## Directories

| Path | Contents |
| --- | --- |
| `roles/` | Ansible roles: `common`, `docker_common`, `kind` (kind, its networking, helmsdeep and helm), `install` (runs `INSTALL_SRC`). |
| `playbook-*.yml` | One playbook per server type; `playbook-install.yml` runs the install instructions alone. |
| `docker/` | The image of the systemd, docker and kubernetes servers. |
| `tests/offline` | The offline tests. |
| `backlog/` | Open work as [Backlog.md](https://github.com/MrLesk/Backlog.md) tickets (`backlog task list`). |
