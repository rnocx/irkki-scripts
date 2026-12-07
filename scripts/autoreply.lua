--[[irkki
name = "autoreply"
version = "1.1"
description = "Answers !ping with pong, at most once every 10 seconds per buffer"
]]

local last = {}

-- Runs for every live chat line. Return nothing to leave the line alone.
irkki.on("message", function(ev)
  if ev.self or ev.action then return end
  if ev.text ~= "!ping" then return end
  local key = ev.network .. "/" .. ev.buffer
  if last[key] and ev.time - last[key] < 10 then return end
  last[key] = ev.time
  irkki.send({ network = ev.network, name = ev.buffer }, "pong")
end)
