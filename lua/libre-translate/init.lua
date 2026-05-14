local M = {}

local get_pos = vim.fn.getpos
local get_region = vim.fn.getregion
local create_buf = vim.api.nvim_create_buf
local set_lines = vim.api.nvim_buf_set_lines
local open_win = vim.api.nvim_open_win

local config = require('libre-translate.config').options

function M.setup(opts)
  config = vim.tbl_deep_extend("force", config, opts or {})
end

function M.translate(show_alts, source, target, text)
  local utils = require('libre-translate.utils')

  local body_t = {
    format = 'text',
    source = source,
    target = target,
    q = text,
  }

  if show_alts then
    body_t['alternatives'] = config.alternatives
  end
  local response = utils.do_request('translate', body_t)
  if response == nil then
    return
  end
  local delimiter_pos = 0

  local api_err = response['error']
  if api_err ~= nil then
    print("API ERR: " .. api_err)
    return
  end

  local rows = vim.split(response['translatedText'], '\n')
  local result = {}
  vim.list_extend(result, rows)
  delimiter_pos = #result + 1

  local do_alts = response['alternatives'] ~= nil and show_alts
  if do_alts then
    local alts = response['alternatives']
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

  local win_width = utils.compute_width(result)
  if do_alts then
    local separator = string.rep("╌", win_width)
    table.insert(result, delimiter_pos, separator)
  end

  local buf = create_buf(false, true)
  set_lines(buf, 0, -1, false, result)

  local cp = vim.deepcopy(config.window)
  cp.width = win_width
  cp.height = #result
  open_win(buf, true, cp)
end

function M.translate_command(opts)
  if opts.range == 0 then
    return
  end
  local show_alts = false
  local args = opts.fargs

  if args[#args] == '--alts' then
    show_alts = config.alternatives <= 0 and false or true
    args = vim.list_slice(args, 1, #args - 1)
  end

  local n = #args

  local source = args[1]
  local target = args[2]

  local text = table.concat(get_region(get_pos("'<"), get_pos("'>")), '\n')
  if n == 0 then
    M.translate(show_alts, config.default_source, config.default_target, text)
  elseif n == 1 then
    M.translate(show_alts, args[1], config.default_target, text)
  else
    M.translate(show_alts, args[1], args[2], text)
  end
end

return M
