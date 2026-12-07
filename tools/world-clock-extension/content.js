(() => {
  if (window.top !== window || document.getElementById("wcb-host")) return;
  const DEFAULTS = {
    cities: [
      ["Melbourne", "Australia/Melbourne"], ["India", "Asia/Kolkata"], ["Dubai", "Asia/Dubai"],
      ["London", "Europe/London"], ["New York", "America/New_York"], ["Los Angeles", "America/Los_Angeles"]
    ],
    hour24: false, seconds: false, height: 26, enabled: true
  };
  const H = 26;
  chrome.storage.sync.get(DEFAULTS, (cfg) => {
    if (!cfg.enabled) return;
    const host = document.createElement("div");
    host.id = "wcb-host";
    host.style.cssText = `position:fixed;top:0;left:0;right:0;height:${cfg.height}px;z-index:2147483647;`;
    const root = host.attachShadow({ mode: "open" });
    root.innerHTML = `<style>
      .b{height:100%;display:flex;justify-content:center;align-items:center;gap:18px;background:#14141a;
         color:#f2f2f2;font:600 12px/1 "Segoe UI",system-ui,sans-serif;white-space:nowrap;overflow:hidden}
      .c{color:#E8775F;margin-right:6px}.t{font-variant-numeric:tabular-nums}
    </style><div class="b"></div>`;
    const bar = root.querySelector(".b");
    const spans = cfg.cities.map(([name]) => {
      const w = document.createElement("span");
      w.innerHTML = `<span class="c"></span><span class="t"></span>`;
      w.firstChild.textContent = name;
      bar.appendChild(w);
      return w.lastChild;
    });
    const fmts = cfg.cities.map(([, tz]) => {
      try {
        return new Intl.DateTimeFormat([], { timeZone: tz, hour: "numeric", minute: "2-digit",
          second: cfg.seconds ? "2-digit" : undefined, hour12: !cfg.hour24 });
      } catch { return null; }
    });
    const tick = () => { const now = new Date(); spans.forEach((s, i) => s.textContent = fmts[i] ? fmts[i].format(now) : "bad tz"); };
    tick(); setInterval(tick, cfg.seconds ? 1000 : 5000);
    document.documentElement.appendChild(host);
    // push page content down so the band never covers anything
    document.documentElement.style.setProperty("margin-top", cfg.height + "px", "important");
  });
})();
