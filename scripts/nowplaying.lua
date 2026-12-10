--[[irkki
name = "nowplaying"
version = "1.0"
description = "/np shares the playing track; /np show previews media information locally"
permissions = ["media"]
]]

local pending = false
irkki.command("/np", { usage = "[show]", summary = "share the playing track (show: local preview)" },
  function(args, ctx)
    local option = args:match("^%s*(.-)%s*$"):lower()
    if option ~= "" and option ~= "show" then
      irkki.print("Usage: /np [show]")
      return
    end
    if option == "" and (ctx.network == "" or ctx.buffer == "" or ctx.buffer:lower() == "server") then
      irkki.print("Select a channel or query to send it to, or use /np show")
      return
    end
    if pending then
      irkki.print("nowplaying: query is already in progress")
      return
    end
    local target = { network = ctx.network, name = ctx.buffer }
    pending = true
    irkki.nowplaying(function(err, track)
      pending = false
      if err then
        irkki.print("nowplaying: " .. err)
        return
      end
      if not track or (not track.playing and option ~= "show") then
        irkki.print("Nothing is currently playing.")
        return
      end
      local text = track.title
      if track.artist ~= "" then text = track.artist .. " — " .. text end
      if track.album ~= "" then text = text .. " [" .. track.album .. "]" end
      text = (track.playing and "Now playing: " or "Paused: ") .. text
      if option == "show" then
        irkki.print(text)
      else
        irkki.send(target, text)
      end
    end)
  end)
