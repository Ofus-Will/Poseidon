#Requires AutoHotkey v2.0
#SingleInstance Force

#Include ..\lib\json.ahk
#Include ..\debug\inspector.ahk

#Include commands.ahk
#Include utils.ahk
#Include shortcuts.ahk
#Include dashboard.ahk
#Include keybinds.ahk
#Include actions.ahk

shortcutFile := A_ScriptDir "\..\data\shortcuts.json"

try shortcuts := LoadShortcuts(shortcutFile)
catch Error as err
{
    MsgBox "Could not load shortcuts.json:`n`n" err.Message
    ExitApp
}

RegisterShortcutHotstrings(shortcuts)

ShowDashboard(shortcuts)
