local M = {}
local conf = require('libre-translate.config').options

local form_cmd = function(endpoint, body)
  return { "curl", "-s", "-X POST",
    conf.host .. ":" .. conf.port .. '/' .. endpoint,
    "-H", "Accept: application/json",
    "-H", "Content-Type: application/json",
    "-d",
    body
  }
end

function M.do_request(endpoint, body)
  local j = vim.json
  obj = vim.system(form_cmd(endpoint, j.encode(body)), { text = true }):wait()
  if obj.code ~= 0 then
    print(obj.stderr)
    return nil
  end
  return j.decode(obj.stdout)
end

function M.compute_width(rows)
  local display_width = 0
  for _, v in ipairs(rows) do
    display_width = math.max(display_width, vim.fn.strdisplaywidth(v))
  end
  return display_width
end

return M
