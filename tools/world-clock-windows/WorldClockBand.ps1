# World Clock Band - thin always-on-top strip at the top of the screen (like DS Clock).
# Reserves the strip like the taskbar does, so maximised windows sit below it.
$ErrorActionPreference = 'Stop'
$cfg = Join-Path $PSScriptRoot 'cities.txt'
$launcher = Join-Path $PSScriptRoot 'Start World Clock.bat'

Add-Type -ReferencedAssemblies 'System.Windows.Forms','System.Drawing' -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Forms;

public class ClockBar : Form
{
    [StructLayout(LayoutKind.Sequential)]
    struct RECT { public int left, top, right, bottom; }
    [StructLayout(LayoutKind.Sequential)]
    struct APPBARDATA { public int cbSize; public IntPtr hWnd; public int uCallbackMessage; public int uEdge; public RECT rc; public IntPtr lParam; }
    [DllImport("shell32.dll")] static extern UIntPtr SHAppBarMessage(int msg, ref APPBARDATA d);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern int RegisterWindowMessage(string s);

    // region, city, Windows time zone id
    static readonly string[][] DB = new string[][] {
        new[]{"Australia & NZ","Melbourne","AUS Eastern Standard Time"}, new[]{"Australia & NZ","Sydney","AUS Eastern Standard Time"},
        new[]{"Australia & NZ","Canberra","AUS Eastern Standard Time"}, new[]{"Australia & NZ","Brisbane","E. Australia Standard Time"},
        new[]{"Australia & NZ","Adelaide","Cen. Australia Standard Time"}, new[]{"Australia & NZ","Darwin","AUS Central Standard Time"},
        new[]{"Australia & NZ","Perth","W. Australia Standard Time"}, new[]{"Australia & NZ","Auckland","New Zealand Standard Time"},
        new[]{"Asia","India","India Standard Time"}, new[]{"Asia","Hyderabad","India Standard Time"}, new[]{"Asia","Mumbai","India Standard Time"},
        new[]{"Asia","Delhi","India Standard Time"}, new[]{"Asia","Bangalore","India Standard Time"}, new[]{"Asia","Chennai","India Standard Time"},
        new[]{"Asia","Karachi","Pakistan Standard Time"}, new[]{"Asia","Dhaka","Bangladesh Standard Time"}, new[]{"Asia","Colombo","Sri Lanka Standard Time"},
        new[]{"Asia","Kathmandu","Nepal Standard Time"}, new[]{"Asia","Bangkok","SE Asia Standard Time"}, new[]{"Asia","Jakarta","SE Asia Standard Time"},
        new[]{"Asia","Singapore","Singapore Standard Time"}, new[]{"Asia","Kuala Lumpur","Singapore Standard Time"}, new[]{"Asia","Manila","Singapore Standard Time"},
        new[]{"Asia","Hong Kong","China Standard Time"}, new[]{"Asia","Shanghai","China Standard Time"}, new[]{"Asia","Beijing","China Standard Time"},
        new[]{"Asia","Taipei","Taipei Standard Time"}, new[]{"Asia","Tokyo","Tokyo Standard Time"}, new[]{"Asia","Seoul","Korea Standard Time"},
        new[]{"Middle East & Africa","Dubai","Arabian Standard Time"}, new[]{"Middle East & Africa","Abu Dhabi","Arabian Standard Time"},
        new[]{"Middle East & Africa","Riyadh","Arab Standard Time"}, new[]{"Middle East & Africa","Doha","Arab Standard Time"},
        new[]{"Middle East & Africa","Tel Aviv","Israel Standard Time"}, new[]{"Middle East & Africa","Istanbul","Turkey Standard Time"},
        new[]{"Middle East & Africa","Cairo","Egypt Standard Time"}, new[]{"Middle East & Africa","Lagos","W. Central Africa Standard Time"},
        new[]{"Middle East & Africa","Nairobi","E. Africa Standard Time"}, new[]{"Middle East & Africa","Johannesburg","South Africa Standard Time"},
        new[]{"Europe","London","GMT Standard Time"}, new[]{"Europe","Dublin","GMT Standard Time"}, new[]{"Europe","Lisbon","GMT Standard Time"},
        new[]{"Europe","Paris","Romance Standard Time"}, new[]{"Europe","Madrid","Romance Standard Time"}, new[]{"Europe","Berlin","W. Europe Standard Time"},
        new[]{"Europe","Amsterdam","W. Europe Standard Time"}, new[]{"Europe","Rome","W. Europe Standard Time"}, new[]{"Europe","Zurich","W. Europe Standard Time"},
        new[]{"Europe","Stockholm","W. Europe Standard Time"}, new[]{"Europe","Warsaw","Central European Standard Time"}, new[]{"Europe","Athens","GTB Standard Time"},
        new[]{"Europe","Kyiv","FLE Standard Time"}, new[]{"Europe","Moscow","Russian Standard Time"},
        new[]{"Americas","New York","Eastern Standard Time"}, new[]{"Americas","Toronto","Eastern Standard Time"}, new[]{"Americas","Chicago","Central Standard Time"},
        new[]{"Americas","Dallas","Central Standard Time"}, new[]{"Americas","Denver","Mountain Standard Time"}, new[]{"Americas","Phoenix","US Mountain Standard Time"},
        new[]{"Americas","Los Angeles","Pacific Standard Time"}, new[]{"Americas","San Francisco","Pacific Standard Time"}, new[]{"Americas","Vancouver","Pacific Standard Time"},
        new[]{"Americas","Anchorage","Alaskan Standard Time"}, new[]{"Americas","Honolulu","Hawaiian Standard Time"}, new[]{"Americas","Mexico City","Central Standard Time (Mexico)"},
        new[]{"Americas","Bogota","SA Pacific Standard Time"}, new[]{"Americas","Santiago","Pacific SA Standard Time"}, new[]{"Americas","Sao Paulo","E. South America Standard Time"},
        new[]{"Americas","Buenos Aires","Argentina Standard Time"}
    };

