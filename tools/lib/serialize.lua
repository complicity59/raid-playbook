-- Deterministic Lua-table serializer for the generated Data.lua: arrays in order, map keys sorted.
local M = {}

local function isArray(t)
  local count = 0
  for _ in pairs(t) do
    count = count + 1
  end
  return count == #t
end

local function key(k)
  if type(k) == "string" and k:find("^[%a_][%w_]*$") then
    return k
  end
  return "[" .. string.format("%q", k) .. "]"
end

local function write(value, indent, out)
  local kind = type(value)
  if kind == "string" then
    out[#out + 1] = string.format("%q", value)
  elseif kind == "number" then
    out[#out + 1] = (value == math.floor(value)) and string.format("%d", value) or string.format("%.17g", value)
  elseif kind == "boolean" then
    out[#out + 1] = tostring(value)
  elseif kind == "table" then
    if next(value) == nil then
      out[#out + 1] = "{}"
      return
    end
    local inner = indent .. "  "
    out[#out + 1] = "{\n"
    if isArray(value) then
      for _, v in ipairs(value) do
        out[#out + 1] = inner
        write(v, inner, out)
        out[#out + 1] = ",\n"
      end
    else
      local keys = {}
      for k in pairs(value) do
        keys[#keys + 1] = k
      end
      table.sort(keys, function(a, b)
        return tostring(a) < tostring(b)
      end)
      for _, k in ipairs(keys) do
        out[#out + 1] = inner .. key(k) .. " = "
        write(value[k], inner, out)
        out[#out + 1] = ",\n"
      end
    end
    out[#out + 1] = indent .. "}"
  else
    error("cannot serialize a " .. kind)
  end
end

function M.serialize(value)
  local out = {}
  write(value, "", out)
  return table.concat(out)
end

return M
