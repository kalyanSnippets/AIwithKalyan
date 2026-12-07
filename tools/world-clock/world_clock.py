#!/usr/bin/env python3
"""Thin always-on-top world clock band (like DS Clock). Run: python world_clock.py
Right-click the band to quit. Edit CITIES below to change what is shown."""
import tkinter as tk
from datetime import datetime
from zoneinfo import ZoneInfo

# (label, IANA timezone) -- see https://en.wikipedia.org/wiki/List_of_tz_database_time_zones
CITIES = [
    ("Melbourne", "Australia/Melbourne"),
    ("India", "Asia/Kolkata"),
    ("Dubai", "Asia/Dubai"),
    ("London", "Europe/London"),
    ("New York", "America/New_York"),
    ("Los Angeles", "America/Los_Angeles"),
]
HOUR24 = False      # True for 24-hour time
SHOW_SECONDS = False
HEIGHT = 26         # band thickness in pixels
OPACITY = 0.92
BG, FG, ACCENT = "#14141a", "#f2f2f2", "#E8775F"
FONT = ("Segoe UI", 11, "bold")

root = tk.Tk()
root.overrideredirect(True)          # no title bar / borders
root.attributes("-topmost", True)    # always on top
try:
    root.attributes("-alpha", OPACITY)
except tk.TclError:
    pass
root.configure(bg=BG)
w = root.winfo_screenwidth()
root.geometry(f"{w}x{HEIGHT}+0+0")   # full width, pinned to the top

frame = tk.Frame(root, bg=BG)
frame.pack(expand=True)
labels = []
for i, (name, _) in enumerate(CITIES):
    if i:
        tk.Label(frame, text="•", bg=BG, fg="#555", font=FONT).pack(side="left", padx=10)
    tk.Label(frame, text=name, bg=BG, fg=ACCENT, font=FONT).pack(side="left")
    t = tk.Label(frame, text="", bg=BG, fg=FG, font=FONT)
    t.pack(side="left", padx=(6, 0))
    labels.append(t)

def fmt(dt):
    if HOUR24:
        return dt.strftime("%H:%M:%S" if SHOW_SECONDS else "%H:%M")
    s = dt.strftime("%I:%M:%S %p" if SHOW_SECONDS else "%I:%M %p")
    return s.lstrip("0")

def tick():
    for lbl, (_, tz) in zip(labels, CITIES):
        lbl.config(text=fmt(datetime.now(ZoneInfo(tz))))
    root.after(1000 if SHOW_SECONDS else 5000, tick)

menu = tk.Menu(root, tearoff=0)
menu.add_command(label="Quit clock", command=root.destroy)
for ev in ("<Button-2>", "<Button-3>"):
    root.bind_all(ev, lambda e: menu.tk_popup(e.x_root, e.y_root))

tick()
root.mainloop()
