-- https://github.com/ravitemer/mcphub.nvim
-- An MCP client for Neovim that seamlessly integrates MCP servers into
-- your editing workflow with an intuitive interface for managing,
-- testing, and using MCP servers with your favorite chat plugins.
return {
  {
    'ravitemer/mcphub.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    build = 'npm install -g mcp-hub@latest', -- Installs `mcp-hub` node binary globally
    config = function()
      require('mcphub').setup {
        extensions = {
          copilotchat = {
            enabled = true,
            convert_tools_to_functions = true, -- Convert MCP tools to CopilotChat functions
            convert_resources_to_functions = true, -- Convert MCP resources to CopilotChat functions
            add_mcp_prefix = false, -- Add "mcp_" prefix to function names
          },
        },
      }
    end,
  },
}
