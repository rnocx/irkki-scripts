--[[irkki
name = "mention-log"
version = "1.1"
description = "Appends every line that mentions you to logs/mention-log/mentions.log"
permissions = ["log"]
]]

-- Asks for the "log" permission, so Irkki shows a prompt the first time.
irkki.on("message", function(ev)
  if ev.highlight and not ev.self then
    irkki.log("mentions.log", ev.network .. " " .. ev.buffer .. " <" .. ev.nick .. "> " .. ev.text)
  end
end)
