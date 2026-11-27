vim.g.startup_directory = vim.fn.getcwd()

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
