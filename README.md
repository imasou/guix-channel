# guix-channel

A [GNU Guix](https://guix.gnu.org) channel for an X11 desktop.

| Package | Description |
|---------|-------------|
| [`stream`](https://github.com/imasou/stream) | Compositor for X11 |
| [`glasses`](https://github.com/imasou/glasses) | Tiling window manager, configured in Guile Scheme |

## Usage

Add the channel to `~/.config/guix/channels.scm` and run `guix pull`:

```scheme
(cons (channel
        (name 'imasou)
        (url "https://github.com/imasou/guix-channel")
        (branch "main"))
      %default-channels)
```

The packages are then available by name, or as variables from
`(imasou packages stream)` and `(imasou packages glasses)`.

To start a session with `startx`, add this service to a Guix Home
configuration:

```scheme
(use-modules (imasou packages glasses)
             (imasou packages stream))

(service home-files-service-type
         `((".xinitrc"
            ,(mixed-text-file "xinitrc"
                              stream "/bin/stream &\n"
                              "exec " glasses "/bin/glasses\n"))))
```

The default configuration of glasses starts `wezterm` and `dmenu_run`; both
packages (`wezterm`, `dmenu`) are in Guix.

## Updating a package

Each package is pinned to a commit. In `imasou/packages/NAME.scm`, set `commit`
to the new one, increase `revision`, and set the hash to the output of this
command, run in a clean checkout of that commit:

```sh
guix hash -x --serializer=nar .
```

Then check that it builds:

```sh
guix build -L . NAME
```

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
