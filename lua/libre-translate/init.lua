local M = {}

local getpos = vim.fn.getpos
local getregion = vim.fn.getregion
local create_buf = vim.api.nvim_create_buf
local set_lines = vim.api.nvim_buf_set_lines
local open_win = vim.api.nvim_open_win

M.config = {
  default_source = "auto",
  default_target = "en",
  alternatives = 3,
  host = "http://localhost",
  port = 5000,
  window = {
    relative = 'cursor',
    style = 'minimal',
    row = 0,
    col = 0,
  }
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

function M.translate(show_alts, source, target, text)
  local c = M.config
  local j = vim.json
  local body = j.encode({
    format = 'text',
    source = source,
    target = target,
    q = text,
    alternatives = c.alternatives,
  })
  vim.system(
    { "curl", "-s", "-X POST",
      c.host .. ":" .. c.port .. '/translate',
      "-H", "Accept: application/json",
      "-H", "Content-Type: application/json",
      "-d",
      body
    }, { text = true }, function(obj)
      if obj.code ~= 0 then
        print(obj.stderr)
      end
      vim.schedule(function()
        local decoded = j.decode(obj.stdout)
        local result = {}
        local delimiter_pos = 0

        local api_err = decoded['error']
        if api_err ~= nil then
          print("API ERR: " .. api_err)
          return
        end

        local rows = vim.split(decoded['translatedText'], '\n')
        vim.list_extend(result, rows)
        delimiter_pos = #result + 1

        local do_alts = show_alts and c.alternatives ~= 0 and decoded['alternatives'] ~= nil

        if do_alts then
          local alts = decoded['alternatives']
          for i, v in pairs(alts) do
            vim.list_extend(
              result,
              vim.split(v, '\n')
            )
            if i ~= #alts then
              table.insert(result, '')
            end
          end
        end

        local win_width = compute_width(result)
        if do_alts then
          local separator = string.rep("╌", win_width)
          table.insert(result, delimiter_pos, separator)
        end

        local buf = create_buf(false, true)
        set_lines(buf, 0, -1, false, result)

        local cp = vim.deepcopy(c.window)
        cp.width = win_width
        cp.height = #result
        open_win(buf, true, cp)
      end)
    end
  )
end

function compute_width(rows)
  local display_width = 0
  for _, v in ipairs(rows) do
    display_width = math.max(display_width, vim.fn.strdisplaywidth(v))
  end
  return display_width
end

function M.translate_command(opts)
  local c = M.config
  if opts.range == 0 then
    return
  end
  local show_alts = false
  local args = opts.fargs

  if args[#args] == '--alts' then
    show_alts = true
    args = vim.list_slice(args, 1, #args - 1)
  end

  local n = #args

  local source = args[1]
  local target = args[2]

  local text = table.concat(getregion(getpos("'<"), getpos("'>")), '\n')
  if n == 0 then
    M.translate(show_alts, c.default_source, c.default_target, text)
  elseif n == 1 then
    M.translate(show_alts, args[1], c.default_target, text)
  else
    M.translate(show_alts, args[1], args[2], text)
  end
end

return M
