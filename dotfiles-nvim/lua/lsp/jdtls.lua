-- jdtls: языковой сервер для Java.
-- Lombok подключается как Java-агент для поддержки генерируемых им методов.
vim.lsp.config("jdtls", {
  cmd = {
    "jdtls",
    "--jvm-arg=-javaagent:" .. vim.fn.expand("~/.local/bin/lombok.jar"),
  },
  filetypes = { "java" },
  init_options = {
    extendedClientCapabilities = {
      classFileContentsSupport = true,
    },
  },
  root_markers = {
    "mvnw",
    "gradlew",
    "pom.xml",
    "build.gradle",
    "build.gradle.kts",
    "settings.gradle",
    "settings.gradle.kts",
    ".git",
  },
})

vim.lsp.enable("jdtls")

-- Код библиотек JDTLS отдаёт через jdt:// URI. Загружаем его содержимое
-- отдельным запросом, чтобы переходы к определениям работали и вне проекта.
vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = "jdt://*",
  callback = function(args)
    local source_buf = vim.fn.bufnr("#", -1)
    local client = source_buf >= 0
        and vim.lsp.get_clients({ bufnr = source_buf, name = "jdtls" })[1]
      or vim.lsp.get_clients({ name = "jdtls" })[1]

    if not client then
      vim.notify("JDTLS is not running", vim.log.levels.ERROR)
      return
    end

    local response = client:request_sync(
      "java/classFileContents",
      { uri = args.match },
      5000,
      args.buf
    )

    if not response or response.err or type(response.result) ~= "string" then
      local message = response and response.err and response.err.message
        or "JDTLS returned no class file contents"
      vim.notify(message, vim.log.levels.ERROR)
      return
    end

    local content = response.result:gsub("\r\n", "\n")
    local lines = vim.split(content, "\n", { plain = true })
    vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, lines)

    vim.bo[args.buf].buftype = "nofile"
    vim.bo[args.buf].swapfile = false
    vim.bo[args.buf].filetype = "java"
    vim.bo[args.buf].modifiable = false
    vim.bo[args.buf].modified = false

    -- Сохраняем навигацию и другие возможности LSP внутри кода библиотеки.
    vim.lsp.buf_attach_client(args.buf, client.id)
  end,
})
