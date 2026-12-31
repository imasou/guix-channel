# guix-channel

A [GNU Guix](https://guix.gnu.org) channel for an X11 desktop, with
some Linux kernels.

| Package | Description |
|---------|-------------|
| [`stream`](https://github.com/imasou/stream) | Compositor for X11 |
| [`glasses`](https://github.com/imasou/glasses) | Tiling window manager, configured in Guile Scheme |
| [`12to11`](https://github.com/fish4terrisa-MSDSM/12to11) | Runs Wayland programs on an X server |
| [`linux-cachyos`](https://github.com/CachyOS/linux-cachyos) | Long-term support kernel tuned for responsive desktops |
| [`linux-hardened`](https://github.com/anthraxx/linux-hardened) | Long-term support kernel with more protection against attacks |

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

Most programs run on X11 directly. For one that needs Wayland, start `12to11`
after the window manager and the compositor, then run the program on its socket:

```sh
12to11 -socket 12to11-0 &
env WAYLAND_DISPLAY=12to11-0 PROGRAM
```

Always set `-socket`. Without it, `12to11` takes the default Wayland socket, and
programs that would run on X11 may use it instead.

To use one of the kernels, set it in the `operating-system` declaration:

```scheme
(use-modules (imasou packages linux))

(operating-system
  (kernel linux-cachyos)                ;or linux-hardened
  ;; ...
  )
```

There are no prebuilt packages of them, so your computer compiles them, which
takes hours. They run on every x86-64 processor. They can load nonfree firmware,
but this channel does not have any. With `linux-hardened`, only root can create
user namespaces, unless the `sysctl` `kernel.unprivileged_userns_clone` is 1.

## Updating a package

`stream`, `glasses` and `12to11` are pinned to a commit. In `imasou/packages/NAME.scm`, set `commit`
to the new one, increase `revision`, and set the hash to the output of this
command, run in a clean checkout of that commit:

```sh
guix hash -x --serializer=nar .
```

Then check that it builds:

```sh
guix build -L . NAME
```

The kernels are pinned to a release. In `imasou/packages/linux.scm`, set `version`
and `revision`, and set the hashes to the output of `guix download URL`. Both
must stay in the series of `base-kernel`, whose configuration they use. A build
stops early if the new version does not accept a setting.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
