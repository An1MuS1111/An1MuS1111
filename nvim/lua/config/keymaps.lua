-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Exit insert mode with jk or jj
vim.keymap.set("i", "jk", "<esc>", { desc = "Escape insert mode" })
vim.keymap.set("i", "jj", "<esc>", { desc = "Escape insert mode" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { noremap = true })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { noremap = true })

if vim.fn.has("linux") == 1 then
  vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete word backwards (Linux)" })
end

-- Neovide: zoom in/out with Ctrl +/-, reset with Ctrl 0
if vim.g.neovide then
  vim.g.neovide_scale_factor = vim.g.neovide_scale_factor or 1.0
  local function zoom(delta)
    vim.g.neovide_scale_factor = delta and vim.g.neovide_scale_factor * delta or 1.0
  end
  local modes = { "n", "i", "v", "t" }
  vim.keymap.set(modes, "<C-=>", function() zoom(1.1) end, { desc = "Zoom in (Neovide)" })
  vim.keymap.set(modes, "<C-+>", function() zoom(1.1) end, { desc = "Zoom in (Neovide)" })
  vim.keymap.set(modes, "<C-->", function() zoom(1 / 1.1) end, { desc = "Zoom out (Neovide)" })
  vim.keymap.set(modes, "<C-0>", function() zoom(nil) end, { desc = "Reset zoom (Neovide)" })

  -- Ctrl+/ opens an Alacritty popup on the project's tmux session (replaces LazyVim's built-in terminal)
  local function is_file(buf)
    return vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= ""
  end
  -- The current file or, from the explorer, dashboard etc., the last used one
  local function current_file()
    local buf = vim.api.nvim_get_current_buf()
    if is_file(buf) then return buf end
    local last, found = -1, nil
    for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if is_file(b.bufnr) and b.lastused > last then
        last, found = b.lastused, b.bufnr
      end
    end
    return found
  end
  -- After switching folder (project picker, :cd), that folder is the project
  -- until another file is opened
  local picked ---@type { dir: string, from: integer? }?
  local group = vim.api.nvim_create_augroup("neovide_term_project", { clear = true })
  vim.api.nvim_create_autocmd("DirChanged", {
    group = group,
    callback = function()
      if vim.v.event.changed_window then return end -- only moved to another window or tab
      picked = { dir = vim.fn.getcwd(), from = current_file() }
    end,
  })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(ev)
      if picked and is_file(ev.buf) and ev.buf ~= picked.from then picked = nil end
    end,
  })
  local function project_root()
    if picked then return vim.fs.root(picked.dir, ".git") or picked.dir end
    local buf = current_file() or vim.api.nvim_get_current_buf()
    return vim.fs.root(buf, ".git") or LazyVim.root({ buf = buf })
  end
  local function toggle_term()
    vim.system({ vim.fn.expand("~/.local/bin/neovide-term"), project_root() }, { detach = true })
  end
  vim.keymap.set(modes, "<C-/>", toggle_term, { desc = "Terminal popup (Neovide)" })
  vim.keymap.set(modes, "<C-_>", toggle_term, { desc = "which_key_ignore" })
end

-- if vim.fn.has("wsl") == 1 then
--   -- Force Ctrl + v to enter Visual Block mode (overriding any paste mappings)
--   vim.keymap.set("n", "<C-v>", "<C-v>", { desc = "Visual block mode" })
--   vim.keymap.set("v", "<C-v>", "<C-v>", { desc = "Visual block mode" })
-- end
