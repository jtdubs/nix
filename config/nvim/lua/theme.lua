local colors = {
    nord1  = '#${palette.night1}',
    nord3  = '#${palette.night3}',
    nord5  = '#${palette.snow1}',
    nord6  = '#${palette.snow2}',
    nord7  = '#${palette.frost0}',
    nord8  = '#${palette.frost1}',
    nord13 = '#${palette.auroraYellow}',
}
return {
    normal = {
    a = { fg = colors.nord1, bg = colors.nord8, gui = 'bold' },
    b = { fg = colors.nord5, bg = colors.nord1 },
    c = { fg = colors.nord5, bg = colors.nord3 },
    },
    insert = { a = { fg = colors.nord1, bg = colors.nord6, gui = 'bold' } },
    visual = { a = { fg = colors.nord1, bg = colors.nord7, gui = 'bold' } },
    replace = { a = { fg = colors.nord1, bg = colors.nord13, gui = 'bold' } },
    inactive = {
    a = { fg = colors.nord1, bg = colors.nord8, gui = 'bold' },
    b = { fg = colors.nord5, bg = colors.nord1 },
    c = { fg = colors.nord5, bg = colors.nord1 },
    },
}
