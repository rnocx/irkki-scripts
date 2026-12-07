--[[irkki
name = "hello"
version = "1.1"
description = "Adds /hello, which greets you in the current buffer"
]]

-- A script command. Type /hello or /hello Ada.
irkki.command("/hello", { usage = "[name]", summary = "greet someone locally" }, function(args, ctx)
  local who = args ~= "" and args or "world"
  irkki.print("Hello, " .. who .. "! You are " .. irkki.nick() .. " in " .. ctx.buffer .. " on " .. ctx.network)
end)
