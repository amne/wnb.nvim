return {
  "sammaji/markdown-preview.nvim",
  cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  ft = { "markdown" },
  keys = {
    { "<leader>mp", "<cmd>MarkdownPreview<cr>",       ft = "markdown", desc = "Markdown preview" },
    { "<leader>ms", "<cmd>MarkdownPreviewStop<cr>",   ft = "markdown", desc = "Markdown preview stop" },
    { "<leader>mm", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown preview toggle" },
  },
}
