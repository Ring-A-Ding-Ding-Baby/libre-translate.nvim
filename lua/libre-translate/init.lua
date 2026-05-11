local M = {}

M.config = {
  default_source = "auto",
  default_target = "en",
  alternatives = 3,
  host = "http://localhost",
  port = 5000
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

function M.translate(source, target, text)
  local c = require('lcurl')
  local alternatives = M.config.alternatives
  local url = M.config.host .. ":" .. M.config.port .. '/translate'
  local v = vim.json
  local request_data = v.encode({
    format = 'text',
    source = source,
    target = target,
    q = text,
    alternatives = alternatives,
  })

  vim.system(
    { "curl", "-s", "-X POST",
      url,
      "-H",
      "Accept: application/json",
      "-H",
      "Content-Type: application/json",
      "-d",
      request_data
    }, { text = true }, function(obj)
      if obj.code ~= 0 then
        print(obj.stderr)
      end
      local stdout = obj.stdout
      local decoded = v.decode(stdout)
      if alternatives ~= 0 then
        print('Alternatives:')
        print(table.concat(decoded['alternatives'], '\n\n'))
        print('\nTranslated text:')
      end
      print(decoded['translatedText'])
    end
  )
end

function M.translate_command(opts)
  if opts.range == 0 then
    return
  end

  local default_target = M.config.default_target
  local args = opts.fargs
  local source = args[1]
  local target = args[2]
  local n = #args

  local s_start = vim.fn.getpos("'<")
  local s_end = vim.fn.getpos("'>")

  local lines = vim.fn.getregion(s_start, s_end);

  local text = table.concat(lines, '\n')
  if n == 0 then
    M.translate(M.config.default_source, default_target, text)
  elseif n == 1 then
    M.translate(args[1], default_target, text)
  else
    M.translate(args[1], args[2], text)
  end
end

return M
