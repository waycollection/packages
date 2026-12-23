# Way apps for Arch

One package with all five, already built: [Wayplorer](https://github.com/waycollection/Wayplorer)
(files), [Wayview](https://github.com/waycollection/Wayview) (pictures),
[Wayplayer](https://github.com/waycollection/Wayplayer) (videos),
[Wayemail](https://github.com/waycollection/Wayemail) (Gmail) and
[Waydrop](https://github.com/waycollection/Waydrop) (send to your phone). For Wayland, on a PC of
the last ten years.

```sh
curl -fL -o /tmp/way.pkg.tar.zst https://github.com/waycollection/packages/releases/download/v2026.12.23.1/waycollection-bin-2026.12.23.1-1-x86_64.pkg.tar.zst && sudo pacman -U /tmp/way.pkg.tar.zst && waycollection-defaults
```

`waycollection-defaults` opens folders, pictures and videos with them from then on, and has other apps choose
files with Wayplorer. It's about your own settings only, and `waycollection-defaults --undo` puts back
what was there before.

Wayemail needs [a Google client file of your own](https://github.com/waycollection/Wayemail#readme)
before it can sign in.

- `build.sh` builds what's in the package, from what's on GitHub.
- `waycollection-bin` is the package.
