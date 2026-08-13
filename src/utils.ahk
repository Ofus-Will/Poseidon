ToggleApp(target, maximise := true)
{
    hwnd := IsInteger(target) ? target : WinExist("ahk_exe " target)

    if !hwnd || !WinExist("ahk_id " hwnd)
        return false

    if WinActive("ahk_id " hwnd)
    {
        WinMinimize "ahk_id " hwnd
        return true
    }

    if maximise
        WinMaximize "ahk_id " hwnd
    else
        WinRestore "ahk_id " hwnd

    WinActivate "ahk_id " hwnd
    return true
}

GetActiveWindow() {
    hwnd := WinActive("A")

    if !hwnd
        throw Error("No active window.")

    return UIA.ElementFromHandle(hwnd)
}

WaitForEnabled(window, automationId, timeout := 3000) {
    start := A_TickCount

    loop {
        try {
            element := window.FindElement({AutomationId: automationId})

            if element.IsEnabled
                return element
        }

        if (A_TickCount - start >= timeout)
            return false

        Sleep 50
    }
}
