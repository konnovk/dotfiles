-- blink.cmp: автодополнение из LSP, сниппетов, путей и открытых буферов.
-- LuaSnip раскрывает шаблоны, friendly-snippets предоставляет готовую коллекцию.
-- Горячие клавиши:
--   <Down> / <Up>   — следующий/предыдущий вариант
--   <Enter>         — подтвердить выбор
--   <C-n> / <C-p>   — следующий/предыдущий вариант
--   <C-y>           — подтвердить выбор
--   <C-e>           — закрыть меню
--   <C-space>       — открыть меню или документацию
--   <leader>tc      — включить/выключить автодополнение (по умолчанию выключено)
--   <Tab> / <S-Tab> — отключены
vim.pack.add({
  {
    src = "https://github.com/Saghen/blink.cmp",
    version = vim.version.range("1.*"),
  },
  {
    src = "https://github.com/L3MON4D3/LuaSnip",
    version = vim.version.range("2.*"),
  },
  "https://github.com/rafamadriz/friendly-snippets",
})

require("luasnip.loaders.from_vscode").lazy_load()

local luasnip = require("luasnip")
local fmt = require("luasnip.extras.fmt").fmt

-- В friendly-snippets есть pkgm для package main + func main, но нет
-- отдельного объявления пакета.
luasnip.add_snippets("go", {
  luasnip.snippet("package", fmt("package {}", { luasnip.insert_node(1, "main") })),
})

local completion_enabled = false

require("blink.cmp").setup({
  enabled = function()
    return completion_enabled
  end,
  keymap = {
    preset = "default",
    ["<Down>"] = { "select_next", "fallback" },
    ["<Up>"] = { "select_prev", "fallback" },
    ["<CR>"] = { "accept", "fallback" },
    ["<Tab>"] = false,
    ["<S-Tab>"] = false,
  },
  snippets = { preset = "luasnip" },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 300,
      window = {
        max_width = 60,
        max_height = 15,
        border = "rounded",
      },
    },
    list = {
      selection = {
        preselect = false,
        auto_insert = false,
      },
    },
  },
  fuzzy = { implementation = "prefer_rust" },
})

vim.keymap.set("n", "<leader>tc", function()
  completion_enabled = not completion_enabled
end, { desc = "Toggle completion" })

-- Одна общая настройка capabilities для языковых серверов.
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})
