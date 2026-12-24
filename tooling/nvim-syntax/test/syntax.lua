-- Exercise the installed Vim syntax engine without an LSP overlay.
vim.opt.runtimepath:prepend(vim.env.MML_NVIM_PLUGIN or 'tooling/nvim-syntax')
vim.opt.swapfile = false
vim.cmd('syntax on')

local function read_fixtures(name)
  local lines = vim.fn.readfile('tooling/test/' .. name)
  return vim.json.decode(table.concat(lines, '\n'))
end

local function syntax_group(line, column)
  return vim.fn.synIDattr(vim.fn.synID(line, column, 1), 'name')
end

local fixtures = read_fixtures('constraint-highlighting.json')
local lines = {}
for _, fixture in ipairs(fixtures) do table.insert(lines, fixture.text) end
vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
vim.bo.filetype = 'mml'
vim.cmd('syntax sync fromstart')
for line, fixture in ipairs(fixtures) do
  for word, expected in pairs(fixture.words) do
    local offset = 1
    for _, keyword in ipairs(expected) do
      local start = assert(fixture.text:find(word, offset, true))
      local group = syntax_group(line, start)
      local is_keyword = group == 'mmlKeyword' or group == 'mmlWhere'
      assert(is_keyword == keyword, fixture.text .. ' at ' .. start .. ': ' .. group)
      offset = start + #word
    end
    assert(not fixture.text:find(word, offset, true), 'Unasserted occurrence: ' .. fixture.text)
  end
end
print('MML contextual constraint syntax passed.')

local numbers = read_fixtures('numeric-highlighting.json')
local groups = { double = 'mmlDouble', float = 'mmlFloat', integer = 'mmlNumber' }
for kind, values in pairs(numbers) do
  for _, value in ipairs(values) do
    local prefix = 'let n = '
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { prefix .. value .. ';' })
    for column = #prefix + 1, #prefix + #value do
      local group = syntax_group(1, column)
      if kind == 'notDouble' then
        assert(group ~= 'mmlDouble', value .. ' at ' .. column)
      else
        assert(group == groups[kind], value .. ' at ' .. column .. ': ' .. group)
      end
    end
  end
end

for _, name in ipairs({ 'f', 'id2' }) do
  for value, number_group in pairs({ ['.5D'] = 'mmlDouble', ['.5'] = 'mmlFloat' }) do
    local text = name .. value
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { text .. ';' })
    for column = 1, #text do
      local group = syntax_group(1, column)
      local expected = column <= #name and 'mmlIdentifier' or number_group
      assert(group == expected, text .. ' at ' .. column .. ': ' .. group)
    end
  end
end
print('MML numeric syntax passed.')
