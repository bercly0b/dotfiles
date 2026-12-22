local terminal = "com.superlogical.terminal"

-- These programs handle C-h/j/k/l themselves. ssh and tmux are here because
-- the remote side usually runs tmux + vim with the same keys.
local owns_nav_keys = {
    nvim = true,
    vim = true,
    vi = true,
    view = true,
    vimdiff = true,
    fzf = true,
    rtg = true,
    ssh = true,
    mosh = true,
    ["mosh-client"] = true,
    tmux = true,
}

local function foreground_name()
    local process = rex.block.call(terminal, "process")
    return process and process.foreground and process.foreground.name
end

local function navigate(key, direction)
    rex.bind(key, function()
        if owns_nav_keys[foreground_name()] then
            return false
        end
        -- server call: rex.client.queue needs Remote Control turned on in the app
        rex.session.focus_direction({ direction = direction, wrap = true })
        return true
    end)
end

navigate("ctrl+h", "left")
navigate("ctrl+j", "down")
navigate("ctrl+k", "up")
navigate("ctrl+l", "right")

rex.bind("ctrl+-", "pane.split.down")
rex.bind("ctrl+\\", "pane.split.right")

-- ctrl+[ is Esc for vim, so vim keeps it
local vims = { nvim = true, vim = true, vi = true, view = true, vimdiff = true }
rex.bind("ctrl+[", function()
    if vims[foreground_name()] then
        return false
    end
    rex.client.queue("pane.copy_mode.enter")
    return true
end)

rex.bind("alt+h", "client.tab.previous")
rex.bind("alt+l", "client.tab.next")

-- cmd+k is "Change Session" by default; it moves to cmd+s so cmd+k can clear
rex.bind("cmd+s", "session.switch")
rex.bind("cmd+k", function()
    rex.block.call(terminal, "clear")
    return true
end)

rex.bind("shift+cmd+r", "client.config.reload")

-- swapped with the defaults
rex.bind("cmd+p", "client.palette.toggle")
rex.bind("shift+cmd+p", "pane.go_to")

-- Vim-style layout mode: ctrl+e, then single keys, esc to leave
rex.mode("layout", { exclusive = true })
rex.bind("ctrl+e", "client.mode.enter", { name = "layout" })

rex.bind("layout/h", "pane.resize", { direction = "left" })
rex.bind("layout/j", "pane.resize", { direction = "down" })
rex.bind("layout/k", "pane.resize", { direction = "up" })
rex.bind("layout/l", "pane.resize", { direction = "right" })

rex.bind("layout/shift+h", "pane.move", { direction = "left" })
rex.bind("layout/shift+j", "pane.move", { direction = "down" })
rex.bind("layout/shift+k", "pane.move", { direction = "up" })
rex.bind("layout/shift+l", "pane.move", { direction = "right" })

rex.bind("layout/=", "pane.balance")
rex.bind("layout/z", "pane.zoom")
rex.bind("layout/x", "pane.close")

-- a mode key takes one action and no function, so "float and leave" is its own action
rex.action({
    name = "float_from_layout",
    title = "New Floating Pane and Exit Mode",
    run = function()
        rex.client.queue("pane.new_floating")
        rex.client.queue("client.mode.exit")
    end,
})
rex.bind("layout/f", "float_from_layout")
rex.bind("layout/enter", "client.mode.exit")
