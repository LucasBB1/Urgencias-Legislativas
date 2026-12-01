# -*- coding: utf-8 -*-
# Arma el Documento de trabajo N.° 9 a partir de la plantilla de los documentos de trabajo y del manuscrito.
import docx, copy, re, sys
from docx.shared import Pt, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
import os; BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '')
TPL = BASE + 'documento/plantilla.docx'
OUT = sys.argv[1] if len(sys.argv) > 1 else BASE + 'documento/Bottinelli-Baltra_2026_Urgencias-Legislativas.docx'
DOI_DOC = os.environ.get('DOI_DOC', 'XXXXXXXX'); DOI_COD = os.environ.get('DOI_COD', 'XXXXXXXX')
REPO = 'https://github.com/LucasBB1/Urgencias-Legislativas'
TITULO = 'Todo es urgente: la inflación de las urgencias legislativas del Ejecutivo chileno frente a un Congreso fragmentado, 2006–2026'
MD = open(BASE + 'documento/manuscrito.md').read()
d = docx.Document(TPL); body = d.element.body; P = d.paragraphs
exec(open(BASE + 'documento/_helpers.py').read())
tpl = {'h1': P[35]._p, 'h2': P[44]._p, 'body': P[36]._p, 'ref': P[137]._p, 'lab': P[61]._p, 'tit': P[62]._p,
       'nota': P[63]._p, 'draw': P[90]._p, 'li': P[24]._p, 'res': P[18]._p}
tpl = {k: copy.deepcopy(v) for k, v in tpl.items()}
def newp(kind, parts, anchor):
    el = copy.deepcopy(tpl[kind]); anchor.addnext(el)
    p = docx.text.paragraph.Paragraph(el, d._body)
    if kind != 'draw': set_text(p, parts)
    return p, el

_set_text_orig = set_text
def set_text(p, parts):
    hs = p._p.findall(W + 'hyperlink')
    if hs and not p.runs:
        r0 = hs[0].find(W + 'r'); p._p.append(copy.deepcopy(r0))
    for h in hs: p._p.remove(h)
    _set_text_orig(p, parts)
# ---------- portada y preliminares ----------
set_text(P[1], [('Documento de trabajo N.° 9', {})])
set_text(P[4], [(TITULO, {'b': 1})])
set_text(P[15], [('Diciembre de 2026', {})])
set_text(P[12], [(f'Datos y código: {REPO}. Todas las cifras provienen de los registros oficiales de tramitación del Senado y de los datos abiertos de la Cámara, y son reproducibles con el código publicado.', {'i': 1})])
res = re.search(r'## Resumen\n\n(.+?)\n\n\*\*Palabras clave:\*\* (.+?)\n', MD, re.S)
abs_ = re.search(r'## Abstract\n\n(.+?)\n\n\*\*Keywords:\*\* (.+?)\n', MD, re.S)
def multi(p0, text):
    ps = [x.strip() for x in text.strip().split('\n\n') if x.strip()]
    set_text(p0, [(ps[0], {})]); a = p0._p
    for x in ps[1:]:
        _, a = newp('res', [(x, {})], a)
set_text(P[19], [('Palabras clave:', {'i': 1}), (' ' + res.group(2).strip(), {})])
set_text(P[22], [('Keywords:', {'i': 1}), (' ' + abs_.group(2).strip(), {})])
HALL = [
    ('El uso de urgencias se duplicó', ': los gobiernos de Piñera II y Boric presentaron entre 112 y 119 urgencias por mes, frente a entre 42 y 72 en los gobiernos anteriores a 2018.'),
    ('Más discusión inmediata', ': la urgencia más exigente pasó de alrededor de 10% a cerca de 20% de las urgencias, y la mitad de los mensajes recibió al menos una.'),
    ('Urgencias que se renuevan', ': más de la mitad de las urgencias renuevan una anterior sobre el mismo proyecto, y en el gobierno de Piñera II la proporción llegó a 77%.'),
    ('Inflación sin devaluación', ': el efecto de cada tipo de urgencia sobre la probabilidad de despacho es prácticamente igual antes y después de 2018.'),
    ('Sin urgencia, casi nada avanza', ': desde 2018, la probabilidad diaria de despacho de un mensaje sin urgencia cayó a una cuarta parte de la que tenía antes.'),
    ('Menos oficialismo, más urgencias', ': el uso de urgencias es mayor cuanto menor es el peso del gobierno en la Cámara (correlación de −0,78 entre seis gobiernos), aunque esa relación coincide con el cambio de sistema electoral.'),
]
for i, (a_, b_) in enumerate(HALL): set_text(P[24 + i], [(a_, {'b': 1}), (b_, {})])
set_text(P[31], [('Bottinelli Baltra, L. (2026). ', {}), (TITULO, {'i': 1}), (f' (Documento de trabajo N.° 9). https://doi.org/10.5281/zenodo.{DOI_DOC}', {})])
set_text(P[33], [(f'Los datos procesados y el código en R (scripts 00 a 05) están disponibles en {REPO} bajo licencia MIT (código) y CC BY 4.0 (datos, tablas, figuras y texto). El repositorio incluye el historial de tramitación y urgencias descargado del servicio de datos del Senado, la lista de mensajes de los datos abiertos de la Cámara y la composición del Congreso por período. El código y los datos están archivados en Zenodo, en https://doi.org/10.5281/zenodo.{DOI_COD}.', {})])
set_text(P[34], [(TITULO, {'b': 1})])
P[20].paragraph_format.page_break_before = True
multi(P[21], abs_.group(1)); multi(P[18], res.group(1))

