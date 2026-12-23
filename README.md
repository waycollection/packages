# Way apps for Arch

One package with all four, already built: [Wayplorer](https://github.com/waycollection/Wayplorer)
(files), [Wayview](https://github.com/waycollection/Wayview) (pictures),
[Wayemail](https://github.com/waycollection/Wayemail) (Gmail) and
[Waydrop](https://github.com/waycollection/Waydrop) (send to your phone). For Wayland, on a PC of
the last ten years.

`waycollection-defaults` opens folders and pictures with them from then on, and has other apps choose
files with Wayplorer. It's about your own settings only, and `waycollection-defaults --undo` puts back
what was there before.

Wayemail needs [a Google client file of your own](https://github.com/waycollection/Wayemail#readme)
before it can sign in.

- `build.sh` builds what's in the package, from what's on GitHub.
- `waycollection-bin` is the package.
