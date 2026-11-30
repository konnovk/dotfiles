-- lualine: информативная строка состояния в цветах текущей темы.
vim.pack.add({
  "https://github.com/nvim-lualine/lualine.nvim",
})

local spinner_frames = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }

local function lsp_clients()
  local clients = vim.lsp.get_clients({ bufnr = 0, _uninitialized = true })
  if #clients == 0 then
    return ""
  end

  local names = {}
  local loading = false

  for _, client in ipairs(clients) do
    table.insert(names, client.name)
    loading = loading or not client.initialized
  end

  local icon
  if loading then
    local frame = math.floor(vim.uv.hrtime() / 100000000) % #spinner_frames + 1
    icon = spinner_frames[frame]
  else
    icon = require("nvim-web-devicons").get_icon_by_filetype(vim.bo.filetype, { default = false })
      or "󰒋"
  end

  return icon .. " " .. table.concat(names, ", ")
end

require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    icons_enabled = true,
    component_separators = { left = "│", right = "│" },
    section_separators = { left = "", right = "" },
    refresh = { statusline = 100 },
    disabled_filetypes = {
      statusline = { "NvimTree" },
    },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = {
      "branch",
      {
        "diff",
        symbols = { added = " ", modified = " ", removed = " " },
      },
    },
    lualine_c = {
      {
        "filename",
        symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" },
      },
      {
        "diagnostics",
        sources = { "nvim_lsp" },
        symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
      },
    },
    lualine_x = {
      lsp_clients,
      "encoding",
      "filetype",
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})
