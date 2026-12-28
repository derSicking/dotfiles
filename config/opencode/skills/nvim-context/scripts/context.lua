-- Read-only snapshot of the editor state, returned as JSON.
local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
local cur = vim.api.nvim_win_get_cursor(win)
local mode = vim.fn.mode()
local out = {
  cwd = vim.fn.getcwd(),
  file = vim.api.nvim_buf_get_name(buf),
  filetype = vim.bo[buf].filetype,
  buftype = vim.bo[buf].buftype,
  modified = vim.bo[buf].modified,
  line_count = vim.api.nvim_buf_line_count(buf),
  mode = mode,
  cursor = { line = cur[1], col = cur[2] + 1, text = vim.api.nvim_get_current_line() },
  visible = { vim.fn.line("w0"), vim.fn.line("w$") },
}
local function region(a, b, kind)
  local ok, lines = pcall(vim.fn.getregion, a, b, { type = kind })
  return { type = kind, from = math.min(a[2], b[2]), to = math.max(a[2], b[2]), text = ok and lines or nil }
end
if mode == "v" or mode == "V" or mode == "\22" then
  out.selection = region(vim.fn.getpos("v"), vim.fn.getpos("."), mode)
else
  local a, b = vim.fn.getpos("'<"), vim.fn.getpos("'>")
  if a[2] > 0 and vim.fn.visualmode() ~= "" then
    out.last_selection = region(a, b, vim.fn.visualmode())
  end
end
out.windows = {}
for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
  local b = vim.api.nvim_win_get_buf(w)
  if vim.api.nvim_win_get_config(w).relative == "" then
    table.insert(out.windows, { current = w == win, file = vim.api.nvim_buf_get_name(b),
      buftype = vim.bo[b].buftype, modified = vim.bo[b].modified, line = vim.api.nvim_win_get_cursor(w)[1] })
  end
end
if out.modified then
  -- Disk is stale: include what is actually on screen.
  out.visible_text = vim.api.nvim_buf_get_lines(buf, out.visible[1] - 1, out.visible[2], false)
end
return vim.json.encode(out)
