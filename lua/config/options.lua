-- Editor defaults ported from the previous config; only non-default behaviour is kept.
local o, opt = vim.o, vim.opt

-- Messages: quiet file/edit notices but keep truncation and no swap noise.
o.shortmess = "tAoOTfFscW"

-- Timings.
o.updatetime = 300
o.timeout = true
o.timeoutlen = 500
o.ttimeoutlen = 10

-- Splits and buffer switching.
o.splitkeep = "screen"
o.splitbelow = true
o.splitright = true
o.eadirection = "hor"
o.switchbuf = "useopen,uselast"
opt.fillchars = {
    eob = " ",
    horiz = "━",
    horizup = "┻",
    horizdown = "┳",
    vert = "┃",
    vertleft = "┫",
    vertright = "┣",
    fold = " ",
    foldopen = "",
    foldsep = " ",
    foldclose = "",
}

-- Diff: vertical, aligned and whitespace-insensitive.
opt.diffopt:append({
    "vertical",
    "iwhite",
    "hiddenoff",
    "foldcolumn:0",
    "context:4",
    "algorithm:histogram",
    "indent-heuristic",
    "linematch:60",
})

-- Formatting: no hard wrapping, continue comments, keep numbered lists.
o.formatoptions = "12qcrnjlv"

-- Folds and cursor.
o.foldlevelstart = 999
o.foldcolumn = "0"
o.cursorline = true
o.cursorlineopt = "both"

-- Grep with ripgrep when available.
if vim.fn.executable("rg") == 1 then
    o.grepprg = [[rg --glob "!.git" --no-heading --vimgrep --follow $*]]
    opt.grepformat:append({ "%f:%l:%c:%m" })
end

-- Command-line completion.
o.wildcharm = ("\t"):byte()
o.wildmode = "list:full"
o.wildignorecase = true
opt.wildignore:append({
    "*.aux",
    "*.out",
    "*.toc",
    "*.o",
    "*.obj",
    "*.dll",
    "*.jar",
    "*.pyc",
    "*.rbc",
    "*.class",
    "*.gif",
    "*.ico",
    "*.jpg",
    "*.jpeg",
    "*.png",
    "*.avi",
    "*.wav",
    "*.swp",
    ".lock",
    ".DS_Store",
    "tags.lock",
})
o.wildoptions = "pum,fuzzy"

-- Display.
o.conceallevel = 2
o.breakindentopt = "sbr"
o.linebreak = true
o.signcolumn = "yes:4"
o.ruler = false
o.cmdheight = 0
o.showbreak = "↪ "
o.list = true
opt.listchars = {
    tab = "│ ",
    extends = "›",
    precedes = "‹",
}

-- Indentation.
o.wrap = false
o.textwidth = 80
o.autoindent = true
o.shiftround = true
o.expandtab = true
o.tabstop = 4
o.shiftwidth = 2

-- UI.
o.pumheight = 15
o.confirm = true
opt.completeopt = { "menuone", "noselect" }
o.autowriteall = true
opt.clipboard = "unnamedplus"
-- SSH with no local clipboard tool: use nvim's built-in OSC52 provider.
if vim.env.SSH_TTY and vim.fn.executable("wl-copy") == 0 then
    vim.g.clipboard = "osc52"
end
o.laststatus = 3
o.termguicolors = true
o.guifont = "CartographCF Nerd Font Mono:h14,codicon"

-- Emoji are rendered double-width by default, which breaks the grid.
o.emoji = false

-- Cursor shapes per mode, no blinking except in replace/insert.
opt.guicursor = {
    "n-v-c-sm:block-Cursor",
    "i-ci-ve:ver25-iCursor",
    "r-cr-o:hor20-Cursor",
    "a:blinkon0",
}

-- Window title.
o.title = true
o.titlelen = 70

-- Sessions and views: no folds (created dynamically), keep window placement.
o.showmode = false
opt.sessionoptions = {
    "globals",
    "buffers",
    "curdir",
    "winpos",
    "winsize",
    "help",
    "tabpages",
    "terminal",
}
opt.viewoptions = { "cursor", "folds" }
o.virtualedit = "block"

-- Jumplist behaves like a browser history stack.
opt.jumpoptions = { "stack" }

-- No backups or swap files; persistent undo instead.
o.backup = false
o.undofile = true
o.swapfile = false
o.autoread = true
o.shada = o.shada .. ",:1000"

-- Search.
o.ignorecase = true
o.smartcase = true
o.wrapscan = true
o.scrolloff = 999
o.sidescrolloff = 10
o.sidescroll = 1

-- Spelling.
opt.spellsuggest:prepend("12")
opt.spelloptions:append({ "camel", "noplainbuffer" })
o.spellcapcheck = ""

-- Mouse.
o.mousefocus = true
o.mousemoveevent = true
opt.mousescroll = { "ver:1", "hor:6" }
