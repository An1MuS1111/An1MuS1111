return {
  "folke/snacks.nvim",
  opts = {
    picker = { sources = { projects = { dev = { "~/proj" }, max_depth = 3 } } },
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
