# LibreTranslate.nvim
A lightweight Neovim plugin for translating text using a self-hosted or public <a href="https://github.com/LibreTranslate/LibreTranslate">LibreTranslate API</a>.

It provides a simple interface for translating visual selections with optional alternative translations.

## Installation
With <a href="https://github.com/folke/lazy.nvim">folke/lazy.nvim</a>
```lua
{
  "Ring-A-Ding-Ding-Baby/libre-translate.nvim"
}
```

## Default configuration
```lua
{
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
```

## Keybindings
```lua
vim.keymap.set(
  'v', 'gt', ':LibreTranslate<CR>', { desc = 'LibreTranslate' }
)
vim.keymap.set(
  'v', 'gT', ':LibreTranslate --alts<CR>', { desc = 'LibreTranslate + Alternatives' }
)
```

## Usage
### Visual mode translation
```vim
:'<,'>LibreTranslate
```
### With alternatives
```vim
:'<,'>LibreTranslate --alts
```
Shows multiple translation variants based on `alternatives` config.

### Full CLI form (positional args)

The command supports positional arguments:
```vim
:'<,'>LibreTranslate source_lang target_lang --alts
```

Examples:
```vim
:'<,'>LibreTranslate es en --alts
:'<,'>LibreTranslate es de
:'<,'>LibreTranslate es --alts
:'<,'>LibreTranslate es
```

#### Fallback behavior
- If one arg passed -> uses first as source, then second defaults to `default_target`
- if two args passed -> uses first as source and second as target
- if both omitted -> config defaults for both
- `--alts` flag should always appear last, if such behavior is needed
