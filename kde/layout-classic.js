// Классическая раскладка KDE: панель задач внизу на каждом мониторе.
// На основном мониторе — меню приложений (kicker), закреплённые программы и системный монитор;
// на дополнительных — компактная панель без лишних виджетов.
var LAUNCHERS = [
    "applications:firefox.desktop",
    "applications:org.telegram.desktop.desktop",
    "applications:discord.desktop",
    "applications:spotify.desktop",
    "applications:org.kde.dolphin.desktop",
    "applications:steam.desktop",
    "applications:obsidian.desktop",
    "applications:systemsettings.desktop",
    "applications:antigravity.desktop"
];
function set(w, g, k, v) { w.currentConfigGroup = g; w.writeConfig(k, v); }

// убираем все старые панели
panels().forEach(function (p) {
    p.remove();
});

for (var s = 0; s < screenCount; s++) {
    var p = new Panel("org.kde.panel");
    p.screen = s;
    p.location = "bottom";
    p.height = (s === 0) ? 48 : 44;
    p.floating = false;
    p.hiding = "none";

    if (s === 0) {
        var menu = p.addWidget("org.kde.plasma.kicker");
        set(menu, ["General"], "pin", true);
        set(menu, ["General"], "sidebarShortcuts",
            "xdg:DOCUMENTS,xdg:PICTURES,applications:org.kde.dolphin.desktop,applications:systemsettings.desktop");

        var t = p.addWidget("org.kde.plasma.taskmanager");
        set(t, ["General"], "launchers", LAUNCHERS);
        set(t, ["General"], "showOnlyCurrentScreen", true);

        var hw = p.addWidget("org.kde.plasma.systemmonitor");
        set(hw, ["Appearance"], "chartFace", "org.kde.ksysguard.textonly");
        set(hw, ["Appearance"], "showTitle", false);
        set(hw, ["Sensors"], "highPrioritySensorIds",
            '["cpu/all/usage","cpu/all/averageTemperature","memory/physical/usedPercent"]');
        set(hw, ["SensorLabels"], "cpu/all/usage", "CPU");
        set(hw, ["SensorLabels"], "cpu/all/averageTemperature", "CPU°");
        set(hw, ["SensorLabels"], "memory/physical/usedPercent", "RAM");
        set(hw, ["SensorColors"], "cpu/all/usage", "136,88,162");
        set(hw, ["SensorColors"], "cpu/all/averageTemperature", "162,136,88");
        set(hw, ["SensorColors"], "memory/physical/usedPercent", "88,162,136");
    } else {
        p.addWidget("org.kde.plasma.kickoff");

        var t2 = p.addWidget("org.kde.plasma.taskmanager");
        set(t2, ["General"], "showOnlyCurrentScreen", true);
    }

    p.addWidget("org.kde.plasma.systemtray");
    var c = p.addWidget("org.kde.plasma.digitalclock");
    set(c, ["Appearance"], "use24hFormat", 2);
    set(c, ["Appearance"], "showDate", true);
    p.addWidget("org.kde.plasma.showdesktop");
}

panels().forEach(function (p) {
    print(p.screen + ":" + p.location + ":" + p.hiding + " ");
});
