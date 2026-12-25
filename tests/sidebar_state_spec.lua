local Sidebar = require("avante.sidebar")

describe("Sidebar state spinner", function()
  local bufnr, winid, sidebar

  before_each(function()
    bufnr = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { "one", "two", "three" })
    winid = vim.api.nvim_open_win(bufnr, false, {
      relative = "editor",
      row = 0,
      col = 0,
      width = 40,
      height = 10,
      style = "minimal",
    })
    sidebar = setmetatable({
      containers = { result = { bufnr = bufnr, winid = winid } },
      current_state = "generating",
      state_spinner_chars = { "a", "b" },
      thinking_spinner_chars = { "c" },
      state_spinner_idx = 1,
    }, { __index = Sidebar })
  end)

  after_each(function()
    sidebar:clear_state()
    vim.api.nvim_win_close(winid, true)
    vim.api.nvim_buf_delete(bufnr, { force = true })
  end)

  it("keeps one frame timer when the state is rendered again before it fires", function()
    sidebar:render_state()
    local first = sidebar.state_timer
    sidebar:render_state()
    local second = sidebar.state_timer

    assert.is_true(first:is_closing())
    assert.is_true(second:is_active())

    sidebar:clear_state()
    assert.is_nil(sidebar.state_timer)
    assert.is_true(second:is_closing())
  end)
end)
