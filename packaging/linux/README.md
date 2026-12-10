# KFC Diagram — Linux packaging

Registers the `.kfc` file type (`application/x-kfc`) and associates it with the
KFC Diagram launcher, so double-clicking a `.kfc` file opens the editor.

`.kfc` files are plain XML diagrams (same format as draw.io/diagrams.net XML).

## Files

- `kfc-mime.xml` — shared-mime-info definition for `application/x-kfc` (`*.kfc`).
- `kfc-diagram.desktop.in` — desktop entry template (`@EXEC@`, `@ICON@` placeholders).
- `install-kfc-mime.sh` — idempotent installer.

## Install

```sh
# Per-user (no root):
./install-kfc-mime.sh --exec "/path/to/kfc-diagram %U"

# System-wide (root):
sudo ./install-kfc-mime.sh --system --exec "/path/to/kfc-diagram %U"
```

Verify:

```sh
xdg-mime query default application/x-kfc   # -> kfc-diagram.desktop
xdg-mime query filetype sample.kfc         # -> application/x-kfc
```
