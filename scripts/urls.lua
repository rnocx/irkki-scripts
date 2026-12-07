--[[irkki
name = "urls"
version = "1.1"
description = "Collects every link you see in a read-only window. /urls opens it, /urls clear empties it"
]]

-- A script window is a buffer in the network list that only this script writes
-- to. Nothing typed in it is sent. It opens on the first link, not at load.
local win

local function window()
  if not win then win = irkki.window("links") end
  return win
end

irkki.on("message", function(ev)
  if ev.self then return end
  for url in ev.text:gmatch("https?://[%w%-%._~:/%?#%[%]@!%$&'%(%)%*%+,;=%%]+") do
    window():print(ev.network .. " " .. ev.buffer .. " <" .. ev.nick .. "> " .. url)
  end
end)

irkki.command("/urls", { usage = "[clear]", summary = "show the collected links" }, function(args)
  if args == "clear" then
    window():clear()
  else
    window():show()
  end
end)
