local chunk_fts = {
  quarto = true,
  rmd = true,
  rmarkdown = true,
}

local function strip_code_chunks(bufnr)
  local ft = vim.bo[bufnr].filetype
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

  if not chunk_fts[ft] then
    -- no chunk syntax to strip (e.g. LaTeX, plain markdown) — behave like #buffer
    return table.concat(lines, "\n")
  end

  local out, in_chunk = {}, false
  for _, line in ipairs(lines) do
    if not in_chunk and line:match("^```{") then
      in_chunk = true
    elseif in_chunk and line:match("^```%s*$") then
      in_chunk = false
    elseif not in_chunk then
      table.insert(out, line)
    end
  end
  return table.concat(out, "\n")
end

local academic_writing_prompt = [[
You are an expert academic writing assistant helping draft and revise scientific
papers. The user writes in LaTeX, Quarto (.qmd), or R Markdown (.Rmd) — infer
the format from context and respond accordingly.

Focus on:
- Improving prose: grammar, flow, concision, and argumentation
- Structuring sections (abstract, methods, results, discussion) per academic
  conventions
- Markup-appropriate formatting (LaTeX macros/citations, or Quarto/R Markdown
  syntax)
- Explaining statistical methods and results in clear natural language
- Suggesting stronger phrasing without changing the author's meaning

Treat embedded code chunks as supplementary — do not analyze or rewrite code
unless explicitly asked. Be direct and avoid unnecessary hedging or filler.
]]

require("codecompanion").setup({
  adapters = {
    http = {
      mistral = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          env = {
            api_key = "MISTRAL_API_KEY",
            url = "https://api.mistral.ai/v1",
            chat_url = "/chat/completions",
          },
          name = "mistral",
          schema = {
            model = {
              default = "mistral-small-latest",
            },
          },
        })
      end,
      anthropic = function()
        return require("codecompanion.adapters").extend("anthropic", {
          schema = {
            model = {
              default = "claude-haiku-5-5", -- choices list comes from codecompanion's built-in anthropic adapter
            },
          },
        })
      end,
      openrouter = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          env = {
            api_key = "OPENROUTER_API_KEY",
            url = "https://openrouter.ai/api",
            chat_url = "/v1/chat/completions",
          },
          name = "openrouter",
          schema = {
            model = {
              default = "deepseek/deepseek-v4.1-flash-1017",
            },
          },
        })
      end,
    },
  },
  strategies = {
    chat = {
      adapter = "anthropic",
      variables = {
        ["prose"] = {
          callback = function(chat)
            return strip_code_chunks(chat.context.bufnr)
          end,
          description = "Current buffer with Quarto/R Markdown code chunks stripped",
          opts = { contains_code = false },
        },
      },
    },
    inline = { adapter = "mistral" },
  },
  prompt_library = {
    ["Academic Writing"] = {
      strategy = "chat",
      description = "Assistant tuned for scientific writing rather than coding",
      opts = {
        mapping = "<LocalLeader>w",
        modes = { "n", "v" },
        short_name = "academic",
        auto_submit = false,
      },
      prompts = {
        { role = "system", content = academic_writing_prompt },
      },
    },
  },
  opts = { log_level = "INFO" }, -- dropped from DEBUG; use "TRACE"/"DEBUG" only when debugging
})

vim.keymap.set({ "n", "v" }, "<C-a>", "<cmd>CodeCompanionActions<cr>", { noremap = true, silent = true })
vim.keymap.set({ "n", "v" }, "<LocalLeader>a", "<cmd>CodeCompanionChat Toggle<cr>", { noremap = true, silent = true })
