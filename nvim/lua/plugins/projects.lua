-- Every ~/proj/<language>/<project> folder, whatever is inside it. A folder
-- directly in ~/proj that is a git repo itself counts as one project.
local function proj_dirs()
  local dirs = {}
  for _, top in ipairs(vim.fn.glob("~/proj/*/", false, true)) do
    if vim.uv.fs_stat(top .. ".git") then
      dirs[#dirs + 1] = vim.fs.normalize(top)
    else
      for _, dir in ipairs(vim.fn.glob(vim.fn.fnameescape(top) .. "*/", false, true)) do
        dirs[#dirs + 1] = vim.fs.normalize(dir)
      end
    end
  end
  return dirs
end

return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      sources = {
        projects = {
          dev = { "~/proj" },
          max_depth = 3,
          -- runs each time the picker opens, so new folders show up
          config = function(opts)
            opts.projects = proj_dirs()
          end,
        },
      },
    },
  },
  keys = {
    {
      "<leader>fo",
      function()
        local cmd = { "kdialog", "--getexistingdirectory", vim.fn.expand("~/proj") }
        vim.system(cmd, { text = true }, vim.schedule_wrap(function(res)
          local dir = vim.trim(res.stdout or "")
          if res.code ~= 0 or dir == "" then return end
          vim.cmd.tcd(vim.fn.fnameescape(dir))
          Snacks.picker.files({ cwd = dir })
        end))
      end,
      desc = "Open folder",
    },
  },
}
