# World clock band

Thin always-on-top strip at the top of your screen showing times in several cities.

```bash
python world_clock.py
```

- Needs Python 3.9+ (tkinter ships with it on Windows/macOS). On Windows also run `pip install tzdata`.
- Edit `CITIES` at the top of the file to change cities; `HOUR24`, `SHOW_SECONDS`, `HEIGHT` tune the look.
- Right-click the band to quit.
- Auto-start: Windows → put a shortcut to `pythonw world_clock.py` in `shell:startup`;
  macOS → add it under System Settings → Login Items (or a Shortcut/Automator app that runs it).
