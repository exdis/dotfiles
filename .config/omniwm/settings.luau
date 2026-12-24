--!strict
-- Hyprland-style layout with the Mac's existing Command-based tiling shortcuts.
-- This is for Homebrew OmniWM 0.9.6, not the old Nix/TOML trial.
local hotkeys = {
    { id = "focus.left", binding = "Command+H" },
    { id = "focus.down", binding = "Command+J" },
    { id = "focus.up", binding = "Command+K" },
    { id = "focus.right", binding = "Command+L" },
    { id = "move.left", binding = "Command+Shift+H" },
    { id = "move.down", binding = "Command+Shift+J" },
    { id = "move.up", binding = "Command+Shift+K" },
    { id = "move.right", binding = "Command+Shift+L" },
    { id = "toggleFocusedWindowFloating", binding = "Command+Shift+Space" },
    { id = "toggleWorkspaceLayout", binding = "Command+Slash" },
    { id = "toggleSplit", binding = "Command+Shift+Slash" },
    { id = "toggleColumnTabbed", binding = "Command+Period" },
    { id = "resizeFocusedWindow.shrink", binding = "Command+Shift+Minus" },
    { id = "resizeFocusedWindow.grow", binding = "Command+Shift+Equal" },
    { id = "workspaceBackAndForth", binding = "Option+Tab" },
    { id = "focusMonitorNext", binding = "Option+Shift+Tab" },
    { id = "openApp.com.mitchellh.ghostty", binding = "Option+Return" },
    { id = "openApp.com.apple.finder", binding = "Option+E" },
    { id = "closeFocusedWindow", binding = "Option+Q" },
}

for i = 1, 10 do
    local digit = tostring(i % 10)
    table.insert(hotkeys, { id = "switchWorkspace." .. tostring(i - 1), binding = "Command+" .. digit })
    table.insert(hotkeys, { id = "moveToWorkspace." .. tostring(i - 1), binding = "Control+Shift+" .. digit })
end

return {
    general = {
        defaultLayoutType = "dwindle",
        ipcEnabled = true,
        animationsEnabled = false,
        slideWorkspaceSwitches = false,
    },
    focus = {
        followsMouse = true,
        moveMouseToFocusedWindow = true,
        raiseOnMouseFocus = false,
        crossesMonitorAtEdge = true,
        edgeNavigationEnabled = false,
    },
    gaps = { size = 5, outer = { left = 10, right = 10, bottom = 10, top = 10 } },
    borders = {
        enabled = true,
        width = 2,
        gradient = {
            enabled = true,
            direction = "topLeftToBottomRight",
            start = { red = 97 / 255, green = 175 / 255, blue = 239 / 255, alpha = 238 / 255 },
            ["end"] = { red = 198 / 255, green = 120 / 255, blue = 221 / 255, alpha = 238 / 255 },
        },
    },
    niri = { defaultContainerPrimarySpan = 0.49 },
    gestures = {
        mouseMoveModifier = "option",
        mouseResizeModifier = "option",
        workspaceSwipeEnabled = true,
        workspaceSwipeFingerCount = 3,
        workspaceSwipeAxis = "horizontal",
        -- Avoid assigning the same three-finger gesture to Niri scrolling.
        fingerCount = 4,
    },
    monitors = { ranking = {
        { name = "Built-in Retina Display" },
        { name = "AG346UCD" },
    } },
    statusBar = { showWorkspaceName = true },
    workspaceBar = { enabled = true },
    windowSwitcher = { enabled = false },
    hotkeys = hotkeys,
    -- Keep workspace rows editable by OmniWM's layout-toggle shortcut.
    workspaces = {
        { id = "DE115000-0000-4000-8001-000000000001", name = "1", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "DE115000-0000-4000-8001-000000000002", name = "2", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "DE115000-0000-4000-8001-000000000003", name = "3", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "DE115000-0000-4000-8001-000000000004", name = "4", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "DE115000-0000-4000-8001-000000000005", name = "5", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "DE115000-0000-4000-8001-000000000006", name = "6", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "DE115000-0000-4000-8001-000000000007", name = "7", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "DE115000-0000-4000-8001-000000000008", name = "8", layoutType = "dwindle", monitorAssignment = { type = "secondary" } },
        { id = "DE115000-0000-4000-8001-000000000009", name = "9", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "DE115000-0000-4000-8001-000000000010", name = "10", layoutType = "default", monitorAssignment = { type = "secondary" } },
    },
    appRules = {
        { bundleId = "com.microsoft.Outlook", assignToWorkspace = "1", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.microsoft.teams2", assignToWorkspace = "3", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.mitchellh.ghostty", assignToWorkspace = "3", assignToWorkspaceForAllWindows = true },
        { bundleId = "ru.keepcoder.Telegram", assignToWorkspace = "4", assignToWorkspaceForAllWindows = true },
        { bundleId = "app.zen-browser.zen", titleRegex = "(?i)picture.in.picture", layout = "float" },
        { bundleId = "app.zen-browser.zen", assignToWorkspace = "8", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.microsoft.edgemac", assignToWorkspace = "9", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.browserosaurus", layout = "float" },
    },
    routing = {
        arrangements = {
            {
                id = "648BFAD1-E6A4-4F7F-811F-CD68436BB7A6",
                monitors = {
                    {
                        gridColumn = 0,
                        gridRow = 0,
                        monitorDisplayUUID = "ABE72BD6-D727-4152-888C-FE44AEB750F1",
                        monitorName = "AG346UCD",
                    },
                    {
                        gridColumn = 0,
                        gridRow = 1,
                        monitorDisplayUUID = "37D8832A-2D66-02CA-B9F7-8F30A301B230",
                        monitorName = "Built-in Retina Display",
                    },
                },
            },
        },
        mode = "custom",
    },
}
