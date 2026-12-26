local terminal = "com.superlogical.terminal"

local physical = {
    ["-"] = "Minus",
    ["="] = "Equal",
    ["["] = "BracketLeft",
    ["\\"] = "Backslash",
}
for letter in ("efhjklprsuxz"):gmatch(".") do
    physical[letter] = "Key" .. letter:upper()
end

-- Binds the character and the physical key behind it, so a shortcut also works
-- on the Russian layout. The character form stays because it is what replaces
-- a default bound to the same character.
local function bind(key, ...)
    rex.bind(key, ...)
    local prefix, last = key:match("^(.-)([^+/]+)$")
    if physical[last] then
        rex.bind(prefix .. "[" .. physical[last] .. "]", ...)
    end
end

-- These programs handle C-h/j/k/l themselves
local owns_nav_keys = {
    nvim = true,
    vim = true,
    vi = true,
    view = true,
    vimdiff = true,
    fzf = true,
    rtg = true,
    tmux = true,
}

-- A remote session usually runs tmux + vim with the same keys, so it gets them
-- too, but only when started from the prompt: git, rsync and scp also run ssh.
local remote_shells = { ssh = true, mosh = true, ["mosh-client"] = true }
local shells = { zsh = true, bash = true, fish = true, sh = true }

local function process_info()
    local process = rex.block.call(terminal, "process") or {}
    local parent = process.ancestors and process.ancestors[1] or {}
    return process.foreground or {}, parent
end

local function foreground_name()
    return (process_info()).name
end

-- fzf opened by a zsh widget (ctrl+r, ctrl+t) runs inside a command
-- substitution, so the foreground process is still zsh. Look at every
-- process on the pane's tty instead.
local function fzf_on_tty(pid)
    local result = rex.exec({ "sh", "-c", 'ps -o comm= -t "$(ps -o tty= -p "$1")"', "sh", tostring(pid) })
    if not (result and result.ok) then
        return false
    end
    for command in result.stdout:gmatch("[^\n]+") do
        if command:match("([^/]+)$") == "fzf" then
            return true
        end
    end
    return false
end

local function navigate(key, direction)
    bind(key, function()
        local process, parent = process_info()
        if owns_nav_keys[process.name]
            or (remote_shells[process.name] and shells[parent.name])
            or (process.pid and fzf_on_tty(process.pid))
        then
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

bind("ctrl+-", "pane.split.down")
bind("ctrl+\\", "pane.split.right")

-- ctrl+[ is Esc for vim, so vim keeps it. This is an action because a key
-- function cannot run client actions.
local vims = { nvim = true, vim = true, vi = true, view = true, vimdiff = true }
rex.action({
    name = "copy_mode_unless_vim",
    title = "Enter Copy Mode (Unless Vim)",
    run = function()
        if vims[foreground_name()] then
            rex.client.queue("pane.send_key", { key = "ctrl+[" })
        else
            rex.client.queue("pane.copy_mode.enter")
        end
    end,
})
bind("ctrl+[", "copy_mode_unless_vim")

bind("alt+h", "client.tab.previous")
bind("alt+l", "client.tab.next")

-- cmd+k is "Change Session" by default; it moves to cmd+s so cmd+k can clear
bind("cmd+s", "session.switch")
bind("cmd+k", function()
    rex.block.call(terminal, "clear")
    return true
end)

bind("shift+cmd+r", "client.config.reload")

-- tmux-fzf-url replacement: fzf over the pane's URLs in a split below it
local url_picker = os.getenv("HOME") .. "/self/dotfiles/rex/fzf-url.sh"
rex.action({
    name = "open_url_from_pane",
    title = "Open URL from Pane",
    run = function(ctx)
        -- The server runs with launchd's bare PATH, which has no rex in it.
        -- --interactive loads .zshrc, which is where the fzf options live.
        rex.exec({
            "sh", "-c",
            'PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH" exec rex run "$@"', "sh",
            "--split=below", "--ratio", "30", "--interactive",
            "-b", ctx.block_id, "--", url_picker, ctx.block_id,
        })
    end,
})
bind("cmd+u", "open_url_from_pane")

-- swapped with the defaults
bind("cmd+p", "client.palette.toggle")
bind("shift+cmd+p", "pane.go_to")

-- Vim-style layout mode: ctrl+e, then single keys, esc to leave
rex.mode("layout", { exclusive = true })
bind("ctrl+e", "client.mode.enter", { name = "layout" })

bind("layout/h", "pane.resize", { direction = "left" })
bind("layout/j", "pane.resize", { direction = "down" })
bind("layout/k", "pane.resize", { direction = "up" })
bind("layout/l", "pane.resize", { direction = "right" })

bind("layout/shift+h", "pane.move", { direction = "left" })
bind("layout/shift+j", "pane.move", { direction = "down" })
bind("layout/shift+k", "pane.move", { direction = "up" })
bind("layout/shift+l", "pane.move", { direction = "right" })

bind("layout/=", "pane.balance")
bind("layout/z", "pane.zoom")
bind("layout/x", "pane.close")

-- a mode key takes one action and no function, so "float and leave" is its own action
rex.action({
    name = "float_from_layout",
    title = "New Floating Pane and Exit Mode",
    run = function()
        rex.client.queue("pane.new_floating")
        rex.client.queue("client.mode.exit")
    end,
})
bind("layout/f", "float_from_layout")
bind("layout/enter", "client.mode.exit")
