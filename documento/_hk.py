def heading_kind(txt):
    m = re.match(r'^(\d+(?:\.\d+)*)\.?\s+(.*)$', txt)
    if not m: return 'h1', txt
    num, rest = m.groups()
    lvl = num.count('.') + 1
    return ('h1' if lvl == 1 else 'h2' if lvl == 2 else 'h3'), f'{num}. {rest}'

