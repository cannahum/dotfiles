return {
  "folke/flash.nvim",
  -- flash.nvim stopped labeling `/` search hits by default in 2024-05 (2411de6).
  -- Turn it back on; <c-s> in the cmdline toggles it per search.
  opts = { modes = { search = { enabled = true } } },
}
