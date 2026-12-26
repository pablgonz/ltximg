--[[
  ** Build config for ltximg using l3build **
--]]

-- Identification
module  = "ltximg"
scriptv = "2.2"
scriptd = "2026-11-27"
ctanpkg = module
ctanzip = ctanpkg.."-"..scriptv

-- Configuration of files for build and installation
maindir        = "."
docfiledir     = "./doc"
docfiles       = {"ltximg-doc.tex"}
textfiles      = {"README.md"}
sourcefiledir  = "./script"
sourcefiles    = {"ltximg-doc.tex", "ltximg-doc.pdf", "ltximg.pl", "ltximg.1", "ltximg.man1.pdf" }
installfiles   = {"*.*"}
scriptfiles    = {"*.pl"}
scriptmanfiles = {"ltximg.1", "ltximg.man1.pdf"}

tdslocations  = {
  "doc/support/ltximg/ltximg-doc.pdf",
  "doc/support/ltximg/ltximg-doc.tex",
  "doc/support/ltximg/README.md",
  "doc/man/man1/ltximg.1",
  "doc/man/man1/ltximg.man1.pdf",
  "scripts/ltximg/ltximg.pl",
}

-- Clean files
cleanfiles = {
  ctanzip..".curlopt",
  ctanzip..".zip",
}

-- For CTAN distribution
flatten = true
packtdszip = false

-- Update date and version
tagfiles = {"ltximg-doc.tex", "README.md", "ltximg.pl", "ltximg.1"}

function update_tag(file, content, tagname, tagdate)
  if string.match(file, "%.tex$") then
    content = string.gsub(content,
                          "\\def\\fileversion{.-}",
                          "\\def\\fileversion{"..scriptv.."}")
    content = string.gsub(content,
                          "\\def\\filedate{.-}",
                          "\\def\\filedate{"..scriptd.."}")
  end
  if string.match(file, "README.md$") then
    content = string.gsub(content,
                          "Release v%d+.%d+%a* \\%[%d%d%d%d%-%d%d%-%d%d\\%]",
                          "Release v"..scriptv.." \\["..scriptd.."\\]")
   content = string.gsub(content,
                          "version %((.-)%)",
                          "version ("..scriptv..")")
  end
  if string.match(file, "ltximg%.1$") then
    content = string.gsub(content,
                          "(%.TH ltximg 1 )%d%d%d%d%-%d%d%-%d%d %S+",
                          "%1"..scriptd.." "..scriptv)
  end
  if string.match(file, "ltximg.pl$") then
    local scriptv = "v"..scriptv
    content = string.gsub(content,
                          "(my %$date %s* = ')(.-)';",
                          "%1"..scriptd.."';")
    content = string.gsub(content,
                          "(my %$nv %s* = ')(.-)';",
                          "%1"..scriptv.."';")
  end
  return content
end

-- Line length in 80 characters
local function os_message(text)
  local mymax = 77 - string.len(text) - string.len("done")
  local msg = text.." "..string.rep(".", mymax).." done"
  return print(msg)
end

-- Create check_marked_tags() function
local function check_marked_tags()
  local f = assert(io.open("doc/ltximg-doc.tex", "r"))
  marked_tags = f:read("*all")
  f:close()
  local m_docv = string.match(marked_tags, "\\def\\fileversion{(.-)}")
  local m_docd = string.match(marked_tags, "\\def\\filedate{(.-)}")

  if scriptv == m_docv and scriptd == m_docd then
    os_message("Checking version and date in ltximg-doc.tex")
    return true
  end
  print("** Warning: ltximg-doc.tex is marked with version "..tostring(m_docv).." and date "..tostring(m_docd))
  print("** Warning: build.lua is marked with version "..scriptv.." and date "..scriptd)
  return false
end

