#Include ..\lib\UIA.ahk

RunShortcutActions(actions)
{
    static handlers := Map(
        "dispatch-process", DispatchProcess,
        "dispatch-pick", DispatchPick
    )

    for name in actions
    {
        if !handlers.Has(name)
            throw Error("Unknown shortcut action: " name)

        if !handlers[name]()
            return false
    }

    return true
}

DispatchPick() {
    window := GetActiveWindow()
    button := window.FindElement({AutomationId: "cmdCompletePick"})
    txtBox := window.FindElement({AutomationId: "txtOrderNo"})

    if !button.isEnabled
        return false

    orderNo := txtBox.Value
    button.Click()
    txtBox.SetValue(orderNo)
    Send "{Enter}"

    return true
}

DispatchProcess() {
    try {
        window := GetActiveWindow()
        button := WaitForEnabled(window, "cmdPrePick")
        if !button
            return false
        button.Click()

        ; Wait for "Process Order: ..." window
        processWindow := UIA.GetRootElement().WaitElement({Name: "Process Order: ", matchmode: 2}, 5000)
        if !processWindow
            return false

        ; Find DataGrid
        grid := processWindow.FindElement({Type: "DataGrid"})
        if !grid
            return false

        ; Find rows
        ; items := grid.FindElements({Type: "DataItem"})
        ; output := ""
        ; for row in items {
        ;     cells := row.FindElements({Type: "Text"})
        ;     for cell in cells {
        ;         output .= cell.Name "`t"
        ;     }
        ;     output .= "`n"
        ; }
        ; MsgBox(output)
        return true
    }
    catch as err {
        MsgBox("Error: " err.Message)
        return false
    }
}