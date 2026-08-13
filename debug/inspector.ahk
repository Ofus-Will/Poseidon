
#Requires AutoHotkey v2.0
#SingleInstance Force
#Include ..\lib\UIA.ahk

global inspector := 0

ShowInspector()
{
    global inspector

    if IsObject(inspector) && WinExist("ahk_id " inspector.gui.Hwnd)
    {
        WinActivate "ahk_id " inspector.gui.Hwnd
        return
    }

    window := Gui("+AlwaysOnTop", "Poseidon Inspector Tool")
    window.SetFont("s10", "Consolas")

    window.AddText("w500", "Hovered Element")
    hoveredOutput := window.AddEdit("w500 r15 ReadOnly")

    window.AddText("w500 y+12", "Focused Element")
    focusedOutput := window.AddEdit("w500 r15 ReadOnly")

    inspector := {
        gui: window,
        hovered: hoveredOutput,
        focused: focusedOutput
    }

    window.OnEvent("Close", (*) => CloseInspector())
    window.OnEvent("Escape", (*) => CloseInspector())

    window.Show()

    SetTimer(UpdateInspector, 100)
}

UpdateInspector()
{
    global inspector

    if !IsObject(inspector) || !WinExist("ahk_id " inspector.gui.Hwnd)
    {
        StopInspector()
        return
    }

    inspector.hovered.Value := FormatElement(GetHoveredElement())
    inspector.focused.Value := FormatElement(GetFocusedElement())
}

GetHoveredElement()
{
    try return UIA.ElementFromPoint()
    catch
        return 0
}

GetFocusedElement()
{
    try return UIA.GetFocusedElement()
    catch
        return 0
}

FormatElement(element)
{
    if !element
        return "No element"

    return
    (
        "Name: " ElementProperty(element, "Name") "`r`n"
        "Type: " ElementType(element) "`r`n"
        "Class: " ElementProperty(element, "ClassName") "`r`n"
        "AutomationId: " ElementProperty(element, "AutomationId") "`r`n"
        "Value: " ElementProperty(element, "Value") "`r`n"
        "Framework: " ElementProperty(element, "FrameworkId") "`r`n"
        "ProcessId: " ElementProperty(element, "ProcessId") "`r`n"
        "`r`n"
        "Tree:`r`n"
        ElementFamilyTree(element)
    )
}

ElementFamilyTree(element, maxDepth := 5)
{
    result := ""
    current := element

    Loop maxDepth
    {
        if !current
            break

        depth := A_Index
        indent := ""

        Loop depth - 1
            indent .= "  "

        if (depth > 1)
            indent .= "└─ "

        result .= indent ElementSummary(current) "`r`n"

        try current := current.Parent
        catch
            break
    }

    return RTrim(result, "`r`n")
}

ElementSummary(element)
{
    type := ElementType(element)
    name := ElementProperty(element, "Name")

    return type . (name != "" ? ' "' name '"' : "")
}

ElementType(element)
{
    type := ElementProperty(element, "ControlType")

    if (type = "")
        return ""

    try return UIA.Type[type] " (" type ")"
    catch
        return type
}

ElementProperty(element, property)
{
    try return element.%property%
    catch
        return ""
}

StopInspector()
{
    SetTimer(UpdateInspector, 0)
}

CloseInspector()
{
    global inspector

    StopInspector()

    if IsObject(inspector)
        inspector.gui.Destroy()

    inspector := 0
}

if (A_ScriptName = "inspector.ahk")
    ShowInspector()