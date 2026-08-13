LoadShortcuts(path)
{
    shortcuts := JSON.Parse(FileRead(path, "UTF-8"))
    ValidateShortcuts(shortcuts)
    return shortcuts
}

ValidateShortcuts(shortcuts)
{
    if (Type(shortcuts) != "Map")
        throw Error("shortcuts.json must contain a JSON object.")

    for trigger, shortcut in shortcuts
    {
        if (trigger = "" || InStr(trigger, ":"))
            throw Error("Invalid shortcut trigger: '" trigger "'.")

        if (Type(shortcut) != "Map" || !shortcut.Has("text"))
            throw Error("Shortcut '" trigger "' must contain a text value.")

        if (shortcut.Has("enter")
            && shortcut["enter"] != true
            && shortcut["enter"] != false)
        {
            throw Error("Shortcut '" trigger "' enter must be true or false.")
        }

        if shortcut.Has("actions")
            ValidateActions(trigger, shortcut["actions"])

        ValidateText(trigger, shortcut["text"])
    }
}

ValidateActions(trigger, actions)
{
    if (Type(actions) != "Array" || actions.Length = 0)
        throw Error("Shortcut '" trigger "' actions must be a non-empty array.")

    for action in actions
    {
        if (Type(action) != "String" || action = "")
            throw Error("Shortcut '" trigger "' contains an invalid action.")
    }
}

ValidateText(trigger, text)
{
    if (Type(text) != "Array" || text.Length = 0)
        throw Error("Shortcut '" trigger "' text must be a non-empty array.")

    for line in text
    {
        if (Type(line) != "String")
            throw Error("Shortcut '" trigger "' contains a non-string line.")
    }
}

RegisterShortcutHotstrings(shortcuts)
{
    for trigger, shortcut in shortcuts
        Hotstring(":\*:" ";" trigger, MakeHotstring(shortcut, shortcuts))
}

MakeHotstring(shortcut, shortcuts)
{
    return (*) => RunShortcut(shortcut, shortcuts)
}

ShortcutPressEnter(shortcut)
{
    return shortcut.Has("enter") ? shortcut["enter"] : true
}

SendShortcut(text, sendEnter, shortcuts)
{
    lines := ExpandShortcutRefs(text, shortcuts)

    for index, line in lines
    {
        length := SendShortcutLine(line)

        if (index < lines.Length)
        {
            Send "{Enter}"

            if length
                HighlightTextLength(length)
        }
    }

    if sendEnter
        Send "{Enter}"
}

SendShortcutLine(text)
{
    pos := 1
    length := 0

    while RegExMatch(text, "<([^<>]+)>", &match, pos)
    {
        if (match.Pos > pos)
        {
            value := SubStr(text, pos, match.Pos - pos)
            SendText(value)
            length += StrLen(value)
        }

        if !SendCommand(match[1])
        {
            SendText(match[0])
            length += match.Len
        }

        pos := match.Pos + match.Len
    }

    if (pos <= StrLen(text))
    {
        value := SubStr(text, pos)
        SendText(value)
        length += StrLen(value)
    }

    return length
}

HighlightTextLength(length)
{
    Loop length
        Send "+{Left}"
}

ExpandShortcutRefs(text, shortcuts, stack?)
{
    if !IsSet(stack)
        stack := Map()

    result := []

    for line in text
    {
        expanded := ExpandShortcutLine(line, shortcuts, stack)

        for value in expanded
            result.Push(value)
    }

    return result
}

ExpandShortcutLine(text, shortcuts, stack)
{
    result := [""]
    pos := 1

    while RegExMatch(text, "\{([^{}]+)\}", &match, pos)
    {
        result[result.Length] .= SubStr(text, pos, match.Pos - pos)
        ref := Trim(match[1])

        if (shortcuts.Has(ref) && !stack.Has(ref))
        {
            stack[ref] := true
            lines := ExpandShortcutRefs(shortcuts[ref]["text"], shortcuts, stack)
            stack.Delete(ref)

            result[result.Length] .= lines[1]

            Loop lines.Length - 1
                result.Push(lines[A_Index + 1])
        }
        else
        {
            result[result.Length] .= match[0]
        }

        pos := match.Pos + match.Len
    }

    result[result.Length] .= SubStr(text, pos)
    return result
}

RunShortcut(shortcut, shortcuts)
{
    if shortcut.Has("text")
    {
        SendShortcut(
            shortcut["text"],
            ShortcutPressEnter(shortcut),
            shortcuts
        )
    }

    if shortcut.Has("actions")
        RunShortcutActions(shortcut["actions"])
}