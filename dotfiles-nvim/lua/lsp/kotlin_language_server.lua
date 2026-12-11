-- kotlin-language-server: языковой сервер для Kotlin.
-- Обеспечивает навигацию по коду, автодополнение, диагностику и другие возможности LSP.
-- Собственные горячие клавиши: нет; общие клавиши задаются в lua/lsp/init.lua.
vim.lsp.config("kotlin_language_server", {
  cmd = { "kotlin-language-server" },
  cmd_env = { JAVA_HOME = vim.env.JAVA21_HOME },
  filetypes = { "kotlin" },
  root_markers = {
    "settings.gradle.kts",
    "settings.gradle",
    "build.gradle.kts",
    "build.gradle",
    "pom.xml",
    "build.xml",
    ".git",
  },
})

vim.lsp.enable("kotlin_language_server")
