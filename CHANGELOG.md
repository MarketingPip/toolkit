# Changelog

## 1.2.0

- Endpoint pool is off by default: enable per process with
  `TOOLKIT_POOL=on` or `set_pool_enabled(True)` / `setPoolEnabled(true)`.
  While off, pool refresh and rotation are no-ops.
- Pool service on/off control (`pool_control()` / `poolControl()`,
  `poolctl on|off|status`); checking runs only while turned on.
- Rotation verification runs on the pool service by default; clients
  no longer dial pool members to verify an exit.

## 1.1.0

- Persistent per-host session state across processes.
- Browser auto-install on first use when none is present.
- Wait-and-retry fetch with page-section extraction.
- Shared endpoint pool refresh and rotation.

## 1.0.0

- Initial release.
