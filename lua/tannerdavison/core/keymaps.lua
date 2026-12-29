-- ================================================================
-- NEOVIM KEYMAPS CONFIGURATION
-- ================================================================

-- Set leader key to space
vim.g.mapleader = " "
local keymap = vim.keymap -- for conciseness

-- ================================================================
-- GENERAL KEYMAPS
-- ================================================================

-- Exit insert mode with jk
keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

-- Clear search highlights
keymap.set("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })

-- Increment/decrement numbers
keymap.set("n", "<leader>+", "<C-a>", { desc = "Increment number" })
keymap.set("n", "<leader>-", "<C-x>", { desc = "Decrement number" })

-- Change working directory to current file's directory
keymap.set("n", "<leader>cd", function()
	local buf_path = vim.fn.expand("%:p:h")
	if buf_path ~= "" and vim.fn.isdirectory(buf_path) == 1 then
		vim.cmd("lcd " .. vim.fn.fnameescape(buf_path))
		vim.notify("Changed to: " .. buf_path, vim.log.levels.INFO)
	else
		vim.notify("Invalid directory: " .. buf_path, vim.log.levels.WARN)
	end
end, { desc = "Change to current file's directory" })

-- ================================================================
-- WINDOW MANAGEMENT (WSL-optimized)
-- ================================================================
-- Split windows
keymap.set("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split window vertically" })
keymap.set("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split window horizontally" })
-- Equalize splits, but leave sidebar windows (Snacks explorer, nvim-tree) at their current size.
-- Sidebar windows are pinned with 'winfixwidth'/'winfixheight' for the duration of the
-- equalize (:wincmd = honors those), then their previous settings are restored.
local sidebar_filetypes = {
	snacks_picker_list = true,
	snacks_picker_input = true,
	snacks_picker_preview = true,
	NvimTree = true,
}
keymap.set("n", "<leader>se", function()
	local pinned = {}
	local normal_count = 0
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_get_config(win).relative == "" then -- skip floating windows
			local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
			if sidebar_filetypes[ft] then
				table.insert(pinned, {
					win = win,
					fixwidth = vim.wo[win].winfixwidth,
					fixheight = vim.wo[win].winfixheight,
				})
				vim.wo[win].winfixwidth = true
				vim.wo[win].winfixheight = true
			else
				normal_count = normal_count + 1
			end
		end
	end

	if normal_count < 2 then
		-- nothing to equalize: undo the pinning and bail
		for _, p in ipairs(pinned) do
			vim.wo[p.win].winfixwidth = p.fixwidth
			vim.wo[p.win].winfixheight = p.fixheight
		end
		vim.notify("Only one editing window - nothing to equalize", vim.log.levels.INFO)
		return
	end

	-- :wincmd = can change the command-line height; keep it as it was
	local orig_cmdheight = vim.o.cmdheight
	vim.cmd("wincmd =")
	vim.o.cmdheight = orig_cmdheight

	for _, p in ipairs(pinned) do
		if vim.api.nvim_win_is_valid(p.win) then
			vim.wo[p.win].winfixwidth = p.fixwidth
			vim.wo[p.win].winfixheight = p.fixheight
		end
	end

	vim.notify("Splits equalized (sidebar left alone)", vim.log.levels.INFO)
end, { desc = "Make splits equal size (leaves explorer alone)" })

-- Original mapping (commented for reference):
-- keymap.set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" })
keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })

-- WSL-friendly window navigation (alternative to Ctrl+W combinations)
keymap.set("n", "<leader>wh", "<cmd>wincmd h<CR>", { desc = "Move to left window" })
keymap.set("n", "<leader>wj", "<cmd>wincmd j<CR>", { desc = "Move to bottom window" })
keymap.set("n", "<leader>wk", "<cmd>wincmd k<CR>", { desc = "Move to top window" })
keymap.set("n", "<leader>wl", "<cmd>wincmd l<CR>", { desc = "Move to right window" })
keymap.set("n", "<leader>wo", "<cmd>only<CR>", { desc = "Close all other windows" })
keymap.set("n", "<leader>wr", "<cmd>wincmd r<CR>", { desc = "Rotate windows" })

-- ================================================================
-- TAB MANAGEMENT
-- ================================================================
keymap.set("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "Open new tab" })
keymap.set("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close current tab" })
keymap.set("n", "<leader>tn", "<cmd>tabn<CR>", { desc = "Go to next tab" })
keymap.set("n", "<leader>tp", "<cmd>tabp<CR>", { desc = "Go to previous tab" })
keymap.set("n", "<leader>tf", "<cmd>tabnew %<CR>", { desc = "Open current buffer in new tab" })

