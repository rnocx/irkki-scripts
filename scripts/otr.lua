--[[irkki
name = "otr"
version = "1.3"
description = "Controls OTR and Signal private conversations using Irkki's built-in encryption"
permissions = ["encryption"]
]]

-- Encryption and its plaintext-send guard belong to the core. Unloading this
-- script does not disable either. No private keys are ever stored in Lua.
if type(irkki.otr) ~= "function" then
  error("otr needs an Irkki build with the irkki.otr API and an OTR backend")
end

local usage = "/otr start [otr|signal]|status|verify <fingerprint or safety number>|trust|stop|off"

irkki.command("/otr", {
  usage = "start [otr|signal]|status|verify <fingerprint or safety number>|trust|stop|off",
  summary = "Control encryption in the selected private query; start signal needs a build with Signal support; trust marks the shown fingerprint or safety number verified; off allows plaintext",
}, function(args, ctx)
  local op, rest = args:match("^%s*(%S+)%s*(.-)%s*$")
  if not op then op, rest = "status", "" end
  if op ~= "start" and op ~= "status" and op ~= "verify" and op ~= "trust"
      and op ~= "stop" and op ~= "off" then
    irkki.print(usage)
    return
  end
  if op == "start" then
    rest = rest:lower()
    if rest ~= "" and rest ~= "otr" and rest ~= "signal" then
      irkki.print("Use /otr start for OTR, or /otr start signal to use the Signal protocol with this contact.")
      return
    end
  elseif op == "verify" then
    rest = rest:gsub("%s", "")
    local hex = (#rest == 40 or #rest == 112) and not rest:find("[^%x]")
    local digits = #rest == 60 and not rest:find("%D")
    if not hex and not digits then
      irkki.print("Compare the full fingerprint or safety number with your contact over another trusted channel, then /otr verify <40 or 112 hex digits for OTR, or the 60-digit safety number for Signal>.")
      return
    end
  elseif rest ~= "" then
    irkki.print(usage)
    return
  end
  local ok, err = pcall(irkki.otr, { network = ctx.network, name = ctx.buffer }, op, rest)
  if not ok then irkki.print(tostring(err)) end
end)