-- Create check_script_tags() function
local function check_script_tags()
  local scriptv = "v"..scriptv

  local f = assert(io.open("script/ltximg.pl", "r"))
  script_tags = f:read("*all")
  f:close()
  local m_scriptd = string.match(script_tags, "my %$date %s* = '(.-)';")
  local m_scriptv = string.match(script_tags, "my %$nv %s* = '(.-)';")

  if scriptv == m_scriptv and scriptd == m_scriptd then
    os_message("Checking version and date in ltximg.pl")
    return true
  end
  print("** Warning: ltximg.pl is marked with version "..tostring(m_scriptv).." and date "..tostring(m_scriptd))
  print("** Warning: build.lua is marked with version "..scriptv.." and date "..scriptd)
  return false
end

-- Create check_readme_tags() function
local function check_readme_tags()
  local scriptv = "v"..scriptv

  local f = assert(io.open("./README.md", "r"))
  readme_tags = f:read("*all")
  f:close()
  local m_readmev, m_readmed = string.match(readme_tags, "Release (v%d+.%d+%a*) \\%[(%d%d%d%d%-%d%d%-%d%d)\\%]")

  if scriptv == m_readmev and scriptd == m_readmed then
    os_message("Checking version and date in README.md")
    return true
  end
  print("** Warning: README.md is marked with version "..tostring(m_readmev).." and date "..tostring(m_readmed))
  print("** Warning: build.lua is marked with version "..scriptv.." and date "..scriptd)
  return false
end

-- Create check_man_tags() function
local function check_man_tags()
  local f = assert(io.open("script/ltximg.1", "r"))
  local man_tags = f:read("*all")
  f:close()
  local m_mand, m_manv = string.match(man_tags, "%.TH ltximg 1 (%d%d%d%d%-%d%d%-%d%d) (%S+)")
  if scriptv == m_manv and scriptd == m_mand then
    os_message("Checking version and date in ltximg.1")
    return true
  end
  print("** Warning: ltximg.1 is marked with version "..tostring(m_manv).." and date "..tostring(m_mand))
  print("** Warning: build.lua is marked with version "..scriptv.." and date "..scriptd)
  return false
end

-- Check all files
local function check_all_tags()
  local ok_readme = check_readme_tags()
  local ok_doc    = check_marked_tags()
  local ok_script = check_script_tags()
  local ok_man    = check_man_tags()
  return ok_readme and ok_doc and ok_script and ok_man
end

-- Config tag_hook
function tag_hook(tagname)
  check_all_tags()
  return 0
end

-- Add "tagcheck" target to l3build CLI
target_list.tagcheck = {
  desc = "Check version and date in files",
  help = "Reports every file whose version or date differs from build.lua.",
  func = function()
    if check_all_tags() then return 0 end
    return 1
  end,
}

-- Generating LaTeX documentation
typesetfiles  = {"ltximg-doc.tex"}
typesetexe    = "lualatex"
typesetopts   = "--interaction=batchmode"
typesetruns   = 2

function typeset(file)
  local file = jobname(docfiledir.."/ltximg-doc.tex")
  -- lualatex
  print("** Running: lualatex -interaction=batchmode "..file..".tex")
  errorlevel = runcmd("lualatex "..file..".tex >"..os_null, typesetdir, {"TEXINPUTS","LUAINPUTS"})
  if errorlevel ~= 0 then
    error("** Error!!: lualatex -interaction=batchmode "..file..".tex")
    return errorlevel
  end
  -- lualatex second run
  print("** Running: lualatex -interaction=batchmode "..file..".tex")
  errorlevel = runcmd("lualatex "..file..".tex >"..os_null, typesetdir, {"TEXINPUTS","LUAINPUTS"})
  if errorlevel ~= 0 then
    error("** Error!!: lualatex -interaction=batchmode "..file..".tex")
    return errorlevel
  end
  return 0
end

