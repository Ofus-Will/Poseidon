SendCommand(command)
{
    static keys := Map(
        "tab", "{Tab}",
        "enter", "{Enter}",
        "space", "{Space}",
        "esc", "{Esc}",
        "bs", "{Backspace}",
        "del", "{Delete}",
        "left", "{Left}",
        "right", "{Right}",
        "up", "{Up}",
        "down", "{Down}"
    )

    if !RegExMatch(Trim(command), "i)^([a-z]+)(?::(.*))?$", &match)
        return false

    name := StrLower(match[1])
    arg := match.Count >= 2 ? Trim(match[2]) : ""

    if (name = "sleep")
    {
        if !IsInteger(arg)
            return false

        Sleep Integer(arg)
        return true
    }

    if !keys.Has(name)
        return false

    Send keys[name]
    return true
}
