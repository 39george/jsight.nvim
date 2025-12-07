---@diagnostic disable: need-check-nil

---@class JsightConfig
---@field cmd string           -- path to jsight binary
---@field args string[]        -- base arguments for jsight
---@field pattern string       -- autocmd pattern (e.g. "*.jsight")
---@field autostart boolean    -- enable BufWritePost linting
---@field severity integer?    -- vim.diagnostic severity override

local M = {}

local default_config = {
  cmd = "jsight", -- or "/usr/local/bin/jsight"
  args = { "doc", "html" }, -- jsight doc html <file>
  pattern = "*.jsight", -- or set to "*" and rely on ft
  autostart = true,
  severity = vim.diagnostic.severity.ERROR,
}

local config = vim.deepcopy(default_config)
local ns = vim.api.nvim_create_namespace("jsight")
local augroup

-- Parse output like:
-- JSight API parsing error at `spec.jsight` [8, 1]
-- Error message: invalid character 'N' at the directive beginning
local function parse_error(output)
  if type(output) == "table" then
    output = table.concat(output, "\n")
  end

  local line, col = output:match("%[(%d+),%s*(%d+)%]")
  local msg = output:match("Error message:%s*(.+)")
  if not line or not col then
    return nil
  end

  line = tonumber(line) - 1
  col = tonumber(col) - 1

  if not msg or msg == "" then
    msg = output
  end

  return {
    lnum = line,
    col = col,
    end_lnum = line,
    end_col = col + 1,
    severity = config.severity,
    source = "jsight",
    message = msg,
  }
end

---@param bufnr integer?
function M.lint(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local filename = vim.api.nvim_buf_get_name(bufnr)
  if filename == "" then
    return
  end

  -- clear previous diagnostics
  vim.diagnostic.reset(ns, bufnr)

  -- run jsight (synchronous, but usually very fast)
  local cmd = vim.list_extend({ config.cmd }, config.args)
  table.insert(cmd, filename)

  local output = vim.fn.systemlist(cmd)
  local code = vim.v.shell_error

  if code == 0 then
    return -- valid spec, no diagnostics
  end

  local diag = parse_error(output)
  if not diag then
    -- fallback: show raw error at top
    diag = {
      lnum = 0,
      col = 0,
      end_lnum = 0,
      end_col = 1,
      severity = config.severity,
      source = "jsight",
      message = table.concat(output, "\n"),
    }
  end

  vim.diagnostic.set(ns, bufnr, { diag }, {})
end

function M.clear(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  vim.diagnostic.reset(ns, bufnr)
end

local function setup_autocmds()
  if augroup then
    pcall(vim.api.nvim_del_augroup_by_id, augroup)
  end

  augroup = vim.api.nvim_create_augroup("JsightLint", { clear = true })

  if not config.autostart then
    return
  end

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = augroup,
    pattern = config.pattern,
    callback = function(args)
      M.lint(args.buf)
    end,
  })
end

---@param opts JsightConfig
function M.setup(opts)
  opts = opts or {}
  config = vim.tbl_deep_extend("force", default_config, opts)

  setup_autocmds()

  -- optional user command for manual use
  vim.api.nvim_create_user_command("JsightLint", function()
    M.lint(0)
  end, {})
end

return M