-- Generating man pages for script, need groff-perl
function docinit_hook()
  -- Check OS
  local my_os = package.config:sub(1,1)
  local podcmd  = "--utf8 --center='General Commands Manual' --name=ltximg --release="..scriptv.." --date="..scriptd
  local file = jobname(typesetdir.."/ltximg.pl")
  -- If Linux
  if my_os == "/" then
    print("Typesetting ltximg.1")
    print("** Running: pod2man "..podcmd.." "..file..".pl "..file..".1")
    errorlevel = run(typesetdir, "pod2man "..podcmd.." "..file..".pl "..file..".1")
    if errorlevel ~= 0 then
      error("** Error!!: pod2man "..podcmd.." "..file..".pl "..file..".1")
      return errorlevel
    end
    -- Update man file in ./script
    errorlevel = cp(file..".1", typesetdir, sourcefiledir)
    if errorlevel ~= 0 then
      error("** Error!!: Can't copy "..file..".1 from "..typesetdir.." to "..sourcefiledir)
      return errorlevel
    end
    print("Typesetting ltximg.man1.pdf")
    print("** Running: groff -man -Tpdf "..file..".1 > "..file..".man1.pdf")
    errorlevel = run(typesetdir, "groff -man -Tpdf "..file..".1 > "..file..".man1.pdf")
    if errorlevel ~= 0 then
      error("** Error!!: groff -man -Tpdf "..file..".1 > "..file..".man1.pdf")
      return errorlevel
    end
    -- Update man file in ./script
    errorlevel = cp(file..".man1.pdf", typesetdir, sourcefiledir)
    if errorlevel ~= 0 then
      error("** Error!!: Can't copy "..file..".man1.pdf from "..typesetdir.." to "..sourcefiledir)
      return errorlevel
    end
  else
    print("Cannot generate man pages in Windows")
  end
  return 0
end

-- Regression tests for ltximg ------------------------------------------------
--
--   l3build check [names]  : run ltximg over the files in ./test and compare
--                            the result with the references in ./test/ref
--   l3build save [names]   : run the tests and (re)write the references
--
-- ltximg is a script, so the standard check/save of l3build (which compare
-- the .log of TeX files in ./testfiles) are replaced by these ones.
--
-- Each test runs in its own directory inside ./build/imgtest, with a copy of
-- ltximg.pl and of its input file. The reference of a test (test/ref/ID.tlg)
-- has the exit status (ok or error), the list of files left in that directory
-- and the content of the <output file> (option -o), all normalized. Besides,
-- every PDF image must have something drawn (ghostscript bbox device) and
-- some tests check that a file does or does not exist (security tests).
-- On errors ./build/imgtest is kept, ltximg's output is in ID/ltximg.out.

local imgtestdir = "./test"
local imgrefdir  = "./test/ref"
local imgworkdir = "./build/imgtest"
local is_windows = (os.type == "windows")

-- Helper to check if an executable is in the PATH (Windows and Linux)
local function has_cmd(cmd)
  local check = is_windows and ("where " .. cmd .. " > " .. os_null .. " 2>&1")
                           or ("command -v " .. cmd .. " > " .. os_null .. " 2>&1")
  local res = os.execute(check)
  return (res == true or res == 0)
end

-- Exit status of run(): os.execute gives the raw wait status on Unix
local function exit_status(st)
  if type(st) == "boolean" then return st and 0 or 1 end
  if not is_windows and st > 255 then return (st & 0xFF00) >> 8 end
  return st
end

local function read_file(filepath)
  local f = io.open(filepath, "rb")
  if not f then return nil end
  local content = f:read("*all")
  f:close()
  return content
end

local function write_file(filepath, content)
  local f = assert(io.open(filepath, "wb"))
  f:write(content)
  f:close()
end

-- Engines (compiler options) of ltximg, "" is pdflatex
local engines = { "", "--latex", "--xetex", "--luatex", "--dvilua", "--dvips -e", "--dvipdf", "--latexmk" }

local function engine_tag(opt)
  if opt == "" then return "pdflatex" end
  return (opt:match("^%-%-(%S+)"))
