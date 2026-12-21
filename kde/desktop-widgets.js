// Виджеты рабочего стола (календарь и плеер) — на втором мониторе (или на основном, если монитор один),
// только если на нём ещё нет виджетов.
var targetScreen = (screenCount > 1) ? 1 : 0;
var ds = desktopsForActivity(currentActivity());
for (var i = 0; i < ds.length; i++) {
    var d = ds[i];
    if (d.screen !== targetScreen || d.widgets().length > 0) continue;
    var g = screenGeometry(d.screen), W = g.width, H = g.height;
    d.addWidget("org.kde.plasma.calendar", Math.round(W * 0.78), Math.round(H * 0.015), Math.round(W * 0.21), Math.round(H * 0.34));
    d.addWidget("org.kde.plasma.mediacontroller", Math.round(W * 0.78), Math.round(H * 0.58), Math.round(W * 0.21), Math.round(H * 0.34));
}
