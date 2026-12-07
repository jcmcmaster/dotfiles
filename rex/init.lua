rex.action{
  name = "import_ghostty_settings",
  title = "Import Ghostty Terminal Settings",
  run = function()
    local home = os.getenv("HOME")
    local config_dir = os.getenv("XDG_CONFIG_HOME")
    if not config_dir or config_dir == "" then
      config_dir = home .. "/.config"
    end
    local ghostty_config = config_dir .. "/ghostty/config"
    local fish = home .. "/.nix-profile/bin/fish"
    local theme_file, err = io.open(ghostty_config, "r")
    if not theme_file then
      error(err, 0)
    end
    theme_file:close()
    local fish_exists = rex.exec({ "/bin/test", "-x", fish })
    if not fish_exists or not fish_exists.ok then
      error("Fish executable not found: " .. fish, 0)
    end

    -- Rex stores these as app preferences; apply them from the command palette.
    rex.client.queue("client.theme.import", { path = ghostty_config })
    rex.client.queue("client.setting.terminal.shell.command", {
      value = '"' .. fish .. '" -l',
    })
    rex.client.queue("client.setting.terminal.typography.font", { value = "JetBrainsMono Nerd Font" })
    rex.client.queue("client.setting.terminal.typography.size", { value = 12 })
    rex.client.queue("client.setting.terminal.cursor.style", { value = "block" })
    rex.client.queue("client.setting.terminal.cursor.blink", { value = "off" })
  end,
}

rex.action{
  name = "migration_noop",
  title = "No Operation",
  run = function(ctx, args) end,
}
rex.bind("ctrl+shift+up", "migration_noop")
rex.bind("ctrl+shift+down", "migration_noop")
rex.bind("ctrl+shift+r", "client.config.reload")
rex.bind("pageup", "client.scroll.page_up")
rex.bind("pagedown", "client.scroll.page_down")
rex.bind("ctrl+home", "pane.focus", { direction = "left" })
rex.bind("ctrl+end", "pane.focus", { direction = "right" })
rex.bind("ctrl+pageup", "pane.focus", { direction = "up" })
rex.bind("ctrl+pagedown", "pane.focus", { direction = "down" })
rex.bind("shift+home", "pane.resize", { direction = "left" })
rex.bind("shift+end", "pane.resize", { direction = "right" })
rex.bind("shift+pageup", "pane.resize", { direction = "up" })
rex.bind("shift+pagedown", "pane.resize", { direction = "down" })
rex.unbind("alt+left", "pane.send_key")
rex.unbind("alt+right", "pane.send_key")
rex.bind("alt+home", "client.tab.previous")
rex.bind("alt+end", "client.tab.next")
rex.bind("ctrl+shift+home", "pane.split", { direction = "left" })
rex.bind("ctrl+shift+end", "pane.split", { direction = "right" })
rex.bind("ctrl+shift+pageup", "pane.split", { direction = "up" })
rex.bind("ctrl+shift+pagedown", "pane.split", { direction = "down" })
