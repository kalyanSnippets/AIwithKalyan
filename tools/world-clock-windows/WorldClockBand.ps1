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

    class City { public string Name; public TimeZoneInfo Tz; }

    List<City> cities = new List<City>();
    bool h24 = false, secs = false;
    int barH = 28;
    int cb;
    bool registered = false;
    string cfgPath, launcherPath;
    Font font;
    System.Windows.Forms.Timer timer = new System.Windows.Forms.Timer();
    ContextMenuStrip menu = new ContextMenuStrip();
    ToolStripMenuItem startup;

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

        ToolStripMenuItem edit = new ToolStripMenuItem("Edit cities...");
        edit.Click += delegate { Process.Start("notepad.exe", cfgPath); };
        ToolStripMenuItem reload = new ToolStripMenuItem("Reload cities");
        reload.Click += delegate { LoadConfig(); Invalidate(); };
        startup = new ToolStripMenuItem("Start with Windows");
        startup.Click += delegate { ToggleStartup(); };
        ToolStripMenuItem quit = new ToolStripMenuItem("Quit");
        quit.Click += delegate { Close(); };
        menu.Items.AddRange(new ToolStripItem[] { edit, reload, startup, new ToolStripSeparator(), quit });
        menu.Opening += delegate { startup.Checked = File.Exists(StartupFile); };
        ContextMenuStrip = menu;

        timer.Interval = 1000;
        timer.Tick += delegate { Invalidate(); };
        timer.Start();
    }

    void LoadConfig()
    {
        cities.Clear();
        h24 = false; secs = false;
        foreach (string raw in File.ReadAllLines(cfgPath))
        {
            string line = raw.Trim();
            if (line.Length == 0 || line.StartsWith("#")) continue;
            if (line.StartsWith("24h=", StringComparison.OrdinalIgnoreCase)) { h24 = line.Substring(4).Trim().ToLower() == "true"; continue; }
            if (line.StartsWith("seconds=", StringComparison.OrdinalIgnoreCase)) { secs = line.Substring(8).Trim().ToLower() == "true"; continue; }
            int i = line.IndexOf(',');
            if (i < 0) continue;
            City c = new City();
            c.Name = line.Substring(0, i).Trim();
            try { c.Tz = TimeZoneInfo.FindSystemTimeZoneById(line.Substring(i + 1).Trim()); } catch (Exception) { c.Tz = null; }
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
