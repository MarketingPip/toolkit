# toolkit

A small HTTP fetch library for Python, JavaScript, and Rust.

## Install

Install the package for your language from the release artifacts, then import
it in your application. From an unpacked release directory:

```bash
./install.sh
./proof.sh
```

## Usage

```python
import toolkit

response = toolkit.fetch("https://example.com/")
print(response.status)
```

```js
const toolkit = require('toolkit');

const response = await toolkit.fetch('https://example.com/');
console.log(response.status);
```

```rust
let tk = toolkit::Toolkit::start()?;
println!("{}", tk.status()?);
```

## API

- `fetch(url, options)` — perform an HTTP request and return the response.
  Pass `section` (for example `"#main"` or `"title"`) to also return that
  part of the page as `response.section`.
- `fetch_wait(url, options)` / `fetchWait(url, options)` — like `fetch`,
  waiting and retrying until the page is ready or the timeout passes.
- `extract_section(html, section)` / `extractSection(html, section)` —
  return the matching part of an HTML document.
- `ensure_browser()` / `ensureBrowser()` — return a browser executable
  path, installing a suitable build on first use if none is present.
- `refresh_pool()` / `refreshPool()` — refresh the endpoint pool.
  The pool auto-starts lazily on first use and refreshes in the
  background; `ensure_pool()` / `ensurePool()` starts it explicitly,
  `rotate_exit()` / `rotateExit()` rotates the exit.
  `TOOLKIT_POOL=off` disables it.
- `curl(url, options)` — perform an HTTP request and return the response.
- `status()` — return library status and version information.
- `browser_launch_options()` / `browserLaunchOptions()` — return an options
  object to pass to a browser launcher.
- `user_agent()` / `userAgent()` — return the user agent string in use.
- `close()` — release library resources. Also happens automatically at
  process exit.
