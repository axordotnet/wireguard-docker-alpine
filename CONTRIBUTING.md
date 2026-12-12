# Contributing

Open a focused pull request against main. Describe the behavior changed and
how it was tested. Never commit WireGuard configurations, private keys or tokens.
Repository code is MIT licensed; bundled dependencies retain their own licenses.

On a disposable Linux host with Docker and a free 172.30.90.0/24 subnet:

~~~sh
sh -n entrypoint.sh healthcheck.sh
bash -n wg-quick-mode.sh tests/tunnel.sh
shellcheck entrypoint.sh healthcheck.sh tests/tunnel.sh
shellcheck --shell=bash --exclude=SC2034,SC2154,SC2317 wg-quick-mode.sh
docker compose config --quiet
docker build --pull --no-cache -t wireguard-test .
bash tests/tunnel.sh wireguard-test kernel
bash tests/tunnel.sh wireguard-test userspace
~~~

CI tests a bidirectional tunnel, graceful shutdown and failure cases with the
hardened runtime options. Keep existing configurations and the wg-proxy interface
compatible. Platform-specific compatibility should also be tested on the relevant target environment.

Review Dependabot PRs and merge only after checks succeed. Major Alpine or Action
updates require review of upstream release notes. No automatic merging is enabled.
For releases follow [the maintenance procedure](docs/maintenance.md): bump VERSION,
add release notes and squash-merge a PR titled release: vX.Y.Z. The pipeline
creates the tag and GitHub release; never reuse a version.
