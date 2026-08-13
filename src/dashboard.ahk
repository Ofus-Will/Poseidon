global dashboard := 0

ShowDashboard(shortcuts) {
    global dashboard

    if IsObject(dashboard) && WinExist("ahk_id " dashboard.Hwnd) {
        ToggleApp(dashboard.Hwnd, false)
        return
    }

    dashboard := Gui(, "Poseidon")
    dashboard.SetFont("s10", "Segoe UI")
    dashboard.OnEvent("Close", (*) => CloseDashboard())
    dashboard.OnEvent("Escape", (*) => CloseDashboard())

    dashboard.AddText("xm ym w520", "Shortcuts (read-only)")
    searchInput := dashboard.AddEdit("xm y+12 w520")
    list := dashboard.AddListView("xm y+12 w520 r14", ["Trigger", "Replacement"])

    FillShortcutList(list, shortcuts)
    list.ModifyCol(1, 150)

    searchInput.OnEvent("Change", (*) => FillShortcutList(list, shortcuts, searchInput.Value))

    dashboard.AddButton("xm y+24 w100", "Reload").OnEvent("Click", (*) => Reload())
    dashboard.AddButton("x+12 yp w100", "Inspector").OnEvent("Click", (*) => ShowInspector())
    dashboard.AddButton("x+12 yp w100", "Close").OnEvent("Click", (*) => CloseDashboard())

    dashboard.Show("AutoSize")
}

FillShortcutList(list, shortcuts, query := "") {
    list.Delete()
    query := StrLower(Trim(query))

    for trigger, shortcut in shortcuts {
        text := shortcut["text"]
        preview := ShortcutPreview(text)
        if (query != "" && !ShortcutMatches(trigger, text, query))
            continue

        list.Add("", trigger, preview)
    }
}

ShortcutMatches(trigger, text, query) {
    if InStr(StrLower(trigger), query)
        return true

    for line in text
        if InStr(StrLower(line), query)
            return true
    return false
}

ShortcutPreview(text) {
    return text.Length ? text[1] " [" text.Length " lines]" : "[empty]"
}

CloseDashboard() {
    global dashboard
    if IsObject(dashboard)
        dashboard.Destroy()
        dashboard := 0
}