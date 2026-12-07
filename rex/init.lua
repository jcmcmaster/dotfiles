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
rex.bind("alt+home", "client.tab.previous")
rex.bind("alt+end", "client.tab.next")
rex.bind("ctrl+shift+home", "pane.split", { direction = "left" })
rex.bind("ctrl+shift+end", "pane.split", { direction = "right" })
rex.bind("ctrl+shift+pageup", "pane.split", { direction = "up" })
rex.bind("ctrl+shift+pagedown", "pane.split", { direction = "down" })