-- ================================================================
-- TODO GENERATION
-- ================================================================

-- Insert TODO comment
keymap.set("n", "<leader>tD", function()
	local comment_prefix = "// " -- Default to JavaScript-style comments
	local filetype = vim.bo.filetype

	if filetype == "lua" then
		comment_prefix = "-- "
	elseif filetype == "python" or filetype == "sh" then
		comment_prefix = "# "
	elseif filetype == "c" or filetype == "cpp" then
		comment_prefix = "// "
	end

	-- Insert TODO comment and stay at the end in insert mode
	local todo_text = comment_prefix .. "TODO: "
	vim.api.nvim_put({ todo_text }, "", false, true)
	vim.cmd("startinsert!")
end, { desc = "Insert a TODO comment dynamically" })

-- ================================================================
-- WEB DEVELOPMENT - MEDIA QUERIES
-- ================================================================

-- Insert media query template
keymap.set("n", "<leader>mq", function()
	local lines = {
		"${media.fullWidth}{",
		"",
		"}",
		"${media.tablet}{",
		"",
		"}",
		"${media.mobile}{",
		"",
		"}",
	}
	vim.api.nvim_put(lines, "l", true, true)
end, { desc = "Insert media queries" })

-- ================================================================
-- LIVE SERVER INTEGRATION
-- ================================================================

-- Start Live Server
keymap.set("n", "<leader>ls", ":!live-server --port=8080 --open=/<CR>", { desc = "Start Live Server" })

-- ================================================================
-- UNIT CONVERSION FOR MEDIA QUERIES
-- ================================================================

-- Set up breakpoints for unit conversion
vim.opt.selection = "exclusive"
local breakpoints = {
	desktop = 1600,
	tablet = 1024,
	mobile = 480,
}

-- Helper function to format viewport width values
local function format_vw(value)
	local formatted = string.format("%.3f", value)
	formatted = formatted:gsub("%.?0+$", "")
	return formatted .. "vw"
end

-- Convert between px and vw units
local function convert_units(mode, is_visual)
	local viewport = breakpoints[mode]

	if is_visual then
		local start_row = vim.fn.line("'<")
		local end_row = vim.fn.line("'>")

		-- Check if any line contains vw
		local has_vw = false
		for i = start_row, end_row do
			local line = vim.fn.getline(i)
			if line:match("%d+%.?%d*vw") then
				has_vw = true
				break
			end
		end

		for i = start_row, end_row do
			local line = vim.fn.getline(i)
			local new_line
			if has_vw then
				new_line = line:gsub("(%d+%.?%d*)vw", function(num)
					return string.format("%dpx", math.floor(tonumber(num) * viewport / 100))
				end)
			else
				new_line = line:gsub("(%d+%.?%d*)px", function(num)
					return format_vw(tonumber(num) / viewport * 100)
				end)
			end
			vim.fn.setline(i, new_line)
		end
	else
		local line = vim.fn.getline(".")
		local value, unit = line:match("(%d+%.?%d*)(px|vw)")

		if value and unit then
			local result
			if unit == "vw" then
				result = string.format("%dpx", math.floor(tonumber(value) * viewport / 100))
			else
				result = format_vw(tonumber(value) / viewport * 100)
			end

			local new_line = line:gsub("(%d+%.?%d*)(px|vw)", result)
			vim.api.nvim_set_current_line(new_line)
		end
	end
end

-- Create keymaps for unit conversion
local modes = { d = "desktop", t = "tablet", m = "mobile" }
for key, mode in pairs(modes) do
	keymap.set("n", "<leader>" .. key .. "z", function()
		convert_units(mode, false)
	end, { desc = "Convert units for " .. mode })

	keymap.set("v", "<leader>" .. key .. "z", function()
		convert_units(mode, true)
	end, { desc = "Convert units for " .. mode .. " (visual)" })
end

-- ================================================================
-- C++ DEVELOPMENT - COMPILATION
-- ================================================================

