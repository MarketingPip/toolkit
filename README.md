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
- `curl(url, options)` — perform an HTTP request and return the response.
- `status()` — return library status and version information.
- `browser_launch_options()` / `browserLaunchOptions()` — return an options
  object to pass to a browser launcher.
- `user_agent()` / `userAgent()` — return the user agent string in use.
- `close()` — release library resources. Also happens automatically at
  process exit.