end

-- List of tests: id, input file, options and extra checks
--   output  : add "-o <name>-out" (generate the output file)
--   unix    : only on Linux/macOS (file names not valid on Windows)
--   needs   : skip the test if this program is not in the PATH
--   pre     : files to create before running ltximg {name = content}
--   absent  : files that must not exist after running ltximg
--   present : files that must exist after running ltximg
local imgtests = {}
local function add(id, file, opts, extra)
  local t = extra or {}
  t.id, t.file, t.opts = id, file, opts
  table.insert(imgtests, t)
end

-- 1. Every engine with TikZ and PSTricks, with and without \DocumentMetadata
for _, name in ipairs({ "tikz-simple", "tikz-docmeta", "pst-opacity", "pst-docmeta" }) do
  for _, opt in ipairs(engines) do
    add(name .. "-" .. engine_tag(opt), "test-" .. name .. ".tex", opt)
  end
end

-- 2. The test files of the package, with the output file (-o)
for _, name in ipairs({ "pst-exa-swpl", "pst-exa-tcb", "tikz-std", "pgf-std", "most-std",
                        "verbatim", "pst-std", "dtx-tags", "pst-scontents", "minted-std",
                        "arara", "tkz-only" }) do
  for _, opt in ipairs({ "--latex", "--xetex", "--luatex" }) do
    add(name .. "-" .. engine_tag(opt), "test-" .. name .. ".tex", opt, { output = true })
  end
end
add("pst-std-noprew", "test-pst-std.tex", "--latex -n", { output = true })
add("verbatim-noprew", "test-verbatim.tex", "--latex -n", { output = true })
add("inline-verb", "test-inline-verb.tex", "--latex", { output = true })
add("clean-off", "test-clean-force.tex", "--latex --clean off", { output = true })
add("clean-all", "test-clean-force.tex", "--latex --clean all", { output = true })
add("clean-all-force", "test-clean-force.tex", "--latex --force --clean all", { output = true })
add("pst-exa-tcb-gray", "test-pst-exa-tcb.tex", "--latex --gray", { output = true })
add("TIKZ-shell", "test-TIKZ.tex", "--xetex --shell", { output = true })
add("tkz-minted-arara-shell", "test-tkz-minted-arara.tex", "--xetex --shell", { output = true })
add("norun", "test-norun.tex", "--norun")
add("pst-dvipdfmx-xbb", "test-pst-dvipdfmx.tex", "--dvipdf", { output = true })

-- 3. Image formats (ghostscript and poppler)
add("formats-gs", "test-tikz-simple.tex", "--latex -p -j -b -t -g --zip --tar")
add("formats-poppler", "test-tikz-simple.tex", "--latex -e -s -P", { needs = "pdftocairo" })

-- 4. Security and errors
add("sec-prefix", "test-sec-prefix.tex", "", { absent = { "PWNED" } })
add("sec-shell", "test-sec-shell.tex", "", { absent = { "PWNED" } })
add("sec-userfile", "test-sec-userfile.tex", "", { output = true,
    pre = { ["keep.dat"] = "user file\n" }, present = { "keep.dat" } })
add("sec-filename", "x;touch PWNED;y.tex", "", { from = "test-tikz-simple.tex",
    unix = true, absent = { "PWNED" } })
add("sec-badoption", "test-tikz-simple.tex", "--nosuchoption")
add("dvips-noeps", "test-tikz-simple.tex", "--dvips")

-- 5. The output file with the dvi engines and with latexmk
for _, opt in ipairs({ "--dvips -e", "--dvipdf", "--latexmk --xetex", "--latexmk --dvipdf" }) do
  local tag = opt:gsub(" %-e", ""):gsub("%-%-", ""):gsub(" ", "-")
  add("out-tikz-" .. tag, "test-tikz-simple.tex", opt, { output = true })
  add("out-swpl-" .. tag, "test-pst-exa-swpl.tex", opt, { output = true })
