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
reported address to set up the first account. Fresh installs prefer loopback
ports 38271 for Web and 38281 for Canvas. The helper finds alternatives if
needed and remembers working ports. In Morph.app, **Start Web** loads saved
keys for the Web config before starting FastCGI. Hover over or click the
status symbol for ports, **View Log** and **Stop Web**. **Updates…** checks
both Homebrew packages. Local builds remain separate.
The package includes the FastCGI backend, Web assets and Canvas relay. Use
`morph-web stop` before upgrades, then `morph-web start`. The raw
`morph-fastcgi` executable requires a FastCGI gateway.

Configuration and data live in `~/.morph/web`. When an existing
`~/.morph/web/service` controller is present, `morph-web` delegates to it.
See the [Web manual](https://github.com/oxUnd/morph/blob/dec4fa7711e0c7702c2ecbb179813b722d88ebd6/docs/morph-fastcgi.txt)
for service settings, ports and logs.

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