-- Run a shell command in a bottom terminal split. Output streams in live and stays
-- scrollable afterwards (normal mode: j/k, <C-u>/<C-d>, gg/G, /search). Press q to close.
-- This replaces `:!cmd`, whose "Press ENTER" prompt disappears on any keypress.
local function run_in_terminal(cmd)
	vim.cmd("botright 15new")
	local buf = vim.api.nvim_get_current_buf()
	-- Paint stderr red (like the old :! output did) when the shell supports process
	-- substitution; stdout keeps its own colors. Falls back to the plain command otherwise.
	local sh = vim.fn.fnamemodify(vim.o.shell, ":t")
	if sh == "bash" or sh == "zsh" then
		cmd = "{ "
			.. cmd
			.. "; } 2> >(sed -u 's/.*/\x1b[31m&\x1b[0m/'); rc=$?; sleep 0.1; exit $rc"
	end
	vim.fn.jobstart({ vim.o.shell, vim.o.shellcmdflag, cmd }, { term = true })
	vim.bo[buf].bufhidden = "wipe"
	vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, desc = "Close output window" })
	-- <Esc> leaves terminal-insert mode so you can scroll while a program is still running
	vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { buffer = buf, desc = "Normal mode" })
	vim.cmd("stopinsert")
	vim.cmd("normal! G")
end

-- Compile single C++ file
keymap.set("n", "<Space>cc", function()
	vim.cmd("silent! update")
	local src = vim.fn.shellescape(vim.fn.expand("%"))
	local out = vim.fn.shellescape(vim.fn.expand("%:t:r"))
	run_in_terminal("g++ -g -O0 -std=c++23 -Wall -Wextra " .. src .. " -o " .. out)
end, { desc = "Compile C++ code" })

-- Compile all CPP files (cross-platform)
keymap.set("n", "<Space>cx", function()
	vim.cmd("w!") -- Save the current file
	local output_name = vim.fn.expand("%:t:r") -- Get the file name without extension

	-- Adjust command based on the operating system
	if vim.fn.has("win32") == 1 then
		run_in_terminal("dir /b *.cpp > allcppfiles.txt && g++ -Wall -Wextra @allcppfiles.txt -o " .. output_name)
	elseif vim.fn.has("mac") == 1 then
		run_in_terminal("ls *.cpp > allcppfiles.txt && g++ -std=c++20 -Wall -Wextra @allcppfiles.txt -o " .. output_name)
	else
		run_in_terminal("ls *.cpp > allcppfiles.txt && g++ @allcppfiles.txt -o " .. output_name)
	end
end, { desc = "Compile all C++ files" })

-- Run compiled C++ executable
keymap.set("n", "<Space>cv", function()
	vim.cmd("w!") -- Save the current file
	local output_name = vim.fn.expand("%:t:r") -- Get the file name without extension

	-- Create a new split window and open a proper terminal buffer
	if vim.fn.has("win32") == 1 then
		vim.cmd("split | terminal cmd /k " .. output_name .. ".exe")
	elseif vim.fn.has("mac") == 1 then
		vim.cmd("split | terminal ./" .. output_name)
	else
		vim.cmd("split | terminal ./" .. output_name)
	end
end, { desc = "Run compiled C++ code" })

-- ================================================================
-- CMAKE DEVELOPMENT
-- ================================================================

-- Walk up from the current buffer's directory (falling back to cwd) to
-- find the nearest CMakeLists.txt, so mg/mb/mc/mr/mx target whichever C++
-- project you're actually editing rather than one hardcoded path.
local function find_project_root()
	local start = vim.fn.expand("%:p:h")
	if start == "" then
		start = vim.fn.getcwd()
	end
	local found = vim.fs.find("CMakeLists.txt", { path = start, upward = true })[1]
	if found then
		return vim.fn.fnamemodify(found, ":h")
	end
	return start
end

