vim.opt.relativenumber = true
vim.opt.cursorline = true -- show the cursor line
vim.opt.cursorcolumn = true -- show the cursor column
vim.opt.mouse = "a" -- enable mouse
-- Sync unnamedplus with system clipboard
vim.opt.clipboard = "unnamedplus"

-- Use OSC 52 for yanking
local osc52 = require("vim.ui.clipboard.osc52")
local copy_plus = osc52.copy("+")
local copy_star = osc52.copy("*")
local copied = { ["+"] = {}, ["*"] = {} }
vim.g.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = function(lines, regtype)
      copied["+"] = { lines, regtype }
      copy_plus(lines, regtype)
    end,
    ["*"] = function(lines, regtype)
      copied["*"] = { lines, regtype }
      copy_star(lines, regtype)
    end,
  },
  -- Reads are blocked in Herdr Desktop; paste what was last copied in this
  -- session rather than stalling on an OSC 52 read. Paste from the host with
  -- Ctrl+Shift+V for content copied outside Neovim.
  paste = {
    ["+"] = function()
      return copied["+"]
    end,
    ["*"] = function()
      return copied["*"]
    end,
  },
}
vim.opt.smartcase = true -- ignores case for search unless a capital is used in search
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true -- spaces instead of tabs
vim.opt.number = true
vim.opt.textwidth = 80
vim.opt.scrolloff = 10
-- vim.opt.cmdheight = 2
vim.opt.showmode = false
vim.opt.numberwidth = 5 -- wider gutter
vim.opt.linebreak = true -- don't break words on wrap
vim.opt.autoindent = true -- copy indent to new lines (o / O / Enter)
vim.opt.smartindent = true -- fallback brace handling for filetypes without indentexpr
vim.opt.completeopt = "menuone,noselect" -- blink.cmp
-- vim.opt.completeopt = {"menuone", "longest", "preview"}
vim.opt.signcolumn = "yes" -- always show the signcolumn
vim.opt.termguicolors = true
-- Preview substitutions live, as you type!
vim.opt.inccommand = "split"
-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- spelling
vim.opt.spelllang = "en_gb,en_us"
vim.opt.mousemodel = "popup"
-- timeout for whichkey
vim.opt.timeoutlen = 500

vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3

vim.g.have_nerd_font = true

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Hide the fold column (LSP folds still work; use za/zM/zR to fold)
vim.opt.foldcolumn = "0"

-- Persistent undo: keep undo history across sessions
if vim.fn.has("persistent_undo") == 1 then
  local undodir = vim.fn.expand("~/.undodir")
  if vim.fn.isdirectory(undodir) == 0 then
    vim.fn.mkdir(undodir, "p", "0700")
  end
  vim.opt.undodir = undodir
  vim.opt.undofile = true
end

-- Give me some fenced codeblock goodness
vim.g.markdown_fenced_languages = {
  "html",
  "javascript",
  "javascriptreact",
  "typescript",
  "json",
  "css",
  "scss",
  "lua",
  "vim",
  "bash",
  "ts=typescript",
  "js=javascript",
}

-- highlight on yank
vim.api.nvim_create_autocmd({ "TextYankPost" }, {
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Vertically center document when entering insert mode
vim.api.nvim_create_autocmd({ "InsertEnter" }, {
  command = "norm zz",
})

-- detect mdx file and set file type to markdown
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = "*.mdx",
  command = "set filetype=markdown.mdx",
})

-- detect .env.local and set filetype to 'sh'
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = ".env.local",
  command = "set filetype=sh",
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    ---@diagnostic disable-next-line: undefined-field
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})
