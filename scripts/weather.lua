--[[irkki
name = "weather"
version = "1.1"
description = "/weather [place] fetches a one-line forecast from wttr.in"
permissions = ["net"]
hosts = ["wttr.in"]
]]

-- irkki.http returns at once; the function runs later with (err, response).
irkki.command("/weather", { usage = "[place]", summary = "one-line forecast" }, function(args)
  local place = args:gsub("[^%w%-]", "+")
  irkki.http("https://wttr.in/" .. place .. "?format=3", {}, function(err, res)
    if err then
      irkki.print("weather: " .. err)
    elseif res.status ~= 200 then
      irkki.print("weather: HTTP " .. res.status)
    else
      irkki.print((res.body:gsub("%s+$", "")))
    end
  end)
end)