    class City { public string Name; public TimeZoneInfo Tz; }

    List<string> entries = new List<string>();
    List<City> cities = new List<City>();
    List<ToolStripMenuItem> checkItems = new List<ToolStripMenuItem>();
    bool h24 = false, secs = false;
    int barH = 28, cb;
    bool registered = false;
    string cfgPath, launcherPath;
    Font font;
    System.Windows.Forms.Timer timer = new System.Windows.Forms.Timer();
    ContextMenuStrip menu = new ContextMenuStrip();
    ToolStripMenuItem startup, mi24, miSecs;

    string StartupFile { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Startup), "WorldClockBand.cmd"); } }

    public static void Run(string cfgPath, string launcherPath)
    {
        bool created;
        Mutex m = new Mutex(true, "WorldClockBand_SingleInstance", out created);
        if (!created) return;
        SetProcessDPIAware();
        Application.EnableVisualStyles();
        Application.Run(new ClockBar(cfgPath, launcherPath));
        GC.KeepAlive(m);
    }

    ClockBar(string cfgPath, string launcherPath)
    {
        this.cfgPath = cfgPath; this.launcherPath = launcherPath;
        LoadConfig();
        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        TopMost = true;
        StartPosition = FormStartPosition.Manual;
        BackColor = Color.FromArgb(20, 20, 26);
        DoubleBuffered = true;
        font = new Font("Segoe UI Semibold", 10.5f);
        barH = Math.Max(24, TextRenderer.MeasureText("Ag", font).Height + 8);
        Height = barH;
        BuildMenu();
        timer.Interval = 1000;
        timer.Tick += delegate { Invalidate(); };
        timer.Start();
    }

    void BuildMenu()
    {
        ToolStripMenuItem auto = new ToolStripMenuItem("My location (auto)");
        auto.Tag = "auto"; auto.Click += ToggleCity; checkItems.Add(auto);
        menu.Items.Add(auto);
        ToolStripMenuItem add = new ToolStripMenuItem("Cities");
        Dictionary<string, ToolStripMenuItem> regions = new Dictionary<string, ToolStripMenuItem>();
        foreach (string[] r in DB)
        {
            if (!regions.ContainsKey(r[0])) { regions[r[0]] = new ToolStripMenuItem(r[0]); add.DropDownItems.Add(regions[r[0]]); }
            ToolStripMenuItem it = new ToolStripMenuItem(r[1]);
            it.Tag = r[1]; it.Click += ToggleCity; checkItems.Add(it);
            regions[r[0]].DropDownItems.Add(it);
        }
        menu.Items.Add(add);
        menu.Items.Add(new ToolStripSeparator());
        mi24 = new ToolStripMenuItem("24-hour time"); mi24.Click += delegate { h24 = !h24; SaveConfig(); Invalidate(); };
        miSecs = new ToolStripMenuItem("Show seconds"); miSecs.Click += delegate { secs = !secs; SaveConfig(); Invalidate(); };
        startup = new ToolStripMenuItem("Start with Windows"); startup.Click += delegate { ToggleStartup(); };
        ToolStripMenuItem quit = new ToolStripMenuItem("Quit"); quit.Click += delegate { Close(); };
        menu.Items.AddRange(new ToolStripItem[] { mi24, miSecs, startup, new ToolStripSeparator(), quit });
        menu.Opening += delegate
        {
            foreach (ToolStripMenuItem it in checkItems) it.Checked = entries.Exists(delegate(string s) { return string.Equals(s, (string)it.Tag, StringComparison.OrdinalIgnoreCase); });
            mi24.Checked = h24; miSecs.Checked = secs; startup.Checked = File.Exists(StartupFile);
        };
        ContextMenuStrip = menu;
    }

    void ToggleCity(object sender, EventArgs e)
    {
        string name = (string)((ToolStripMenuItem)sender).Tag;
        int i = entries.FindIndex(delegate(string s) { return string.Equals(s, name, StringComparison.OrdinalIgnoreCase); });
        if (i >= 0) entries.RemoveAt(i); else entries.Add(name);
        SaveConfig(); Rebuild(); Invalidate();
    }

    void LoadConfig()
    {
        entries.Clear(); h24 = false; secs = false;
        if (File.Exists(cfgPath))
        {
            foreach (string raw in File.ReadAllLines(cfgPath))
            {
                string line = raw.Trim();
                if (line.Length == 0 || line.StartsWith("#")) continue;
                if (line.StartsWith("24h=", StringComparison.OrdinalIgnoreCase)) { h24 = line.Substring(4).Trim().ToLower() == "true"; continue; }
                if (line.StartsWith("seconds=", StringComparison.OrdinalIgnoreCase)) { secs = line.Substring(8).Trim().ToLower() == "true"; continue; }
                entries.Add(line);
            }
        }
        else { entries.AddRange(new string[] { "auto", "India", "Dubai", "London", "New York", "Los Angeles" }); SaveConfig(); }
        Rebuild();
    }

    void SaveConfig()
    {
        try
        {
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("# Managed by the right-click menu. You can also edit by hand: one city per line,");
            sb.AppendLine("# 'auto' = this PC's own time zone. Time zones are looked up automatically from the city name.");
            sb.AppendLine("24h=" + (h24 ? "true" : "false"));
            sb.AppendLine("seconds=" + (secs ? "true" : "false"));
            foreach (string s in entries) sb.AppendLine(s);
            File.WriteAllText(cfgPath, sb.ToString());
        }
        catch (Exception) { }
    }

    void Rebuild()
    {
        cities.Clear();
        foreach (string e in entries)
        {
            City c = new City();
            if (string.Equals(e, "auto", StringComparison.OrdinalIgnoreCase)) { c.Name = "Local"; c.Tz = TimeZoneInfo.Local; }
            else
            {
                string id = e; c.Name = e;
                int comma = e.IndexOf(',');
                if (comma >= 0) { c.Name = e.Substring(0, comma).Trim(); id = e.Substring(comma + 1).Trim(); }
                foreach (string[] r in DB) if (string.Equals(r[1], id, StringComparison.OrdinalIgnoreCase)) { id = r[2]; break; }
                try { c.Tz = TimeZoneInfo.FindSystemTimeZoneById(id); } catch (Exception) { c.Tz = null; }
            }
            cities.Add(c);
        }
    }

    void ToggleStartup()
    {
        if (File.Exists(StartupFile)) { File.Delete(StartupFile); return; }
        File.WriteAllText(StartupFile, "@echo off\r\ncall \"" + launcherPath + "\"\r\n");
    }

    protected override CreateParams CreateParams
    {
        get { CreateParams p = base.CreateParams; p.ExStyle |= 0x80; return p; } // tool window: hidden from Alt+Tab
    }

    protected override void OnLoad(EventArgs e)
    {
        base.OnLoad(e);
        cb = RegisterWindowMessage("WorldClockBandMsg");
        APPBARDATA d = NewData();
        d.uCallbackMessage = cb;
        SHAppBarMessage(0, ref d); // ABM_NEW
        registered = true;
        Reposition();
    }

    APPBARDATA NewData()
    {
        APPBARDATA d = new APPBARDATA();
        d.cbSize = Marshal.SizeOf(typeof(APPBARDATA));
        d.hWnd = Handle;
        d.uEdge = 1; // ABE_TOP
        return d;
    }

    void Reposition()
    {
        Rectangle s = Screen.PrimaryScreen.Bounds;
        APPBARDATA d = NewData();
        d.rc.left = s.Left; d.rc.right = s.Right; d.rc.top = s.Top; d.rc.bottom = s.Top + barH;
        SHAppBarMessage(2, ref d); // ABM_QUERYPOS
        d.rc.bottom = d.rc.top + barH;
        SHAppBarMessage(3, ref d); // ABM_SETPOS
        Bounds = new Rectangle(d.rc.left, d.rc.top, d.rc.right - d.rc.left, d.rc.bottom - d.rc.top);
    }

    protected override void WndProc(ref Message m)
    {
        if (registered && m.Msg == cb && m.WParam.ToInt32() == 1) Reposition(); // ABN_POSCHANGED
        base.WndProc(ref m);
    }

    protected override void OnFormClosing(FormClosingEventArgs e)
    {
        if (registered) { APPBARDATA d = NewData(); SHAppBarMessage(1, ref d); registered = false; } // ABM_REMOVE
        base.OnFormClosing(e);
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        string fmt = (h24 ? "HH:mm" : "h:mm") + (secs ? ":ss" : "") + (h24 ? "" : " tt");
        DateTime utc = DateTime.UtcNow;
        List<string> names = new List<string>(), times = new List<string>();
        int total = 0, gap = 28, sp = 6;
        foreach (City c in cities)
        {
            string t = c.Tz == null ? "?" : TimeZoneInfo.ConvertTimeFromUtc(utc, c.Tz).ToString(fmt, CultureInfo.InvariantCulture);
            names.Add(c.Name); times.Add(t);
            total += TextRenderer.MeasureText(c.Name, font).Width - 12 + sp + TextRenderer.MeasureText(t, font).Width - 12 + gap;
        }
        total -= gap;
        int x = Math.Max(4, (Width - total) / 2);
        int y = (Height - TextRenderer.MeasureText("Ag", font).Height) / 2;
        for (int i = 0; i < names.Count; i++)
        {
            Size ns = TextRenderer.MeasureText(names[i], font);
            TextRenderer.DrawText(e.Graphics, names[i], font, new Point(x - 6, y), Color.FromArgb(232, 119, 95));
            x += ns.Width - 12 + sp;
            Size ts = TextRenderer.MeasureText(times[i], font);
            TextRenderer.DrawText(e.Graphics, times[i], font, new Point(x - 6, y), Color.FromArgb(242, 242, 242));
            x += ts.Width - 12 + gap;
        }
    }
}
'@

[ClockBar]::Run($cfg, $launcher)
