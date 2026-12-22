vim.g.molten_auto_open_output = false
vim.g.molten_open_cmd = "xdg-open"
vim.g.molten_wrap_output = true
vim.g.molten_output_show_exec_time = true
vim.g.molten_output_win_hide_on_leave = false
vim.g.molten_virt_text_output = true
vim.g.molten_output_virt_lines = true
vim.g.molten_cover_empty_lines = true
vim.g.molten_output_truncate = "bottom"
vim.g.molten_virt_text_max_lines = 20
--vim.g.molten_output = "pane"

vim.keymap.set("n", "<localleader>mi", ":MoltenInit<CR>",
    { silent = true, desc = "Initialize the plugin" })
vim.keymap.set("n", "<localleader>e", ":MoltenEvaluateOperator<CR>",
    { silent = true, desc = "run operator selection" })
vim.keymap.set("n", "<localleader>rl", ":MoltenEvaluateLine<CR>",
    { silent = true, desc = "evaluate line" })
vim.keymap.set("n", "<localleader>rr", ":MoltenReevaluateCell<CR>",
    { silent = true, desc = "re-evaluate cell" })
vim.keymap.set("v", "<localleader>r", ":<C-u>MoltenEvaluateVisual<CR>gv",
    { silent = true, desc = "evaluate visual selection" })
vim.keymap.set("n", "<localleader>rd", ":MoltenDelete<CR>",
    { silent = true, desc = "molten delete cell" })
vim.keymap.set("n", "<localleader>oh", ":MoltenHideOutput<CR>",
    { silent = true, desc = "hide output" })
vim.keymap.set("n", "<localleader>os", ":noautocmd MoltenEnterOutput<CR>",
    { silent = true, desc = "show/enter output" })
-- Manual (recommended): map a key, like RStudio's Zoom button
vim.keymap.set("n", "<localleader>op", ":MoltenImagePopup<CR>",
    { silent = true, desc = "pop out image output" })
vim.keymap.set("n", "<localleader>rn", ":MoltenNext<CR>")
vim.keymap.set("n", "<localleader>rp", ":MoltenPrev<CR>")


vim.g.molten_image_provider = "image.nvim"
vim.g.molten_image_location = "float"
-- Max dimensions of the floating output window (image scales to fit)
vim.g.molten_output_win_max_width = 80 -- your favorite number :)
vim.g.molten_output_win_max_height = 30
-- Should the window cover the number/sign column:
vim.g.molten_output_win_cover_gutter = true





-- Options
vim.g.molten_use_border_highlights = true -- color border by cell state
vim.g.molten_virt_lines_off_by_1 = false   -- see "line between" below

-- Output rendered as virtual text: quiet raised block
vim.api.nvim_set_hl(0, "MoltenVirtualText", {
    bg = "#313244", -- surface0
    fg = "#cdd6f4", -- text
})

vim.api.nvim_set_hl(0, "MoltenVirtualText", {
    bg = "#313244", -- surface0
    fg = "#a6adc8", -- subtext0
    italic = true,
})

-- Evaluated cell: barely-there tint
vim.api.nvim_set_hl(0, "MoltenCell", {
    bg = "#262637", -- or just leave the default CursorLine
})

-- Floating output window
vim.api.nvim_set_hl(0, "MoltenOutputWin", {
    bg = "#1e1e2e", -- base
    fg = "#cdd6f4", -- text
})
vim.api.nvim_set_hl(0, "MoltenOutputFooter", {
    fg = "#6c7086", -- overlay0, dimmed footer
})
vim.api.nvim_set_hl(0, "MoltenOutputBorder", {
    fg = "#89b4fa", -- blue (also used while cell is running)
})
vim.api.nvim_set_hl(0, "MoltenOutputBorderSuccess", {
    fg = "#a6e3a1", -- green
})
vim.api.nvim_set_hl(0, "MoltenOutputBorderFail", {
    fg = "#f38ba8", -- red
})
