var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/ArabOS/contents/images/1920x1080.png");
}

// A ready-made "App family" folder on the first desktop, so people see how it works.
try {
    var family = allDesktops[0].addWidget("org.arabos.appfamily", 40, 40, 96, 120);
    family.currentConfigGroup = ["General"];
    family.writeConfig("title", "Полезное");
    family.writeConfig("apps", [
        "/usr/share/applications/firefox.desktop\tFirefox\tfirefox",
        "/usr/share/applications/org.kde.discover.desktop\tDiscover\tplasmadiscover",
        "/usr/share/applications/org.kde.konsole.desktop\tKonsole\tutilities-terminal",
        "/usr/share/applications/arabos-appearance.desktop\tОформление\tpreferences-desktop-theme"
    ]);
} catch (e) {
    print("App family widget was not added: " + e);
}

var panel = new Panel;
panel.location = "bottom";
panel.floating = true;
panel.height = 2 * Math.floor(gridUnit * 2.6 / 2);

var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "arabos");

panel.addWidget("org.kde.plasma.panelspacer");

var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:firefox.desktop",
    "applications:org.kde.dolphin.desktop",
    "applications:org.kde.elisa.desktop",
    "applications:org.kde.discover.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:systemsettings.desktop"
]);

panel.addWidget("org.kde.plasma.panelspacer");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
