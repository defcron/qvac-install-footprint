# QVAC SDK clean-install footprint

This public baseline runs an ordinary `npm ci` for `@qvac/sdk@0.25.0`
on an Ubuntu 24.04 GitHub-hosted runner with an isolated npm cache.
The Actions job summary records the exit status, retained installation
and cache sizes, and the lowest free space observed at two-second intervals.

Run `bash measure.sh` from this directory on Linux with Node.js, npm,
and enough temporary space. The script uses and removes a temporary
directory. The install uses npm's configured registry and runs its usual
lifecycle scripts, so use an isolated environment for measurement.

Host-wide free space can include concurrent changes and a brief peak can
fall between samples. This baseline does not download a model, run inference,
or establish a universal minimum storage requirement.

See the [upstream report](https://github.com/tetherto/qvac/issues/6034).
Questions can go to jeremy@jeremycarter.ca.