start = P[35]._p; el = start
while el is not None and el.tag != W + 'sectPr':
    nxt = el.getnext(); body.remove(el); el = nxt
anchor = P[34]._p
exec(open(BASE + 'documento/_tables.py').read())
exec(open(BASE + 'documento/_hk.py').read())

FIG = {
 1: ('fig1_urgencias_por_mes.png', 'Urgencias presentadas por mes de gobierno, por tipo',
     'Urgencias presentadas por cada gobierno sobre los mensajes ingresados desde marzo de 2006. El gobierno de Kast incluye hasta el 30 de noviembre de 2026. Elaboración propia con datos del Senado y de la Cámara de Diputadas y Diputados.'),
 2: ('fig2_kaplan_meier.png', 'Proporción de mensajes aún no despachados según los meses transcurridos desde su ingreso, por gobierno',
     'Estimador de Kaplan-Meier, excluidos los tratados internacionales. Los mensajes en tramitación, archivados o retirados se tratan como censurados. Elaboración propia con datos del Senado.'),
 3: ('fig3_hr_urgencia_gobierno.png', 'Razón de riesgos de despacho con una urgencia vigente, por gobierno en funciones',
     'Modelo de Cox con covariables que cambian en el tiempo e interacción entre urgencia vigente y gobierno, con intervalos de confianza de 95% agrupados por mensaje. Escala logarítmica. Elaboración propia con datos del Senado.'),
 4: ('fig4_oficialismo_urgencias.png', 'Escaños del oficialismo en la Cámara y urgencias por mes de gobierno',
     'Escaños de la coalición de gobierno en la elección parlamentaria anterior a cada período. La línea vertical marca la mayoría absoluta. Elaboración propia con datos del Senado y resultados electorales oficiales.'),
}
def add_figure(n, anchor):
    f, tit, nota = FIG[n]
    p, a = newp('lab', [(f'Figura {n}', {'b': 1})], anchor); p.paragraph_format.keep_with_next = True
    p, a = newp('tit', [(tit, {'i': 1})], a); p.paragraph_format.keep_with_next = True
    p, a = newp('draw', [], a)
    for r in list(p.runs): r._r.getparent().remove(r._r)
    p.add_run().add_picture(BASE + 'output/figuras/' + f, width=Inches(6.0)); p.paragraph_format.keep_with_next = True
    p, a = newp('nota', [('Nota.', {'i': 1}), (' ' + nota, {})], a)
    return a
ANEXO_TAB = {'Anexo A': ('Tabla A1', 'Renovaciones y cadenas de urgencias por gobierno'),
             'Anexo B': ('Tabla B1', 'Modelos de intensidad del uso de urgencias'),
             'Anexo C': ('Tabla C1', 'Razón de riesgos de una urgencia vigente y despacho sin urgencia por gobierno'),
}

