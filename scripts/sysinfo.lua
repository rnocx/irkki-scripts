--[[irkki
name = "sysinfo"
version = "1.0"
description = "/sysinfo [show] shares OS, CPU, GPU, RAM and uptime; show previews locally"
permissions = ["sysinfo"]
]]

-- Collection runs in the client, using the same API on macOS, Linux and Windows.
-- Keep the original destination even if you switch buffers while it runs.
local pending = false
irkki.command("/sysinfo", { usage = "[show]", summary = "share system information (show: local preview)" },
  function(args, ctx)
    local option = args:match("^%s*(.-)%s*$"):lower()
    if option ~= "" and option ~= "show" then
      irkki.print("Usage: /sysinfo [show]")
      return
    end
    if option == "" and (ctx.network == "" or ctx.buffer == "" or ctx.buffer:lower() == "server") then
      irkki.print("Select a channel or query to send it to, or use /sysinfo show")
      return
    end
    if pending then
      irkki.print("sysinfo: collection is already in progress")
      return
    end
    local target = { network = ctx.network, name = ctx.buffer }
    pending = true
    irkki.sysinfo(function(err, summary)
      pending = false
      if err then
        irkki.print("sysinfo: " .. err)
      elseif option == "show" then
        irkki.print(summary)
      else
        irkki.send(target, summary)
      end
    end)
  end)
