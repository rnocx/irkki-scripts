--[[irkki
name = "shrug"
version = "1.2"
description = "Typing the word shrug sends a shrug"
]]

-- Runs on what you type, before it is sent. Slash commands never reach it.
irkki.on("input", function(ev)
  if ev.text == "shrug" then
    return [[¯\_(ツ)_/¯]]
  end
end)