def emit(text, anchor):
    lines = text.split('\n'); i = 0; cur = None; pending = None; in_refs = False
    while i < len(lines):
        l = lines[i]
        if not l.strip(): i += 1; continue
        m = re.match(r'^\[\[FIGURA (\d+)\]\]$', l.strip())
        if m: anchor = add_figure(int(m.group(1)), anchor); i += 1; continue
        if l.startswith('#### '):
            p, anchor = newp('body', [(l[5:].strip(), {'b': 1, 'i': 1})], anchor)
            p.paragraph_format.keep_with_next = True; p.paragraph_format.first_line_indent = 0
            p.paragraph_format.space_before = Pt(6); i += 1; continue
        if l.startswith('#'):
            txt = l.lstrip('#').strip()
            if txt in ('Resumen', 'Abstract'):
                i += 1
                while i < len(lines) and not lines[i].startswith('#'): i += 1
                continue
            if txt == 'Referencias' or txt.startswith('Anexo'):
                p, anchor = newp('h1', [(txt, {})], anchor); p.paragraph_format.page_break_before = True
                in_refs = txt == 'Referencias'; cur = txt[:7] if txt.startswith('Anexo') else None
                i += 1; continue
            kind, t2 = heading_kind(txt)
            p, anchor = newp('h2' if kind != 'h1' else 'h1', [(t2, {})], anchor); i += 1; continue
        if l.startswith('|'):
            j = i
            while j < len(lines) and lines[j].startswith('|'): j += 1
            rows = parse_table(lines[i:j])
            if pending is None and cur in ANEXO_TAB: pending = ANEXO_TAB[cur]
            if pending:
                p, anchor = newp('lab', [(pending[0], {'b': 1})], anchor); p.paragraph_format.keep_with_next = True
                p, anchor = newp('tit', [(pending[1], {'i': 1})], anchor); p.paragraph_format.keep_with_next = True
                pending = None
            nc = len(rows[0]); size = 8 if nc >= 8 else 8.5 if nc >= 6 or cur else 9.5
            widths = None
            if nc >= 5:
                first = 2600 if nc <= 6 else 1500
                if rows[0][0] in ('Distrito',) and nc >= 8: first = 800
                k = nc - 1; rest = (9360 - first) // k; widths = [first] + [rest] * k
                if rows[0][:3] == ['Distrito', 'Partido', 'Candidato']: widths = [900, 2700, 3300, 1200, 1260]
                if rows[0][0] == 'Distrito' and nc == 10: widths = [700, 1500, 1000, 1000, 800, 800, 800, 900, 900, 960]
                if rows[0][0] == 'Circunscripción' and nc == 6: widths = [1300, 2300, 1700, 2300, 900, 860]
                if rows[0][0] == 'Bloque o coalición': widths = [2500, 1000, 1000, 1600, 1600, 1660]
            if nc == 3 and rows[0][0] == 'Lista': widths = [900, 6460, 2000]
            if nc == 2 and rows[0][0] == 'Sector': widths = [1500, 7860]
            if nc == 8 and rows[0][0] == 'Gobierno': widths = [1300, 1000, 1150, 1150, 1250, 1150, 1180, 1180]
            if nc == 5 and rows[0][0] == 'Gobierno': widths = [2000, 3060, 1100, 1100, 2100]
            if nc == 4 and rows[0][0] == 'Término': widths = [3360, 2000, 2000, 2000]
            if nc == 4 and rows[0][0] == 'Modelo': widths = [3600, 2000, 2560, 1200]
            if nc == 4 and rows[0][0] == 'Gobierno': widths = [1800, 2000, 2560, 3000]
            if nc == 4 and rows[0][0] == 'Sector y gobierno': widths = [2400, 2600, 2600, 1760]
            if nc == 5 and rows[0][0] == 'Especificación': widths = [3360, 1500, 1500, 1500, 1500]
            if nc == 6 and rows[0][0] == 'Especificación': widths = [2700, 1450, 1450, 1450, 1160, 1150]
            if nc == 6 and rows[0][0] == 'Sector y gobierno': widths = [2160, 1200, 1300, 1500, 1700, 1500]
            anchor = make_table(rows, anchor, size=size, widths=widths); i = j; continue
        m = re.match(r'^\*\*Tabla ([A-Z]?\d+)\.\*\* (.+)$', l)
        if m: pending = (f'Tabla {m.group(1)}', m.group(2).strip()); i += 1; continue
        if l.startswith('*Nota.*'):
            p, anchor = newp('nota', [('Nota.', {'i': 1}), (' ', {})] + inline(l[7:].strip()), anchor); i += 1; continue
        if l.startswith('- '):
            p, anchor = newp('li', inline(l[2:].strip()), anchor); i += 1; continue
        p, anchor = newp('ref' if in_refs else 'body', inline(l.strip()), anchor); i += 1
    return anchor
emit(MD[MD.index('## 1. Introducción'):], anchor)
d.save(OUT); print('ok', OUT)
