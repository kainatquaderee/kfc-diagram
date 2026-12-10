# KFC Diagram

A fork of [draw.io](https://github.com/jgraph/drawio) I rebranded for KFC flow charts.

KFC = Kreative Flow Charts. It's the same editor, just with my own name on it and its own file type.

## What's different

- Files are `.kfc` instead of `.drawio`. That's the default now when you save, open or export.
- `.kfc` is plain XML, the exact same format as draw.io XML. Just a different extension, so old files still open fine.
- Renamed to **KFC Diagram** in the UI, title and About box.
- `.kfc` gets registered as a real file type on Linux, so double-clicking one opens the editor.

## Install the file type (Linux)

Per-user, no root:

```sh
./packaging/linux/install-kfc-mime.sh --exec "/path/to/kfc-diagram %U"
```

System-wide:

```sh
sudo ./packaging/linux/install-kfc-mime.sh --system --exec "/path/to/kfc-diagram %U"
```

Building the war installs it too (best effort, Unix only):

```sh
ant -f etc/build/build.xml war
```

## Build

```sh
ant -f etc/build/build.xml war      # -> build/draw.war
```

Needs a JDK, ant, and node.

## Desktop app

The AppImage is built from [drawio-desktop](https://github.com/jgraph/drawio-desktop) with this
webapp swapped in. See `packaging/` for how it's put together.

## Credits

Fork of jgraph/drawio. Same license, Apache 2.0, see `LICENSE`.
