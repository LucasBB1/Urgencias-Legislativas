# ---------- tablas ----------
def border(tcPr, sides):
    b = OxmlElement('w:tcBorders')
    for s in ('top', 'left', 'bottom', 'right'):
        e = OxmlElement(f'w:{s}')
        if s in sides: e.set(qn('w:val'), 'single'); e.set(qn('w:sz'), '6'); e.set(qn('w:color'), '000000')
        else: e.set(qn('w:val'), 'nil')
        b.append(e)
    tcPr.append(b)

def make_table(rows, anchor, size=10, widths=None):
    ncol = len(rows[0])
    total = 9360
    if widths is None:
        lens = [max(min(len(r[j]), 60) for r in rows) + 4 for j in range(ncol)]
        widths = [int(total * l / sum(lens)) for l in lens]
    tbl = OxmlElement('w:tbl')
    tp = OxmlElement('w:tblPr')
    tw = OxmlElement('w:tblW'); tw.set(qn('w:w'), str(total)); tw.set(qn('w:type'), 'dxa'); tp.append(tw)
    lay = OxmlElement('w:tblLayout'); lay.set(qn('w:type'), 'fixed'); tp.append(lay)
    cm = OxmlElement('w:tblCellMar')
    for s, v in (('left', 80), ('right', 80)):
        e = OxmlElement(f'w:{s}'); e.set(qn('w:w'), str(v)); e.set(qn('w:type'), 'dxa'); cm.append(e)
    tp.append(cm); tbl.append(tp)
    g = OxmlElement('w:tblGrid')
    for w in widths:
        c = OxmlElement('w:gridCol'); c.set(qn('w:w'), str(w)); g.append(c)
    tbl.append(g)
    for i, row in enumerate(rows):
        tr = OxmlElement('w:tr')
        trPr = OxmlElement('w:trPr')
        if i == 0: trPr.append(OxmlElement('w:tblHeader'))
        cs = OxmlElement('w:cantSplit'); trPr.append(cs)
        tr.append(trPr)
        for j, txt in enumerate(row):
            tc = OxmlElement('w:tc'); tcPr = OxmlElement('w:tcPr')
            w_ = OxmlElement('w:tcW'); w_.set(qn('w:w'), str(widths[j])); w_.set(qn('w:type'), 'dxa'); tcPr.append(w_)
            sides = set()
            if i == 0: sides |= {'top', 'bottom'}
            if i == len(rows) - 1: sides.add('bottom')
            border(tcPr, sides)
            va = OxmlElement('w:vAlign'); va.set(qn('w:val'), 'center'); tcPr.append(va)
            tc.append(tcPr)
            p = OxmlElement('w:p'); pPr = OxmlElement('w:pPr')
            if len(rows) <= 15 or i == 0: pPr.append(OxmlElement('w:keepNext'))
            sp = OxmlElement('w:spacing'); sp.set(qn('w:before'), '40'); sp.set(qn('w:after'), '40'); sp.set(qn('w:line'), '240'); sp.set(qn('w:lineRule'), 'auto'); pPr.append(sp)
            ind = OxmlElement('w:ind'); ind.set(qn('w:firstLine'), '0'); pPr.append(ind)
            jc = OxmlElement('w:jc'); jc.set(qn('w:val'), 'left' if j == 0 or ncol >= 5 and j < 4 and len(txt) > 25 else 'center'); pPr.append(jc)
            p.append(pPr)
            para = docx.text.paragraph.Paragraph(p, d._body)
            tc.append(p)
            for txt_, f in inline(txt):
                r = para.add_run(txt_); r.font.size = Pt(size)
                if f.get('i'): r.italic = True
                if f.get('b'): r.bold = True
            tr.append(tc)
        tbl.append(tr)
    anchor.addnext(tbl)
    return tbl

def parse_table(lines):
    rows = []
    for l in lines:
        cells = [c.strip() for c in l.strip().strip('|').split('|')]
        if all(re.fullmatch(r'-+', c) for c in cells): continue
        rows.append(cells)
    return rows

