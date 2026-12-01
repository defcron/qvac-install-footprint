# QVAC SDK clean-install footprint

This public baseline runs an ordinary `npm ci` for `@qvac/sdk@0.25.0`
on Ubuntu 24.04 x64 and macOS 15 arm64 GitHub-hosted runners with isolated npm caches.
The Actions job summary records the exit status, retained installation
and cache sizes, and the lowest free space observed at two-second intervals.

Both jobs in the [comparison run](https://github.com/defcron/qvac-install-footprint/actions/runs/46546596615) succeeded with Node 24.16.0, npm 11.13.0, and the same lockfile.

| Runner | `node_modules` retained | npm cache retained | Largest sampled free-space drop |
| --- | ---: | ---: | ---: |
| [Ubuntu 24.04 x64](https://github.com/defcron/qvac-install-footprint/actions/runs/46546596615/job/142298848544) | 1,982,384 KiB | 896,964 KiB | 2,881,464 KiB |
| [macOS 15 arm64](https://github.com/defcron/qvac-install-footprint/actions/runs/46546596615/job/142298849019) | 1,439,396 KiB | 617,476 KiB | 2,065,916 KiB |

Run `bash measure.sh` from this directory on Linux or macOS with Node.js, npm,
and enough temporary space. The script uses and removes a temporary
directory. The install uses npm's configured registry and runs its usual
lifecycle scripts, so use an isolated environment for measurement.

Host-wide free space can include concurrent changes and a brief peak can
fall between samples. This baseline does not download a model, run inference,
or establish a universal minimum storage requirement.

See the [upstream report](https://github.com/tetherto/qvac/issues/6034).
Questions can go to jeremy@jeremycarter.ca.
