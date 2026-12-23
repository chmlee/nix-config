require("codecompanion").setup({
  opts = {
    log_level = "INFO",
  },
  adapters = {
    http = {
      -- Chat: Mistral 5 Flash via api.mistral.ai (plan API credits)
      mistral = function()
        return require("codecompanion.adapters").extend("mistral", {
          env = {
            api_key = "MISTRAL_API_KEY",
          },
          schema = {
            model = {
              default = "mistral-5-flash",
              choices = {
                "mistral-5-flash",
                "mistral-5-nano",
              },
            },
            -- Mistral 5 reasoning models control sampling via
            -- reasoning_effort; 1.0 is the value they accept.
            temperature = {
              default = 1.0,
            },
          },
        })
      end,
      -- OpenRouter: DeepSeek V4.1 Flash 1214, daily driver / agentic pick
      openrouter = function()
        return require("codecompanion.adapters").extend("openrouter", {
          env = {
            api_key = "OPENROUTER_API_KEY",
          },
          schema = {
            model = {
              default = "deepseek/deepseek-v4.1-flash-1214",
            },
          },
        })
      end,
    },
  },
  interactions = {
    chat = {
      adapter = "mistral",
    },
    inline = {
      -- Inline: Nano for small, fast, immediately-reviewed edits
      adapter = {
        name = "mistral",
        model = "mistral-5-nano",
      },
    },
    cmd = {
      adapter = "mistral",
    },
  },
})

-- Actions palette
vim.keymap.set({ "n", "v" }, "<LocalLeader>J", "<cmd>CodeCompanionActions<cr>", { noremap = true, silent = true })
-- Chat buffer (toggle)
vim.keymap.set({ "n", "v" }, "<LocalLeader>jj", "<cmd>CodeCompanionChat Toggle<cr>", { noremap = true, silent = true })
-- Inline interaction: prompts for input, then edits the buffer in a diff.
-- In visual mode it scopes to the selection.
vim.keymap.set({ "n", "v" }, "<LocalLeader>ji", "<cmd>CodeCompanion<cr>", { noremap = true, silent = true })
-- Terminal command suggestion
vim.keymap.set({ "n", "v" }, "<LocalLeader>jc", "<cmd>CodeCompanionCmd<cr>", { noremap = true, silent = true })
