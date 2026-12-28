local eq = assert.are.same

describe("scanner state isolation and reset", function()
  it("parses a block comment cleanly in a new parser after an unterminated string", function()
    local bad = vim.treesitter.get_string_parser('local x = "unterminated', "lua")
    local bad_tree = bad:parse()[1]
    assert.is_truthy(bad_tree)

    local good = vim.treesitter.get_string_parser("--[[ hello ]]", "lua")
    local good_tree = good:parse()[1]
    assert.is_false(good_tree:root():has_error())
    eq("(program (comment))", good_tree:root():sexpr())
  end)

  it("parses a block string cleanly after an unterminated single-quoted string", function()
    local bad = vim.treesitter.get_string_parser("local x = 'unterminated", "lua")
    bad:parse()

    local good = vim.treesitter.get_string_parser("local y = [=[hello]=]", "lua")
    local good_tree = good:parse()[1]
    assert.is_false(good_tree:root():has_error())
  end)

  it("parses a level-0 block comment cleanly after an unterminated level-2 block string", function()
    local bad = vim.treesitter.get_string_parser("local x = [==[unterminated", "lua")
    bad:parse()

    local good = vim.treesitter.get_string_parser("--[[ hello ]]", "lua")
    local good_tree = good:parse()[1]
    assert.is_false(good_tree:root():has_error())
    eq("(program (comment))", good_tree:root():sexpr())
  end)

  it("recovers a block comment on the next line after an unterminated string", function()
    local parser = vim.treesitter.get_string_parser('local x = "unterminated\n--[[ hello ]]', "lua")
    local tree = parser:parse()[1]
    assert.is_truthy(tree:root():sexpr():find("%(comment%)"))
  end)

  it("resets scanner state when the same parser reparses a buffer", function()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { 'local x = "unterminated' })
    local parser = vim.treesitter.get_parser(buf, "lua")
    parser:parse()

    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "--[[ hello ]]" })
    local tree = parser:parse()[1]
    vim.api.nvim_buf_delete(buf, { force = true })

    assert.is_false(tree:root():has_error())
    eq("(program (comment))", tree:root():sexpr())
  end)
end)
