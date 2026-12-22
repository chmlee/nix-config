local ls = require("luasnip")
local s = ls.snippet
local i = ls.insert_node
local c = ls.choice_node
local sn = ls.snippet_node
local t = ls.text_node
local fmta = require("luasnip.extras.fmt").fmta

ls.setup()

-- Tab/S-Tab snippet jumping is handled by blink.cmp (snippet_forward/snippet_backward).
-- These keymaps cover what blink doesn't: manual expand and choice-node cycling.
vim.keymap.set({ "i" }, "<C-K>", function() ls.expand() end, { silent = true })
vim.keymap.set({ "i", "s" }, "<C-U>", function()
  if ls.choice_active() then ls.change_choice(1) end
end, { silent = true })

-- Code chunks are shared across markdown-like filetypes
ls.filetype_extend("quarto", { "markdown" })
ls.filetype_extend("rmd", { "markdown" })

--- Build a `.callout-<type>` fenced-div snippet with a title attribute:
---   ::: {.callout-type title="..."}
local function callout_snippet(trig, ctype, dscr)
  local template = ([[
    ::: {.callout-TYPE title="<>"}
    <>
    :::
  ]]):gsub("TYPE", ctype)
  return s({ trig = trig, dscr = dscr },
    fmta(template, {
      i(1, "title"),
      i(0),
    })
  )
end

--- Register a table of snippets for one or more filetypes.
--- Keep adding new `snippets.<lang> = { ... }` blocks below for future languages.
local snippets = {
  markdown = {
    s({ trig = "cellr", dscr = "R code chunk" },
      fmta([[
        ```{r}
        #| label: <>
        <>
        ```
      ]], { i(1, "label"), i(0) })
    ),
    s({ trig = "cellpy", dscr = "Python code chunk" },
      fmta([[
        ```{python}
        #| label: <>
        <>
        ```
      ]], { i(1, "label"), i(0) })
    ),
    s({ trig = "cellrfig", dscr = "R code chunk with figure metadata" },
      fmta([[
        ```{r}
        #| label: fig-<>
        #| fig-cap: "<>"
        #| fig-width: <>
        #| fig-height: <>
        <>
        ```
      ]], { i(1, "name"), i(2, "caption"), i(3, "6"), i(4, "4"), i(0) })
    ),
    s({ trig = "cellpyfig", dscr = "Python code chunk with figure metadata" },
      fmta([[
        ```{python}
        #| label: fig-<>
        #| fig-cap: "<>"
        #| fig-width: <>
        #| fig-height: <>
        <>
        ```
      ]], { i(1, "name"), i(2, "caption"), i(3, "6"), i(4, "4"), i(0) })
    ),
    s({ trig = "cellrtbl", dscr = "R code chunk with table metadata" },
      fmta([[
        ```{r}
        #| label: tbl-<>
        #| tbl-cap: "<>"
        <>
        ```
      ]], { i(1, "name"), i(2, "caption"), i(0) })
    ),
    s({ trig = "cellpytbl", dscr = "Python code chunk with table metadata" },
      fmta([[
        ```{python}
        #| label: tbl-<>
        #| tbl-cap: "<>"
        <>
        ```
      ]], { i(1, "name"), i(2, "caption"), i(0) })
    ),
    callout_snippet("callnote", "note", "Note callout"),
    callout_snippet("calltip", "tip", "Tip callout"),
    callout_snippet("callwarning", "warning", "Warning callout"),
    callout_snippet("callcaution", "caution", "Caution callout"),
    callout_snippet("callimportant", "important", "Important callout"),
  },
}

for filetype, snips in pairs(snippets) do
  ls.add_snippets(filetype, snips)
end

