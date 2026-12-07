--[[irkki
name = "slap"
version = "1.1"
description = "/slap nick: the classic trout. Add your own aliases in the table below"
]]

-- Each alias becomes a /command. $1 is the first word you type after it, and
-- $* is everything. The text is sent as an action, like /me.
local aliases = {
  slap = { "slaps $1 around a bit with a large trout",
           "slaps $1 with a wet haddock",
           "slaps $1 with a rubber chicken" },
  hug  = { "hugs $1" },
}

for name, lines in pairs(aliases) do
  irkki.command("/" .. name, { usage = "nick", summary = "action: " .. lines[1]:gsub("%$%*?%d?", "…") },
    function(args, ctx)
      if args == "" then
        irkki.print("Usage: /" .. name .. " nick")
        return
      end
      -- Step through the list: the count survives restarts in the script's store.
      local n = (irkki.store.get(name) or 0) + 1
      irkki.store.set(name, n)
      local text = lines[(n - 1) % #lines + 1]
      text = text:gsub("%$%*", args):gsub("%$1", ctx.argv[1])
      irkki.action({ network = ctx.network, name = ctx.buffer }, text)
    end)
end
