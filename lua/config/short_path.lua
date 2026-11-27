-- Shorten a path in the middle (macOS-style), never cutting the file name:
--   src/components/integrations/modal/index.ts -> src/comp…/modal/index.ts
-- Used by the statusline (plugins/mini.lua).
return function(path, max)
  local len = vim.fn.strchars(path)
  if len <= max then return path end
  local tail = vim.fn.fnamemodify(path, ':t')
  local dir = vim.fn.strcharpart(path, 0, len - vim.fn.strchars(tail))
  local keep = max - vim.fn.strchars(tail) - 1 -- room left for the directory part, minus the …
  if keep < 4 then return tail end
  local head = math.ceil(keep / 2)
  return vim.fn.strcharpart(dir, 0, head) .. '…' .. vim.fn.strcharpart(dir, vim.fn.strchars(dir) - (keep - head)) .. tail
end