end

-- Ghostscript for the bbox device
local gs_cmd
for _, c in ipairs({ "gs", "gswin64c", "gswin32c", "rungs" }) do
  if has_cmd(c) then gs_cmd = c; break end
end

-- true if the PDF has something drawn on its first page
local function pdf_has_content(dir, file)
  local p = io.popen("cd " .. dir .. os_concat .. gs_cmd
    .. " -q -dSAFER -dBATCH -dNOPAUSE -dFirstPage=1 -dLastPage=1 -sDEVICE=bbox \""
    .. file .. "\" 2>&1", "r")
  local out = p:read("*a")
  p:close()
  local x1, y1, x2, y2 = out:match("%%%%BoundingBox:%s*(%-?%d+)%s+(%-?%d+)%s+(%-?%d+)%s+(%-?%d+)")
  return x1 ~= nil and not (x1 == "0" and y1 == "0" and x2 == "0" and y2 == "0")
end

-- Files in dir (recursive), relative and sorted
local function list_files(dir, prefix, acc)
  acc = acc or {}
  for f in lfs.dir(dir) do
    if f ~= "." and f ~= ".." then
      local path = dir .. "/" .. f
      local rel = prefix and (prefix .. "/" .. f) or f
      if lfs.attributes(path, "mode") == "directory" then
        list_files(path, rel, acc)
      else
        table.insert(acc, rel)
      end
    end
  end
  if not prefix then table.sort(acc) end
  return acc
end

local function normalize(text)
  text = text:gsub("\r\n", "\n")
  text = text:gsub("%d%d%d%d%-%d%d%-%d%d", "YYYY-MM-DD")
  return text
end

