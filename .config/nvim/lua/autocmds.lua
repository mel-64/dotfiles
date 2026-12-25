vim.api.nvim_create_autocmd('PackChanged', {
  desc = 'run appropriate builds steps after plugin installation/update',
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'telescope-fzf-native.nvim' then
      RunBuild(name, { 'make' }, ev.data.path)
      return
    end

    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
      return
    end

    if name == 'blink.cmp' then
      vim.notify('Building blink, this might take a while..', vim.log.levels.INFO)
      RunBuild(name, { 'cargo', 'build', '--release' }, ev.data.path)
    end
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Briefly highlight when yanking text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op { 'yank' } end,
})
