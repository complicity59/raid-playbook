-- Boss icons and diagrams. Content holds PNGs; the website uses them as they are, and the addon gets TGA
-- copies (WoW can't load PNG from an addon) resized to fit and padded to power-of-two dimensions.
local Images = {}

-- Source limits: big enough for crisp 2x display, small enough to keep the site and addon light.
Images.MAX_SOURCE_SIDE = 1024
Images.MAX_SOURCE_BYTES = 400 * 1024
Images.MIN_ICON_SIDE = 32

local PNG_SIGNATURE = "\137PNG\r\n\26\n"

local function bigEndian32(s, at)
  local a, b, c, d = s:byte(at, at + 3)
  return ((a * 256 + b) * 256 + c) * 256 + d
end

-- Width, height and byte size of a PNG, or nil plus a reason.
function Images.inspectPng(path)
  local f = io.open(path, "rb")
  if not f then
    return nil, "file not found"
  end
  local header = f:read(24) or ""
  local bytes = f:seek("end")
  f:close()
  if header:sub(1, 8) ~= PNG_SIGNATURE or header:sub(13, 16) ~= "IHDR" then
    return nil, "not a PNG file"
  end
  return { width = bigEndian32(header, 17), height = bigEndian32(header, 21), bytes = bytes }
end

-- Problems with a source image for `kind` ("icon" or "diagram"); an empty list when it's fine.
function Images.check(info, kind)
  local problems = {}
  if info.width > Images.MAX_SOURCE_SIDE or info.height > Images.MAX_SOURCE_SIDE then
    problems[#problems + 1] = ("is %dx%d; the limit is %dx%d"):format(
      info.width,
      info.height,
      Images.MAX_SOURCE_SIDE,
      Images.MAX_SOURCE_SIDE
    )
  end
  if info.bytes > Images.MAX_SOURCE_BYTES then
    problems[#problems + 1] = ("is %d KB; the limit is %d KB (flat-color diagrams compress best)"):format(
      math.ceil(info.bytes / 1024),
      Images.MAX_SOURCE_BYTES / 1024
    )
  end
  if kind == "icon" and (info.width < Images.MIN_ICON_SIDE or info.height < Images.MIN_ICON_SIDE) then
    problems[#problems + 1] = ("is too small for an icon; use at least %dx%d"):format(
      Images.MIN_ICON_SIDE,
      Images.MIN_ICON_SIDE
    )
  end
  return problems
end

local function nextPowerOfTwo(n)
  local p = 1
  while p < n do
    p = p * 2
  end
  return p
end

-- Display size (shared by both UIs) and the addon texture canvas for a diagram: scaled down to fit
-- maxWidth x maxHeight, never up, then padded to power-of-two sides. right/bottom are the texture
-- coordinates of the picture inside the canvas.
function Images.planDiagram(info, maxWidth, maxHeight)
  local scale = math.min(1, maxWidth / info.width, maxHeight / info.height)
  local width = math.max(1, math.floor(info.width * scale + 0.5))
  local height = math.max(1, math.floor(info.height * scale + 0.5))
  local canvasWidth, canvasHeight = nextPowerOfTwo(width), nextPowerOfTwo(height)
  return {
    width = width,
    height = height,
    canvasWidth = canvasWidth,
    canvasHeight = canvasHeight,
    right = width / canvasWidth,
    bottom = height / canvasHeight,
  }
end

local function quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function run(command)
  local ok = os.execute(command .. " >/dev/null 2>&1")
  return ok == 0 or ok == true
end

function Images.haveConverter()
  return run("command -v magick")
end

-- Write a 32-bit uncompressed TGA. Icons are scaled to fit inside a size x size square, padded and never
-- cropped, so non-square portraits keep their whole picture (the web does the same with object-fit: contain).
-- Diagrams are resized to the plan and padded with transparency to the canvas (top-left aligned, matching
-- the texture coords).
-- Rows are stored bottom-up (the classic TGA layout): -flip reorders them and -orient marks the file so.
function Images.writeIconTga(src, dest, size)
  local geometry = size .. "x" .. size
  local command = "magick %s +repage -strip -resize %s -gravity center -background none -extent %s"
    .. " -alpha on -flip -orient bottom-left -compress None TGA:%s"
  return run(command:format(quote(src), geometry, geometry, quote(dest)))
end

function Images.writeDiagramTga(src, dest, plan)
  local command = "magick %s +repage -strip -resize %dx%d! -gravity northwest -background none -extent %dx%d"
    .. " -alpha on -flip -orient bottom-left -compress None TGA:%s"
  return run(command:format(quote(src), plan.width, plan.height, plan.canvasWidth, plan.canvasHeight, quote(dest)))
end

-- Width, height and bits per pixel from a TGA header (for tests).
function Images.inspectTga(path)
  local f = assert(io.open(path, "rb"))
  local header = f:read(18)
  f:close()
  local w1, w2, h1, h2, bpp = header:byte(13, 17)
  return { width = w1 + w2 * 256, height = h1 + h2 * 256, bpp = bpp }
end

return Images
