-- Strudel (https://strudel.cc) live coding via strudel.nvim.
-- Open a *.str / *.std file, then \l to launch the browser and \u (or <C-CR>) to evaluate.

local function find_browser()
  local candidates = {
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser",
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
  }
  for _, name in ipairs({ "chromium", "chromium-browser", "google-chrome", "google-chrome-stable", "brave" }) do
    local path = vim.fn.exepath(name)
    if path ~= "" then
      table.insert(candidates, path)
    end
  end
  for _, path in ipairs(candidates) do
    if vim.fn.executable(path) == 1 then
      return path
    end
  end
end

local strudel = require("strudel")
local browser_data_dir = "~/.cache/strudel-nvim/"
strudel.setup({
  browser_exec_path = find_browser(),
  browser_data_dir = browser_data_dir,
  update_on_save = true,
})

-- strudel-highlight.nvim (in development, loaded from its checkout when present):
-- highlights the parts of the code that are currently playing.
local highlight_dev_dir = vim.fn.expand("~/non-work/strudl_neovim")
if vim.fn.isdirectory(highlight_dev_dir .. "/lua/strudel-highlight") == 1 then
  vim.opt.runtimepath:append(highlight_dev_dir)
  require("strudel-highlight").setup({ browser_data_dir = browser_data_dir })
end

-- strudel.nvim marks *.str / *.std as javascript; use a dedicated filetype instead
-- so strudel snippets/keymaps don't leak into regular JS buffers.
vim.filetype.add({ extension = { str = "strudel", std = "strudel" } })
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.str", "*.std" },
  callback = function(args)
    vim.bo[args.buf].filetype = "strudel"
  end,
})
vim.treesitter.language.register("javascript", "strudel")

vim.api.nvim_create_autocmd("FileType", {
  pattern = "strudel",
  callback = function(args)
    local buf = args.buf
    vim.bo[buf].commentstring = "// %s"
    vim.bo[buf].shiftwidth = 2
    vim.bo[buf].tabstop = 2
    vim.bo[buf].expandtab = true
    if not pcall(vim.treesitter.start, buf, "javascript") then
      vim.bo[buf].syntax = "javascript"
    end

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "Strudel: " .. desc })
    end
    map("n", "<localleader>l", strudel.launch, "launch")
    map("n", "<localleader>q", strudel.quit, "quit")
    map("n", "<localleader>t", strudel.toggle, "toggle play/stop")
    map("n", "<localleader>u", strudel.update, "update (evaluate)")
    map("n", "<localleader>s", strudel.stop, "stop")
    map("n", "<localleader>b", strudel.set_buffer, "sync this buffer")
    map("n", "<localleader>x", strudel.execute, "sync this buffer + update")
    map("n", "<localleader>h", "<cmd>StrudelHighlightToggle<CR>", "toggle playing highlights")
    -- Same as the Strudel web editor: Ctrl-Enter evaluates, Ctrl-. stops
    map({ "n", "i" }, "<C-CR>", strudel.update, "update (evaluate)")
    map({ "n", "i" }, "<C-.>", strudel.stop, "stop")
  end,
})