-- Lines that differ between the reference and the result (for the log)
local function show_diff(ref, result)
  local function lines(text)
    local t = {}
    for l in (text .. "\n"):gmatch("(.-)\n") do table.insert(t, l) end
    return t
  end
  local a, b = lines(ref), lines(result)
  local count = 0
  for i = 1, math.max(#a, #b) do
    if a[i] ~= b[i] then
      print("     line " .. i .. ":")
      print("       ref: " .. tostring(a[i]))
      print("       new: " .. tostring(b[i]))
      count = count + 1
      if count == 5 then print("     ..."); break end
    end
  end
end

-- Run one test, returns the (normalized) result and a list of errors
local function run_imgtest(t)
  local dir = imgworkdir .. "/" .. t.id
  mkdir(dir)
  local src = t.from or t.file
  local data = read_file(imgtestdir .. "/" .. src)
  if not data then error("** Error!!: " .. src .. " not found in " .. imgtestdir) end
  write_file(dir .. "/" .. t.file, data)
  for name, content in pairs(t.pre or {}) do
    write_file(dir .. "/" .. name, content)
  end
  local stem = t.file:gsub("%.[^.]+$", "")
  local opts = t.opts
  if t.output then opts = (opts .. " -o " .. stem .. "-out"):gsub("^ ", "") end
  local cmd = "perl ../ltximg.pl " .. opts .. " \"" .. t.file .. "\" > ltximg.out 2>&1"
  local status = exit_status(run(dir, cmd))

  local errors = {}
  local files = {}
  local minted = {}
  for _, f in ipairs(list_files(dir)) do
    -- the names of the minted cache files depend on the path of the directory
    local mdir = f:match("^(_minted[^/]*)/")
    if mdir then
      if not minted[mdir] then table.insert(files, mdir .. "/ (minted cache)") end
      minted[mdir] = true
    elseif f ~= "ltximg.out" and f ~= t.file then
      table.insert(files, f)
      if gs_cmd and f:match("%.pdf$") and f:match("^[^/]+/") and not pdf_has_content(dir, f) then
        table.insert(errors, "blank image " .. f)
      end
    end
  end
  for _, f in ipairs(t.absent or {}) do
    if lfs.attributes(dir .. "/" .. f) then table.insert(errors, "file " .. f .. " must not exist") end
  end
  for _, f in ipairs(t.present or {}) do
    if not lfs.attributes(dir .. "/" .. f) then table.insert(errors, "file " .. f .. " must exist") end
  end

  local result = { "ltximg regression test: " .. t.id,
                   "command: ltximg " .. (opts ~= "" and (opts .. " ") or "") .. t.file,
                   "exit: " .. (status == 0 and "ok" or "error"),
                   "files:" }
  for _, f in ipairs(files) do table.insert(result, "  " .. f) end
  if t.output then
    local out = read_file(dir .. "/" .. stem .. "-out.tex")
    if out then
      table.insert(result, "---- " .. stem .. "-out.tex ----")
      table.insert(result, out)
    end
  end
  return normalize(table.concat(result, "\n") .. "\n"), errors, dir
end

-- Tests selected on the command line (by id, file name or a part of the id)
local function selected_tests()
  local wanted = options["names"]
  local list = {}
  for _, t in ipairs(imgtests) do
    local keep = true
    if wanted and #wanted > 0 then
      keep = false
      for _, w in ipairs(wanted) do
        if t.id == w or t.file == w or t.file == w .. ".tex" or t.id:find(w, 1, true) then keep = true end
      end
    end
    if keep then table.insert(list, t) end
  end
  if #list == 0 then error("** Error!!: No test selected") end
  return list
end

local function imgtests_main(save)
  if has_cmd("perl") == false then error("** Error!!: perl not found") end
  if not gs_cmd then print("** Warning: ghostscript not found, blank images are not checked") end
  if direxists(imgworkdir) then rmdir(imgworkdir) end
  mkdir(imgworkdir)
  if save then mkdir(imgrefdir) end
  cp("ltximg.pl", sourcefiledir, imgworkdir)
  local errorlevel = run(imgworkdir, "perl -cw ltximg.pl > " .. os_null .. " 2>&1")
  if exit_status(errorlevel) ~= 0 then error("** Error!!: perl -cw ltximg.pl") end

  local list = selected_tests()
  local failed, diffs = {}, {}
  if not save then print("Running checks on") end
  for i, t in ipairs(list) do
    local label = "  " .. t.id .. " (" .. i .. "/" .. #list .. ")"
    if (t.unix and is_windows) or (t.needs and not has_cmd(t.needs)) then
      if not save then print(label .. " --> skipped") end
    else
      local result, errors, dir = run_imgtest(t)
      local reffile = imgrefdir .. "/" .. t.id .. ".tlg"
      if save then
        print("Creating and copying " .. t.id .. ".tlg")
        write_file(reffile, result)
      else
        local ref = read_file(reffile)
        if not ref then
          table.insert(errors, "no reference, run: l3build save " .. t.id)
        elseif normalize(ref) ~= result then
          write_file(dir .. "/" .. t.id .. ".tlg", result)
          table.insert(errors, "differs from " .. reffile)
          t.diff = { normalize(ref), result }
        end
      end
      if #errors > 0 then
        print(label .. " --> failed")
        t.errors, t.dir = errors, dir
        table.insert(failed, t)
      else
        if not save then print(label) end
        rmdir(dir)
      end
    end
  end
  if #failed > 0 then
    print("\n  Check failed with difference files")
    for _, t in ipairs(failed) do
      print("  - " .. t.dir .. "/" .. t.id .. ".tlg")
      for _, e in ipairs(t.errors) do print("    " .. e) end
      if t.diff then show_diff(t.diff[1], t.diff[2]) end
    end
    print("")
    return 1
  end
  if not save then print("\n  All checks passed\n") end
  rmdir(imgworkdir)
  return 0
end

target_list.check = {
  desc = "Run the regression tests of ltximg (./test, references in ./test/ref)",
  help = "Accepts test ids or file names: l3build check pst-opacity tikz-simple-xetex",
  func = function() return imgtests_main(false) end,
}

target_list.save = {
  desc = "Run the regression tests of ltximg and save the references",
  help = "Accepts test ids or file names: l3build save pst-opacity",
  func = function() return imgtests_main(true) end,
}

-- CTAN upload config
uploadconfig = {
  author      = "Pablo González Luengo",
  uploader    = "Pablo González Luengo",
  email       = "pablgonz@yahoo.com",
  pkg         = ctanpkg,
  version     = scriptv,
  license     = "gpl3+",
  summary     = "Extract LaTeX environments to image format and standalone files",
  description = [[ltximg is a perl script that automates the process of extracting and converting environments provided by TikZ, PStricks and other packages from input file to image formats and standalone files using ghostscript and poppler-utils. Generates a file with only extracted environments and another with all extracted environments converted to \includegraphics.]],
  topic       = { "chunks", "graphics", "subdocs" },
  ctanPath    = "/support/"..ctanpkg,
  repository  = "https://github.com/pablgonz/"..ctanpkg,
  bugtracker  = "https://github.com/pablgonz/"..ctanpkg.."/issues",
  support     = "https://github.com/pablgonz/"..ctanpkg.."/issues",
  announcement_file="ctan.ann",
  note_file   = "ctan.note",
  update      = true,
}

-- GitHub release version
local function os_capture(cmd, raw)
  local f = assert(io.popen(cmd, 'r'))
  local s = assert(f:read('*a'))
  f:close()
  if raw then return s end
    s = string.gsub(s, '^%s+', '')
    s = string.gsub(s, '%s+$', '')
    s = string.gsub(s, '[\n\r]+', ' ')
  return s
end

-- Create a target for CLI
if options["target"] == "release" then
  -- Capture
  local gitbranch = os_capture("git symbolic-ref --short HEAD")
  local gitstatus = os_capture("git status --porcelain")
  local tagongit  = os_capture('git for-each-ref refs/tags --sort=-taggerdate --format="%(refname:short)" --count=1')
  local gitpush   = os_capture("git log --branches --not --remotes")

  -- Execute
  if gitbranch == "master" then
    os_message("Checking git branch '"..gitbranch.."'")
  else
    error("** Error!!: You must be on the 'master' branch")
  end
  if gitstatus == "" then
    os_message("Checking status of the files")
  else
    error("** Error!!: Files have been edited, please commit all changes")
  end
  if gitpush == "" then
    os_message("Checking pending commits")
  else
    error("** Error!!: There are pending commits, please run git push")
  end
  -- Check tags
  if not check_all_tags() then
    error("** Error!!: Version and date are not the same in all files, run: l3build tag")
  end

  local scriptv = "v"..scriptv
  errorlevel = os.execute("git tag -a "..scriptv.." -m 'Release "..scriptv.." "..scriptd.."'")
  if errorlevel ~= 0 then
    error("** Error!!: tag "..tagongit.." already exists, run git tag -d "..scriptv.." && git push --delete origin "..scriptv)
    return errorlevel
  else
    os_message("Checking last tag marked in GitHub '"..tagongit.."'")
    print("** Running: git tag -a "..scriptv.." -m 'Release "..scriptv.." "..scriptd.."'")
  end

  os_message("** Running: git push --tags --quiet")
  os.execute("git push --tags --quiet")
  if fileexists(ctanzip..".zip") then
    os_message("** Checking "..ctanzip..".zip file to send to CTAN: OK")
  else
    os_message("** Creating "..ctanzip..".zip file to send to CTAN")
    os.execute("l3build ctan > "..os_null)
  end
  os_message("** Running: l3build upload --debug")
  os.execute("l3build upload --debug > "..os_null)
  print("** Now check "..ctanzip..".curlopt file and add changes to ctan.ann")
  print("** If everything is OK run (manually): l3build upload")
  os.exit(0)
end
