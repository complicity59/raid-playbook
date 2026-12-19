-- Usage: lua tools/build.lua --content content --out dist --version v1 --interface 16001 [--examples]
-- Normally run through `make build`.
package.path = "./?.lua;" .. package.path

local Build = require("tools.lib.build")

local opts = { content = "content", out = "dist", version = "dev", interface = "16001", examples = false }
local i = 1
while i <= #arg do
  local flag = arg[i]
  if flag == "--examples" then
    opts.examples = true
  elseif flag:sub(1, 2) == "--" and opts[flag:sub(3)] ~= nil and arg[i + 1] then
    opts[flag:sub(3)] = arg[i + 1]
    i = i + 1
  else
    io.stderr:write("unknown argument: " .. flag .. "\n")
    os.exit(2)
  end
  i = i + 1
end

local ok, result = Build.run(opts)
if not ok then
  io.stderr:write("Content has " .. #result .. " problem(s):\n")
  for _, e in ipairs(result) do
    io.stderr:write("  " .. e .. "\n")
  end
  os.exit(1)
end

local bosses = 0
for _, raid in ipairs(result) do
  bosses = bosses + #raid.bosses
end
print(("Built %d raid(s), %d boss(es) -> %s/RaidPlaybook, %s/web"):format(#result, bosses, opts.out, opts.out))
