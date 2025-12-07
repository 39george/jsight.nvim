# jsight.nvim

Plugin can provide diagnostics for jsight files, make sure you have `jsight-cli` installed.

<img width="1920" height="1155" alt="Screenshot-2025-12-07_12:38:45" src="https://github.com/user-attachments/assets/60d3b6de-2c45-4186-be48-96c0f954848c" />

Installation with `lazy.nvim`:

```lua
{
  "39george/jsight.nvim",
  ft = { "jsight" },
  opts = {
      cmd = "jsight", -- or "/usr/local/bin/jsight"
      args = { "doc", "html" },
      pattern = "*.jsight",
      autostart = true,
      severity = vim.diagnostic.severity.ERROR,
    },
}
```
