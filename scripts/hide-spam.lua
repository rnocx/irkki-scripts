--[[irkki
name = "hide-spam"
version = "1.1"
description = "Hides lines containing words from a list, and squeezes runs of spaces"
]]

local blocked = { "free followers", "cheap watches" }

irkki.on("message", function(ev)
  if ev.self then return end
  local lower = ev.text:lower()
  for _, word in ipairs(blocked) do
    if lower:find(word, 1, true) then
      return false -- hide the line
    end
  end
  -- A string result replaces the text: "so    good" becomes "so good".
  local short = ev.text:gsub("  +", " ")
  if short ~= ev.text then return short end
end)
