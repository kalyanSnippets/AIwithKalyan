const D = { cities: [["Melbourne","Australia/Melbourne"],["India","Asia/Kolkata"],["Dubai","Asia/Dubai"],["London","Europe/London"],["New York","America/New_York"],["Los Angeles","America/Los_Angeles"]], hour24:false, seconds:false, height:26, enabled:true };
const $ = (id) => document.getElementById(id);
chrome.storage.sync.get(D, (c) => {
  $("cities").value = c.cities.map((x) => x.join(", ")).join("\n");
  $("hour24").checked = c.hour24; $("seconds").checked = c.seconds; $("enabled").checked = c.enabled;
});
$("save").onclick = () => {
  const cities = $("cities").value.split("\n").map((l) => l.split(",").map((s) => s.trim())).filter((p) => p.length === 2 && p[0] && p[1]);
  chrome.storage.sync.set({ cities, hour24: $("hour24").checked, seconds: $("seconds").checked, enabled: $("enabled").checked },
    () => { $("msg").textContent = "Saved"; });
};
