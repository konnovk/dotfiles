-- Общая конфигурация LSP: горячие клавиши, диагностика и подключение серверов.
-- Пользовательские горячие клавиши:
--   gd           — перейти к определению (если сервер поддерживает эту возможность)
--   <leader>td   — включить/выключить текст диагностики
-- Стандартные горячие клавиши Neovim LSP:
--   K        — показать документацию для символа под курсором
--   grn      — переименовать символ
--   gra      — показать доступные действия с кодом (Normal/Visual)
--   grr      — показать ссылки на символ
--   gri      — перейти к реализации
--   gO       — показать список символов в текущем документе
--   <C-s>    — показать сигнатуру функции (Insert)
-- Автодополнение кода настраивается в lua/plugins/blink-cmp.lua.

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, {
      buffer = args.buf,
      desc = "Go to definition",
    })
  end,
})

local diagnostic_icons = {
  [vim.diagnostic.severity.ERROR] = vim.fn.nr2char(0xF057),
  [vim.diagnostic.severity.WARN] = vim.fn.nr2char(0xF071),
  [vim.diagnostic.severity.INFO] = vim.fn.nr2char(0xF05A),
  [vim.diagnostic.severity.HINT] = vim.fn.nr2char(0xF059),
}

local diagnostic_virtual_lines = {
  format = function(diagnostic)
    return string.format("%s %s", diagnostic_icons[diagnostic.severity], diagnostic.message)
  end,
}
local diagnostic_lines_enabled = false

vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = false,
  signs = { text = diagnostic_icons },
})

vim.keymap.set("n", "<leader>td", function()
  diagnostic_lines_enabled = not diagnostic_lines_enabled
  vim.diagnostic.config({
    virtual_lines = diagnostic_lines_enabled and diagnostic_virtual_lines or false,
  })
end, { desc = "Toggle diagnostic lines" })

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.go", "*.rs" },
  callback = function(args)
    vim.lsp.buf.format({
      bufnr = args.buf,
      async = false,
      timeout_ms = 2000,
    })
  end,
  desc = "Format Go and Rust files before saving",
})

require("lsp.gopls")
require("lsp.rust_analyzer")
require("lsp.lua_ls")
require("lsp.jdtls")
require("lsp.kotlin_language_server")

