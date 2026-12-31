const fs = require('fs');
const d = require('docx');
const { Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType, Table, TableRow, TableCell,
  WidthType, BorderStyle, ShadingType, Footer, Header, PageNumber, LevelFormat, PageBreak } = d;
const content = require('./content.js');

const FONT = 'Georgia';
const INK = '2B2B2B';
const ACCENT = '7A1F1F';

function runs(text, base = {}) {
  return text.split(/(\*\*[^*]+\*\*)/).filter(Boolean).map(t =>
    t.startsWith('**') ? new TextRun({ text: t.slice(2, -2), bold: true, font: FONT, ...base })
                       : new TextRun({ text: t, font: FONT, ...base }));
}
const body = (t) => new Paragraph({ children: runs(t), spacing: { after: 160, line: 340 }, alignment: AlignmentType.JUSTIFIED });
const border = { style: BorderStyle.SINGLE, size: 4, color: 'BBBBBB' };
const borders = { top: border, bottom: border, left: border, right: border };

function table(o) {
  const total = o.cols.reduce((a, b) => a + b, 0);
  const mk = (txt, w, head) => new TableCell({
    width: { size: w, type: WidthType.DXA }, borders,
    shading: head ? { fill: 'EFE7DD', type: ShadingType.CLEAR, color: 'auto' } : undefined,
    margins: { top: 80, bottom: 80, left: 120, right: 120 },
    children: [new Paragraph({ children: [new TextRun({ text: txt, font: FONT, size: 21, bold: !!head })], spacing: { after: 0 } })]
  });
  return new Table({
    width: { size: total, type: WidthType.DXA }, columnWidths: o.cols,
    rows: [new TableRow({ tableHeader: true, children: o.head.map((h, i) => mk(h, o.cols[i], true)) }),
      ...o.rows.map(r => new TableRow({ cantSplit: true, children: r.map((c, i) => mk(c, o.cols[i], false)) }))]
  });
}

const children = [];
let first = true;
for (const b of content) {
  const k = b[0];
  if (k === 'cover') {
    children.push(new Paragraph({ spacing: { before: 3200 }, children: [] }));
    children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 },
      children: [new TextRun({ text: 'HAZAMA', font: FONT, size: 120, bold: true, color: ACCENT, characterSpacing: 120 })] }));
    children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 600 },
      border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: ACCENT, space: 12 } }, children: [] }));
    children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 },
      children: [new TextRun({ text: 'O Despertar das Varinhas', font: FONT, size: 44, color: INK })] }));
    children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 2400 },
      children: [new TextRun({ text: 'História e jogo, refeitos para o Roblox', font: FONT, size: 26, italics: true, color: '666666' })] }));
    children.push(new Paragraph({ alignment: AlignmentType.CENTER,
      children: [new TextRun({ text: 'Versão 21, 30 de dezembro de 2026', font: FONT, size: 22, color: '666666' })] }));
    children.push(new Paragraph({ children: [new PageBreak()] }));
  } else if (k === 'chapter') {
    const num = b[1];
    children.push(new Paragraph({ pageBreakBefore: true, spacing: { before: 0, after: 60 }, keepNext: true,
      children: [new TextRun({ text: num.toUpperCase(), font: FONT, size: 22, color: ACCENT, characterSpacing: 60 })] }));
    children.push(new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: b[2], font: FONT })] }));
  } else if (k === 'h1') {
    children.push(new Paragraph({ pageBreakBefore: b[1] !== 'Antes de começar', heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: b[1], font: FONT })] }));
  } else if (k === 'h2') {
    children.push(new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun({ text: b[1], font: FONT })] }));
  } else if (k === 'h3') {
    children.push(new Paragraph({ heading: HeadingLevel.HEADING_3, children: [new TextRun({ text: b[1], font: FONT })] }));
  } else if (k === 'p') {
    children.push(body(b[1]));
  } else if (k === 'q') {
    children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 200, after: 260, line: 340 },
      indent: { left: 720, right: 720 },
      border: { left: { style: BorderStyle.SINGLE, size: 12, color: ACCENT, space: 12 } },
      children: [new TextRun({ text: b[1], font: FONT, italics: true, size: 25, color: ACCENT })] }));
  } else if (k === 'note') {
    children.push(new Paragraph({ spacing: { before: 120, after: 200, line: 320 },
      shading: { fill: 'F6F1EA', type: ShadingType.CLEAR, color: 'auto' },
      children: [new TextRun({ text: b[1], font: FONT, italics: true, size: 21, color: '555555' })] }));
  } else if (k === 'center') {
    children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 400, after: 160 },
      children: [new TextRun({ text: b[1], font: FONT, size: 26, bold: true, color: ACCENT, characterSpacing: 40 })] }));
  } else if (k === 'ol' || k === 'ol2') {
    const ref = k === 'ol' ? 'steps' : 'toc';
    // cada lista usa uma instância própria de numeração
    const inst = children.filter(c => c.__list).length;
    b[1].forEach(t => {
      const para = new Paragraph({ numbering: { reference: ref, level: 0, instance: inst + (k === 'ol2' ? 100 : 0) },
        children: runs(t), spacing: { after: k === 'ol2' ? 30 : 80, line: k === 'ol2' ? 280 : 320 } });
      children.push(para);
    });
    children.push(Object.assign(new Paragraph({ children: [], spacing: { after: 120 } }), { __list: true }));
  } else if (k === 'table') {
    children.push(table(b[1]));
    children.push(new Paragraph({ children: [], spacing: { after: 160 } }));
  }
}

const headingStyle = (size, before, after, color) => ({
  run: { font: FONT, size, bold: true, color },
  paragraph: { spacing: { before, after }, keepNext: true }
});

const doc = new Document({
  creator: 'Hazama', title: 'Hazama: O Despertar das Varinhas',
  styles: {
    default: { document: { run: { font: FONT, size: 23, color: INK } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...headingStyle(44, 0, 280, INK), paragraph: { spacing: { before: 0, after: 280 }, keepNext: true, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...headingStyle(30, 360, 140, ACCENT), paragraph: { spacing: { before: 360, after: 140 }, keepNext: true, outlineLevel: 1 } },
      { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...headingStyle(25, 240, 100, INK), paragraph: { spacing: { before: 240, after: 100 }, keepNext: true, outlineLevel: 2 } }
    ]
  },
  numbering: { config: [
    { reference: 'steps', levels: [{ level: 0, format: LevelFormat.DECIMAL, text: '%1.', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720, hanging: 360 } } } }] },
    { reference: 'toc', levels: [{ level: 0, format: LevelFormat.DECIMAL, text: '%1.', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720, hanging: 360 } } } }] }
  ] },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1440, bottom: 1440, left: 1440, right: 1440 } }, titlePage: true },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new TextRun({ text: 'HAZAMA', font: FONT, size: 18, color: '999999', characterSpacing: 60 })] })] }), first: new Header({ children: [new Paragraph({ children: [] })] }) },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 20, color: '777777' })] })] }), first: new Footer({ children: [new Paragraph({ children: [] })] }) },
    children
  }]
});

Packer.toBuffer(doc).then(buf => { fs.writeFileSync(__dirname + '/../Hazama O Despertar das Varinhas.docx', buf); console.log('ok', buf.length); });
