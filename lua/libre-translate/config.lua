local M = {}
M.options = {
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

return M
