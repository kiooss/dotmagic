-- =============================================================================
--  init.lua --- Lua Config Entry file for neovim
-- =============================================================================
-- enable before the first require so util.debug / config.lazy are byte-cached too
if vim.loader then
  vim.loader.enable()
end

local debug = require("util.debug")

if vim.env.VIMCONFIG and debug.switch(vim.env.VIMCONFIG) ~= false then
  return
end

require("config.lazy")()