-- Generate CMakeLists.txt
keymap.set("n", "<leader>mf", function()
	-- Check for existing CMakeLists.txt
	if vim.fn.filereadable("CMakeLists.txt") == 1 then
		local confirm = vim.fn.input("CMakeLists.txt already exists. Overwrite? (y/n): ")
		if confirm ~= "y" then
			print("\nCanceled CMakeLists.txt generation")
			return
		end
	end

	-- Detect source files
	local cpp_files = vim.fn.glob("**/*.cpp", false, true)
	local hpp_files = vim.fn.glob("**/*.hpp", false, true)
	local h_files = vim.fn.glob("**/*.h", false, true)

	-- Create source files string for CMake
	local sources = table.concat(cpp_files, "\n    ")
	local headers = table.concat(vim.fn.extend(hpp_files, h_files), "\n    ")

	local file, err = io.open("CMakeLists.txt", "w")
	if not file then
		print("Error creating CMakeLists.txt: " .. (err or "unknown error"))
		return
	end

	local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")

	local cmake_content = string.format(
		[[
cmake_minimum_required(VERSION 3.15)
project(%s)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Source files found in project
set(SOURCES
   %s
)

# Header files found in project
set(HEADERS
   %s
)

# Add executable
add_executable(${PROJECT_NAME} ${SOURCES} ${HEADERS})

# Include directories
target_include_directories(${PROJECT_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

# If using SDL2
# find_package(SDL2 REQUIRED)
# target_link_libraries(${PROJECT_NAME} PRIVATE SDL2::SDL2)
]],
		project_name,
		sources,
		headers
	)

	local success, write_err = pcall(function()
		file:write(cmake_content)
		file:close()
	end)

	if not success then
		print("Error writing to CMakeLists.txt: " .. (write_err or "unknown error"))
		return
	end

	print(
		string.format(
			"Generated CMakeLists.txt with %d source files and %d header files",
			#cpp_files,
			#hpp_files + #h_files
		)
	)
end, { desc = "Generate CMakeLists.txt" })
-- CMake build commands
--
-- CMake build commands
keymap.set("n", "<leader>mg", function()
	local project_root = find_project_root()
	if vim.fn.filereadable(project_root .. "/CMakePresets.json") == 1 then
		if vim.fn.has("mac") == 1 then
			run_in_terminal("cd " .. project_root .. " && cmake --preset mac-arm -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_COLOR_DIAGNOSTICS=ON")
		else
			run_in_terminal("cd " .. project_root .. " && cmake --preset linux -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_COLOR_DIAGNOSTICS=ON")
		end
	else
		run_in_terminal("cd " .. project_root .. " && cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_COLOR_DIAGNOSTICS=ON")
	end
	vim.fn.system("cd " .. project_root .. " && ln -sf build/compile_commands.json compile_commands.json")
end, { desc = "CMake Generate (Debug, Ninja)" })

keymap.set("n", "<leader>mb", function()
	local project_root = find_project_root()
	if vim.fn.has("win32") == 1 then
		run_in_terminal("cd " .. project_root .. " && cmake --build build --config Debug --parallel %NUMBER_OF_PROCESSORS%")
	elseif vim.fn.filereadable(project_root .. "/CMakePresets.json") == 1 then
		if vim.fn.has("mac") == 1 then
			run_in_terminal("cd " .. project_root .. " && cmake --build --preset mac-arm --config Debug --parallel $(sysctl -n hw.ncpu)")
		else
			run_in_terminal("cd " .. project_root .. " && cmake --build --preset linux --config Debug --parallel $(nproc)")
		end
	elseif vim.fn.has("mac") == 1 then
		run_in_terminal("cd " .. project_root .. " && cmake --build build --config Debug --parallel $(sysctl -n hw.ncpu)")
	else
		run_in_terminal("cd " .. project_root .. " && cmake --build build --config Debug --parallel $(nproc)")
	end
end, { desc = "CMake Build (Debug)" })

keymap.set("n", "<leader>mc", function()
	local project_root = find_project_root()
	if vim.fn.has("win32") == 1 then
		vim.cmd("!rmdir /s /q " .. project_root .. "\\build")
	else
		vim.cmd("!rm -rf " .. project_root .. "/build")
	end
end, { desc = "CMake Clean" })

keymap.set("n", "<leader>mr", function()
	local project_root = find_project_root()
	run_in_terminal("cd " .. project_root .. " && rm -rf build && cmake -S . -B build -G Ninja -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_COLOR_DIAGNOSTICS=ON && cmake --build build")
	vim.fn.system("cd " .. project_root .. " && ln -sf build/compile_commands.json compile_commands.json")
end, { desc = "CMake Rebuild (Ninja)" })

-- Run whatever executable lives in the current project's build/ directory
-- (found via find_project_root() above), instead of one hardcoded project.
keymap.set("n", "<leader>mx", function()
	local project_root = find_project_root()
	local build_dir = project_root .. "/build"

	if vim.fn.isdirectory(build_dir) == 0 then
		print("No build/ directory found under " .. project_root .. ". Build first with <leader>mb")
		return
	end

	if vim.fn.has("win32") == 1 then
		local candidates = vim.fn.glob(build_dir .. "/**/*.exe", true, true)
		if #candidates == 0 then
			print("No .exe found under " .. build_dir)
			return
		end
		vim.cmd('!start cmd /k "' .. candidates[1] .. '"')
		return
	end

	-- Find the first executable file directly inside build/ (skips
	-- CMake's own generated subdirectories like CMakeFiles/)
	local entries = vim.fn.glob(build_dir .. "/*", false, true)
	local exe = nil
	for _, entry in ipairs(entries) do
		if vim.fn.isdirectory(entry) == 0 and vim.fn.executable(entry) == 1 then
			exe = entry
			break
		end
	end

	if exe then
		run_in_terminal(vim.fn.shellescape(exe))
	else
		print("No executable found in " .. build_dir .. ". Build first with <leader>mb")
	end
end, { desc = "Run CMake executable" })

-- ================================================================
-- COMPLETION TOGGLE
-- ================================================================

-- Toggle autocomplete on/off (blink.cmp reads vim.g.blink_cmp_disabled, see blink-cmp.lua)
keymap.set({ "n", "i" }, "<leader>tc", function()
	vim.g.blink_cmp_disabled = not vim.g.blink_cmp_disabled
	if vim.g.blink_cmp_disabled then
		pcall(function() require("blink.cmp").hide() end)
		print("✗ Autocomplete disabled")
	else
		print("✓ Autocomplete enabled")
	end
end, { desc = "Toggle autocomplete" })

-- ================================================================
-- MARKS (Jump Marking)
-- ================================================================
-- Note: Native Vim marks are set with 'm{a-z}' for local marks
-- and 'm{A-Z}' for global marks. Use native 'm' command or the
-- <leader>ms helper below.

-- Custom function to handle mark jumping
local function jump_to_mark()
	local char = vim.fn.getchar()
	local mark_char = vim.fn.nr2char(char)
	vim.cmd("normal! '" .. mark_char)
end

-- Jump to mark
vim.keymap.set("n", "<leader>j", jump_to_mark, { desc = "Jump to mark" })

-- Show all marks
vim.keymap.set("n", "<leader>mM", ":marks<cr>", { desc = "Show all marks" })

-- Set mark helper (prompts for letter)
vim.keymap.set("n", "<leader>ms", function()
	-- Use feedkeys to properly enter mark mode
	vim.notify("Setting mark - press a letter (a-z local, A-Z global)", vim.log.levels.INFO)
	vim.api.nvim_feedkeys("m", "n", false)
end, { desc = "Set mark (prompts for letter)" })

-- Quick mark deletion keymaps  
vim.keymap.set("n", "<leader>md", ":delmarks a-z<cr>", { desc = "Delete lowercase marks" })
vim.keymap.set("n", "<leader>mD", ":delmarks A-Z<cr>", { desc = "Delete uppercase marks" })

-- ================================================================
-- FILE OPENING (Images, PDFs, etc.)
-- ================================================================

-- Smart open file externally (works for file under cursor OR current buffer)
keymap.set("n", "<leader>o", function()
	-- First try to get file under cursor
	local file = vim.fn.expand("<cfile>")
	
	-- If no file under cursor, use current buffer
	if not file or file == "" then
		file = vim.api.nvim_buf_get_name(0)
	end
	
	if file and file ~= "" then
		vim.fn.system((vim.fn.has("mac") == 1 and "open" or "xdg-open") .. " '" .. file .. "' &")
		vim.notify("Opened: " .. vim.fn.fnamemodify(file, ":t"))
	else
		vim.notify("No file to open", vim.log.levels.WARN)
	end
end, { desc = "Open file externally (smart)" })

-- ================================================================
-- DOXYGEN DOCUMENTATION
-- ================================================================

-- Generate Doxygen documentation
keymap.set("n", "<leader>dg", ":!doxygen<CR>", { desc = "Generate Doxygen docs" })

-- View Doxygen documentation
keymap.set("n", "<leader>dv", function()
	vim.fn.system((vim.fn.has("mac") == 1 and "open" or "xdg-open") .. " docs/html/index.html &")
end, { desc = "View Doxygen docs" })

-- Clean Doxygen documentation
keymap.set("n", "<leader>dc", ":!rm -rf docs<CR>", { desc = "Clean Doxygen docs" })

-- ================================================================
-- LSP UTILITIES
-- ================================================================

-- LSP log cleanup
keymap.set("n", "<leader>lc", function()
	local log_path = vim.lsp.get_log_path()
	if log_path then
		local file = io.open(log_path, "w")
		if file then
			file:write("-- LSP log file manually cleared\n")
			file:close()
			vim.notify("LSP log file cleared", vim.log.levels.INFO)
		end
	end
end, { desc = "Clear LSP log file" })
