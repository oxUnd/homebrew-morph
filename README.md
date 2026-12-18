# OxUnd Morph

## How do I install these formulae?

`brew install oxund/morph/<formula>`

Or `brew tap oxund/morph` and then `brew install <formula>`.

Or, in a `brew bundle` `Brewfile`:

```ruby
tap "oxund/morph"
brew "<formula>"
```

## Standalone Web console on macOS

Install the Web service independently of the `morph` CLI. Both packages can
be installed at the same time.

```sh
brew tap oxund/morph
brew trust --formula oxund/morph/morph-fastcgi
brew install oxund/morph/morph-fastcgi
morph-web start
morph-web status
```

Skip the trust command on older Homebrew releases without it. Open the
reported address (default `http://127.0.0.1:8080`) to set up the first account.
The package includes the FastCGI backend, Web assets and Canvas relay. Use
`morph-web stop` before upgrades, then `morph-web start`. The raw
`morph-fastcgi` executable requires a FastCGI gateway.

Configuration and data live in `~/.morph/web`. When an existing
`~/.morph/web/service` controller is present, `morph-web` delegates to it.
See the [Web manual](https://github.com/oxUnd/morph/blob/fdb4b7dc9f73abebc5f823990901e07efdd76332/docs/morph-fastcgi.txt)
for service settings, ports and logs.

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
