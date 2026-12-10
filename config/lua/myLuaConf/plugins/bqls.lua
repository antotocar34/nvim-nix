vim.filetype.add({ extension = { bqsql = "sql" } })

return {
  "bqls",
  for_cat = 'bquery',
  lsp = {
    filetypes = { 'sql' },
    settings = {
      project_id = "king-antoine-carnec-dev",
      location = "EU",
    },
  },
}
