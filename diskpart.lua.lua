local fs = require("filesystem")
local term = require("term")

-- ---------- utils ----------
local function clear()
  term.clear()
  term.setCursor(1,1)
end

local function pause()
  io.write("\nPress Enter...")
  io.read()
end

local function input(prompt)
  io.write(prompt)
  return io.read()
end

-- ---------- disk detection ----------
local function getDisks()
  local disks = {}
  for d in fs.list("/mnt") do
    local path = "/mnt/" .. d
    if fs.isDirectory(path) then
      table.insert(disks, path)
    end
  end
  return disks
end

local function selectDisk(prompt)
  local disks = getDisks()
  if #disks == 0 then
    print("No disks found in /mnt")
    pause()
    return nil
  end

  print(prompt .. "\n")
  for i, d in ipairs(disks) do
    print(i .. ") " .. d)
  end

  local choice = tonumber(input("\nSelect disk: "))
  if not choice or not disks[choice] then
    print("Invalid selection.")
    pause()
    return nil
  end

  return disks[choice]
end

-- ---------- filesystem helpers ----------
local function copyRecursive(src, dst)
  if fs.isDirectory(src) then
    fs.makeDirectory(dst)
    for f in fs.list(src) do
      copyRecursive(
        fs.concat(src, f),
        fs.concat(dst, f)
      )
    end
  else
    fs.copy(src, dst)
  end
end

local function removeRecursive(path)
  if fs.isDirectory(path) then
    for f in fs.list(path) do
      removeRecursive(fs.concat(path, f))
    end
    fs.remove(path)
  else
    fs.remove(path)
  end
end

-- ---------- actions ----------
local function listDisk()
  clear()
  local disk = selectDisk("List contents of disk:")
  if not disk then return end

  clear()
  print("Contents of " .. disk .. ":\n")
  for f in fs.list(disk) do
    local full = fs.concat(disk, f)
    if fs.isDirectory(full) then
      print("[DIR]  " .. f)
    else
      print("       " .. f)
    end
  end
  pause()
end

local function copyDisk()
  clear()
  local src = selectDisk("Copy FROM disk:")
  if not src then return end

  clear()
  local dst = selectDisk("Copy TO disk:")
  if not dst then return end

  clear()
  for f in fs.list(src) do
    copyRecursive(
      fs.concat(src, f),
      fs.concat(dst, f)
    )
  end

  print("Disk copy complete.")
  pause()
end

local function moveDisk()
  clear()
  local src = selectDisk("Move FROM disk:")
  if not src then return end

  clear()
  local dst = selectDisk("Move TO disk:")
  if not dst then return end

  clear()
  for f in fs.list(src) do
    local srcPath = fs.concat(src, f)
    local dstPath = fs.concat(dst, f)
    copyRecursive(srcPath, dstPath)
    removeRecursive(srcPath)
  end

  print("Disk move complete.")
  pause()
end

local function formatDisk()
  clear()
  local disk = selectDisk("Format disk:")
  if not disk then return end

  clear()
  print("!!! THIS WILL ERASE EVERYTHING ON !!!")
  print(disk)
  local confirm = input("\nType YES to continue: ")

  if confirm ~= "YES" then
    print("Aborted.")
    pause()
    return
  end

  for f in fs.list(disk) do
    removeRecursive(fs.concat(disk, f))
  end

  print("Disk formatted.")
  pause()
end

-- ---------- main menu ----------
while true do
  clear()
  print("=== OpenComputers Disk Manager (Disk-only) ===\n")
  print("1) List disk contents")
  print("2) Copy disk → disk")
  print("3) Move disk → disk")
  print("4) Format disk")
  print("5) Exit\n")

  local c = input("> ")

  if c == "1" then listDisk()
  elseif c == "2" then copyDisk()
  elseif c == "3" then moveDisk()
  elseif c == "4" then formatDisk()
  elseif c == "5" then break
  end
end

clear()
print("Goodbye.")
