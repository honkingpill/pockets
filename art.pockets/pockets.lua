local names = {q="temp", w="web", e="media", r="files", a="scratchpad", s="games", d="term", f="notes"}
local apps = {a="Telegram", d="omarchy-launch-terminal --app-id=art.pockets.term", f="obsidian"}
local classes = {a="org.telegram.desktop", f="obsidian"}
local function toggle(name)
  hl.dispatch(hl.dsp.workspace.toggle_special(name))
end

function art_pockets(key, send)
  local name = names[key]
  if not name then return end
  local target = "special:" .. name
  local function move(win)
    hl.dispatch(hl.dsp.window.move({window=win, workspace=target, follow=false}))
  end
  if send then
    local win = hl.get_active_window()
    if win then move(win) end
    return
  end
  local current = hl.get_active_special_workspace()
  if current and current.name == target then toggle(name) return end
  local launch = apps[key]
  if classes[key] then
    for _, win in ipairs(hl.get_windows()) do
      if win.class:lower() == classes[key] then
        if win.workspace and win.workspace.name == target then launch=nil break end
        if launch then launch=win end
      end
    end
    if launch and type(launch) ~= "string" then move(launch) launch=nil end
  elseif #hl.get_workspace_windows(target) > 0 then
    launch=nil
  end
  toggle(name)
  if launch then hl.exec_cmd(launch, {workspace=target .. " silent"}) end
end

o.rebind("SUPER + S", "Pockets", function()
  local current = hl.get_active_special_workspace()
  if current then
    for _, name in pairs(names) do
      if current.name == "special:" .. name then toggle(name) return end
    end
  end
  hl.exec_cmd("omarchy-shell shell toggle art.pockets")
end)
