--[[irkki
name = "otr"
version = "1.2"
description = "Controls OTR private conversations using Irkki's built-in encryption"
permissions = ["encryption"]
]]

-- Encryption and its plaintext-send guard belong to the core. Unloading this
-- script does not disable either. No private keys are ever stored in Lua.
if type(irkki.otr) ~= "function" then
  error("otr needs an Irkki build with the irkki.otr API and an OTR backend")
end

local usage = "/otr start|status|verify <full fingerprint>|trust|stop|off"

irkki.command("/otr", {
  usage = "start|status|verify <full fingerprint>|trust|stop|off",
  summary = "Control OTR in the selected private query; trust marks the shown fingerprint verified; off allows plaintext",
}, function(args, ctx)
  local op, rest = args:match("^%s*(%S+)%s*(.-)%s*$")
  if not op then op, rest = "status", "" end
  if op ~= "start" and op ~= "status" and op ~= "verify" and op ~= "trust"
      and op ~= "stop" and op ~= "off" then
    irkki.print(usage)
    return
  end
  if op == "verify" then
    rest = rest:gsub("%s", "")
    if (#rest ~= 40 and #rest ~= 112) or rest:find("[^%x]") then
      irkki.print("Compare the full fingerprint with your contact over another trusted channel, then /otr verify <40 hex digits for v3 or 112 for v4>.")
      return
    end
  elseif rest ~= "" then
    irkki.print(usage)
    return
  end
  local ok, err = pcall(irkki.otr, { network = ctx.network, name = ctx.buffer }, op, rest)
  if not ok then irkki.print(tostring(err)) end
end)
