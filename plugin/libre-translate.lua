vim.api.nvim_create_user_command(
  'LibreTranslate',
  require('libre-translate').translate_command,
  { range = true, nargs = '*' }
)
