from docx.opc.constants import RELATIONSHIP_TYPE as RT

def separar_url(parts):
    out = []
    for txt, f in parts:
        for tok in re.split(r'(https?://\S+)', txt):
            if not tok: continue
            if tok.startswith('http'):
                m = re.match(r'(.*?)([.,;:)]*)$', tok)
                out.append((m.group(1), dict(f, url=m.group(1))))
                if m.group(2): out.append((m.group(2), f))
            else:
                out.append((tok, f))
    return out

def set_text(p, parts):
    parts = separar_url(parts)
    """parts: lista de (texto, dict) con claves b/i; reutiliza el formato del primer run."""
    runs = p.runs
    base = copy.deepcopy(runs[0]._r) if runs else None
    for r in runs: r._r.getparent().remove(r._r)
    for txt, f in parts:
        r = copy.deepcopy(base)
        for c in list(r):
            if c.tag != W + 'rPr': r.remove(c)
        rp = r.find(W + 'rPr')
        if rp is not None:
            for tag in ('b', 'bCs', 'i', 'iCs', 'vertAlign'):
                for x in rp.findall(W + tag): rp.remove(x)
        t = OxmlElement('w:t'); t.text = txt; t.set(qn('xml:space'), 'preserve'); r.append(t)
        if f.get('url'):
            h = OxmlElement('w:hyperlink')
            h.set(qn('r:id'), p.part.relate_to(f['url'], RT.HYPERLINK, is_external=True))
            h.append(r); p._p.append(h)
        else:
            p._p.append(r)
        run = docx.text.run.Run(r, p)
        if f.get('b'): run.bold = True
        if f.get('i'): run.italic = True
        if f.get('url'):
            run.font.color.rgb = docx.shared.RGBColor(0x05, 0x63, 0xC1); run.font.underline = True
        if f.get('sub'): run.font.subscript = True

def inline(s):
    """Convierte **negrita** y *cursiva* en partes."""
    parts = []
    for tok in re.split(r'(\*\*[^*]+\*\*|\*[^*]+\*)', s):
        if not tok: continue
        if tok.startswith('**'): parts.append((tok[2:-2], {'b': 1}))
        elif tok.startswith('*'): parts.append((tok[1:-1], {'i': 1}))
        else: parts.append((tok, {}))
    return parts

