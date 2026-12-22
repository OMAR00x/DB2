/* Build the Word report for the DB2 project (Arabic, RTL). */
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType, Table, TableRow,
  TableCell, WidthType, BorderStyle, ShadingType, PageBreak, Header, Footer,
  PageNumber, ImageRun, VerticalAlign
} = require('docx');

const ROOT = 'D:/DB2';
const rp = (...p) => path.join(ROOT, ...p);
const read = (...p) => fs.readFileSync(rp(...p), 'utf8');
const out = (f) => read('output', f).replace(/\r/g, '');

const AR = { ascii: 'Calibri', hAnsi: 'Calibri', cs: 'Arial' };
const CODE = 'Consolas';
const C = { primary: '0B4F6C', secondary: '12506B', accent: '1B7F9E', gray: '5A6B78', border: 'C9D4DC', codeBg: 'F5F7F9', codeText: '1F2937', green: '1D7A2E', red: 'B3261E' };

const body = [];
const add = (...items) => {
  for (const it of items.flat(Infinity)) {
    if (it !== undefined && it !== null) body.push(it);
  }
};

const spacer = (after = 80) => new Paragraph({ spacing: { after, line: 120 }, children: [] });
const pageBreak = () => new Paragraph({ children: [new PageBreak()] });

function run(text, extra = {}) {
  return new TextRun({ text: String(text), rightToLeft: true, font: AR, size: 22, ...extra });
}

function para(text, o = {}) {
  const { bold = false, size = 22, color, align = AlignmentType.RIGHT, after = 120, before = 0, indentStart, italics = false } = o;
  return new Paragraph({
    bidirectional: true,
    alignment: align,
    spacing: { after, before, line: 320 },
    indent: indentStart ? { start: indentStart } : undefined,
    children: [new TextRun({
      text: String(text), rightToLeft: true, font: AR, size, bold, boldComplexScript: bold,
      italics, color
    })]
  });
}

function h1(text, o = {}) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    spacing: { before: o.before ?? 280, after: 180, line: 340 },
    pageBreakBefore: !!o.pageBreakBefore,
    border: { bottom: { style: BorderStyle.SINGLE, size: 10, color: C.accent, space: 5 } },
    children: [new TextRun({ text, rightToLeft: true, font: AR, size: 34, bold: true, boldComplexScript: true, color: C.primary })]
  });
}

function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    spacing: { before: 260, after: 110, line: 320 },
    children: [new TextRun({ text, rightToLeft: true, font: AR, size: 28, bold: true, boldComplexScript: true, color: C.secondary })]
  });
}

function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    spacing: { before: 180, after: 70, line: 300 },
    children: [new TextRun({ text, rightToLeft: true, font: AR, size: 23, bold: true, boldComplexScript: true, color: C.accent })]
  });
}

function bullet(text, level = 0) {
  return new Paragraph({
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    spacing: { after: 60, line: 310 },
    indent: { start: 280 + level * 260 },
    children: [new TextRun({
      text: (level === 0 ? '•  ' : '–  ') + text,
      rightToLeft: true, font: AR, size: 22
    })]
  });
}

function numItem(n, text) {
  return new Paragraph({
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    spacing: { after: 60, line: 310 },
    indent: { start: 280 },
    children: [new TextRun({ text: n + '.  ' + text, rightToLeft: true, font: AR, size: 22 })]
  });
}

function caption(text) {
  return new Paragraph({
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    spacing: { before: 70, after: 40, line: 250 },
    children: [new TextRun({ text, rightToLeft: true, font: AR, size: 17, bold: true, boldComplexScript: true, color: C.gray })]
  });
}

const thin = (color = C.border, size = 4) => ({ style: BorderStyle.SINGLE, size, color });
const tableBorders = (color = C.border, size = 4) => ({
  top: thin(color, size), bottom: thin(color, size), left: thin(color, size), right: thin(color, size),
  insideHorizontal: thin(color, 2), insideVertical: thin(color, 2)
});

function makeCodeTable(text, fontSize = 15) {
  const clean = String(text).replace(/\r/g, '').replace(/\t/g, '    ').replace(/\n+$/g, '');
  const lines = clean.split('\n');
  const children = lines.map((line) => new Paragraph({
    bidirectional: false,
    alignment: AlignmentType.LEFT,
    spacing: { before: 0, after: 0, line: 230 },
    children: [new TextRun({
      text: line.length ? line : ' ',
      font: CODE, size: fontSize, rightToLeft: false, color: C.codeText
    })]
  }));
  return new Table({
    width: { size: 100, type: WidthType.PERCENTAGE },
    borders: tableBorders('CBD5DF', 4),
    rows: [new TableRow({
      children: [new TableCell({
        width: { size: 100, type: WidthType.PERCENTAGE },
        shading: { fill: C.codeBg, type: ShadingType.CLEAR, color: 'auto' },
        margins: { top: 100, bottom: 100, left: 130, right: 130 },
        children
      })]
    })]
  });
}

function addCode(text, cap, fontSize = 15) {
  if (cap) add(caption(cap));
  add(makeCodeTable(text, fontSize), spacer(100));
}

function addCodeFile(relPath, cap, fontSize = 15) {
  addCode(read(...relPath.split('/')), cap || ('الكود: ' + relPath), fontSize);
}

function makeCell(text, header = false, fill) {
  return new TableCell({
    shading: fill ? { fill, type: ShadingType.CLEAR, color: 'auto' } : undefined,
    margins: { top: 65, bottom: 65, left: 100, right: 100 },
    verticalAlign: VerticalAlign.CENTER,
    children: [new Paragraph({
      bidirectional: true,
      alignment: AlignmentType.RIGHT,
      spacing: { before: 0, after: 0, line: 270 },
      children: [new TextRun({
        text: String(text), rightToLeft: true, font: AR, size: 19, bold: header,
        boldComplexScript: header, color: header ? '0B3C52' : '1C2430'
      })]
    })]
  });
}

function makeTable(headers, rows) {
  const headerRow = new TableRow({
    tableHeader: true,
    children: headers.map((x) => makeCell(x, true, 'DFEEF5'))
  });
  const dataRows = rows.map((r, i) => new TableRow({
    children: r.map((x) => makeCell(x, false, i % 2 ? 'F7FAFC' : undefined))
  }));
  return new Table({
    width: { size: 100, type: WidthType.PERCENTAGE },
    visuallyRightToLeft: true,
    borders: tableBorders(),
    rows: [headerRow, ...dataRows]
  });
}

function addTable(headers, rows, cap) {
  if (cap) add(caption(cap));
  add(makeTable(headers, rows), spacer(100));
}

function addBox(title, lines, fill = 'F1F8E9', borderColor = '4C9A2A') {
  const children = [];
  if (title) {
    children.push(new Paragraph({
      bidirectional: true, alignment: AlignmentType.RIGHT, spacing: { after: 50, line: 280 },
      children: [new TextRun({ text: title, rightToLeft: true, font: AR, size: 21, bold: true, boldComplexScript: true, color: borderColor })]
    }));
  }
  for (const line of lines) {
    children.push(new Paragraph({
      bidirectional: true, alignment: AlignmentType.RIGHT, spacing: { after: 40, line: 290 },
      children: [new TextRun({ text: line, rightToLeft: true, font: AR, size: 20 })]
    }));
  }
  const tbl = new Table({
    width: { size: 100, type: WidthType.PERCENTAGE },
    borders: tableBorders(borderColor, 5),
    rows: [new TableRow({ children: [new TableCell({
      shading: { fill, type: ShadingType.CLEAR, color: 'auto' },
      margins: { top: 110, bottom: 110, left: 150, right: 150 },
      children
    })] })]
  });
  add(tbl, spacer(100));
}

function addImage(file, widthPx, cap) {
  const buf = fs.readFileSync(rp(...file.split('/')));
  const w = buf.readUInt32BE(16), h = buf.readUInt32BE(20);
  const height = Math.round(widthPx * h / w);
  add(new Paragraph({
    alignment: AlignmentType.CENTER, spacing: { before: 80, after: 40 },
    children: [new ImageRun({ type: 'png', data: buf, transformation: { width: widthPx, height }, altText: { name: cap || 'schema diagram', description: cap || 'schema diagram' } })]
  }));
  if (cap) add(new Paragraph({
    alignment: AlignmentType.CENTER, bidirectional: true, spacing: { after: 140 },
    children: [new TextRun({ text: cap, rightToLeft: true, font: AR, size: 18, color: C.gray })]
  }));
}

function extractBetween(text, start, end) {
  const i = text.indexOf(start);
  if (i < 0) return '';
  const from = i + start.length;
  const j = end ? text.indexOf(end, from) : -1;
  return text.slice(from, j < 0 ? undefined : j).trim();
}

function planPart(text, startMarker, endMarker) {
  let s = text.indexOf(startMarker);
  if (s < 0) return '';
  s = text.indexOf('\n', s) + 1;
  let chunk = extractBetween(text, startMarker, endMarker);
  chunk = chunk.replace(/^=+\s*\n?/, '').replace(/\n=+\s*$/, '').trim();
  return chunk;
}

// ----------------------------------------------------------------------------
// Data extracted from real run outputs
// ----------------------------------------------------------------------------
const fullRun = out('full_run.txt');
const t9 = out('task9_tuning.txt');
const t10 = out('task10_tuning.txt');
const t9Before = planPart(t9, 'TASK 9 - EXPLAIN PLAN BEFORE THE INDEX', 'TASK 9 - EXPLAIN PLAN AFTER THE INDEX');
const t9After = planPart(t9, 'TASK 9 - EXPLAIN PLAN AFTER THE INDEX', 'PAYMENT_ID');
const t10Before = planPart(t10, 'TASK 10 - EXPLAIN PLAN BEFORE THE COVERING INDEXES', 'TASK 10 - EXPLAIN PLAN AFTER THE COVERING INDEXES');
const t10After = planPart(t10, 'TASK 10 - EXPLAIN PLAN AFTER THE COVERING INDEXES', 'TASK 10 - REPORT RESULT');
const deadA = out('deadlock_A.txt').trim();
const deadB = out('deadlock_B.txt').trim();
const deadDiag = out('deadlock_diag.txt').trim();
const safeA = out('safe_A.txt').trim();
const safeB = out('safe_B.txt').trim();

const schemaSql = read('sql', 'part2', '02_schema.sql');
const auditDdl = extractBetween(schemaSql, '-- ---------- Audit_Log (task 6) ----------', '-- ---------- Sequences for new rows ----------');
const auditTriggers = read('sql', 'part2', '11_audit_triggers_account.sql');
const accountTrigger = extractBetween(auditTriggers, '-- ---------- ACCOUNT (the main example asked in the project) ----------', '-- ---------- BRANCH ----------');

// ============================================================================
// COVER PAGE
// ============================================================================
const coverCenter = (text, o = {}) => new Paragraph({
  bidirectional: true, alignment: AlignmentType.CENTER,
  spacing: { before: o.before ?? 0, after: o.after ?? 120, line: o.line ?? 330 },
  children: [new TextRun({
    text, rightToLeft: true, font: AR, size: o.size ?? 24, bold: o.bold ?? false,
    boldComplexScript: o.bold ?? false, color: o.color
  })]
});

add(
  coverCenter('الجامعة العربية الدولية', { size: 32, bold: true, color: C.primary, before: 500, after: 80 }),
  coverCenter('كلية الهندسة المعلوماتية', { size: 24, bold: true, after: 40 }),
  coverCenter('قسم هندسة البرمجيات ونظم المعلومات', { size: 22, after: 500 }),
  coverCenter('وظيفة عملية قواعد المعطيات 2 (DB2)', { size: 26, bold: true, color: C.accent, after: 200 }),
  new Paragraph({
    alignment: AlignmentType.CENTER, spacing: { before: 100, after: 220 },
    border: { top: { style: BorderStyle.SINGLE, size: 12, color: C.primary, space: 8 } }, children: []
  }),
  coverCenter('تقرير مشروع', { size: 34, bold: true, color: C.primary, after: 80 }),
  coverCenter('إعداد بيئة Oracle وتصميم قاعدة بيانات نظام إدارة بنك', { size: 28, bold: true, after: 60 }),
  coverCenter('(Bank Management System)', { size: 24, color: C.gray, after: 700 })
);

addTable(
  ['البند', 'التفاصيل'],
  [
    ['المقرر', 'قواعد المعطيات 2 (DB2) — وظيفة عملية'],
    ['موضوع المشروع', 'الجزء الأول: إدارة بيئة Oracle (9 مهام) — الجزء الثاني: نظام إدارة بنك (PL/SQL وفهارس وتقارير)'],
    ['المجموعة', '................................................................'],
    ['إشراف المهندس العملي', '................................................................'],
    ['العام الدراسي', '2026 – 2027'],
    ['تاريخ التسليم', '22 / 12 / 2026']
  ]
);

add(pageBreak());

// ============================================================================
// GROUP INFORMATION
// ============================================================================
add(h1('بيانات المجموعة والمشروع', { before: 0 }));
add(para('يُملأ الجدول التالي بأسماء أعضاء المجموعة وأرقامهم الجامعية قبل تسليم التقرير. حسب تعليمات الوظيفة، عدد أفراد المجموعة من 4 إلى 5 كحد أقصى.'));

addTable(
  ['الرقم', 'الاسم الكامل', 'رقم الجامعة', 'الشعبة / المجموعة', 'ملاحظات'],
  [
    ['1', '', '', '', ''],
    ['2', '', '', '', ''],
    ['3', '', '', '', ''],
    ['4', '', '', '', ''],
    ['5', '', '', '', '']
  ],
  'جدول (1): أسماء أعضاء المجموعة'
);

add(h3('معلومات بيئة التنفيذ'));
addTable(
  ['العنصر', 'القيمة'],
  [
    ['نظام إدارة قاعدة البيانات', 'Oracle Database 11g Express Edition (11.2.0.2)'],
    ['اسم قاعدة البيانات (SID)', 'XE — المنفذ 1521 — المضيف localhost'],
    ['المستخدم صاحب المخطط', 'homeworku — كلمة المرور: Homework_2026'],
    ['المساحة الافتراضية للمستخدم', 'homeworkts (1000 MB، 3 ملفات بيانات، تمدد تلقائي 10 MB حتى 2000 MB)'],
    ['المساحة المؤقتة', 'homeworktemp (200 MB) — الافتراضية على مستوى قاعدة البيانات'],
    ['البروفايل', 'homeworkpf (30 يوماً لكلمة المرور، قفل يوم بعد 3 محاولات، خمول 15 دقيقة، 6 جلسات)'],
    ['أداة التطوير', 'Oracle SQL Developer 19.1'],
    ['مجلد النسخة الاحتياطية', 'D:\\DB2\\backup (Directory: backup_dir)'],
    ['لغة التقرير', 'العربية — الأكواد والإخراجات بالإنجليزية كما هي']
  ],
  'جدول (2): معلومات البيئة'
);
add(pageBreak());

// ============================================================================
// TABLE OF CONTENTS (manual)
// ============================================================================
add(h1('فهرس المحتويات', { before: 0 }));
const tocItems = [
  ['1', 'مقدمة ونظرة عامة على المشروع'],
  ['2', 'الجزء الأول: مهام إدارة بيئة Oracle'],
  ['2.1', 'المهمة 1: مساحة الجداول homeworkts'],
  ['2.2', 'المهمة 2: فحص ملفات التحكم قبل فتح قاعدة البيانات'],
  ['2.3', 'المهمة 3: حجم الذاكرة المخصص لكل مكوّن'],
  ['2.4', 'المهمة 4: المساحة المؤقتة الافتراضية (200 MB)'],
  ['2.5', 'المهمة 5: البروفايل homeworkpf'],
  ['2.6', 'المهمة 6: المستخدم homeworku'],
  ['2.7', 'المهمة 7: الدور homework_role واختبار الصلاحيات'],
  ['2.8', 'المهمة 8: تبديل Redo Log وعرض حالته'],
  ['2.9', 'المهمة 9: النسخ الاحتياطي لمخطط homeworku'],
  ['3', 'الجزء الثاني: تصميم قاعدة بيانات نظام إدارة بنك'],
  ['3.1', 'الجداول والعلاقات (مخطط قاعدة البيانات)'],
  ['3.2', 'أوامر إنشاء الجداول والقيود'],
  ['3.3', 'البيانات التجريبية'],
  ['4', 'الجزء الثاني: PL/SQL والفهارس والتقارير والتزامن'],
  ['4.1', 'المهمة 1: دالة صافي أرصدة العميل'],
  ['4.2', 'المهمة 2: إجراء التحويل المالي'],
  ['4.3', 'المهمة 3: الدفع بالبطاقة (إجراء ومحفز)'],
  ['4.4', 'المهمة 4: محفز دفعات القرض'],
  ['4.5', 'المهمة 5: المنظور المركب ومحفز INSTEAD OF'],
  ['4.6', 'المهمة 6: سجل التدقيق JSON لكل الجداول'],
  ['4.7', 'المهمة 7: استعلام التعديلات الأكبر من 10,000'],
  ['4.8', 'المهمة 8: الفهارس النقطية Bitmap Indexes'],
  ['4.9', 'المهمة 9: تحسين استعلام دفعات القرض (EXPLAIN PLAN)'],
  ['4.10', 'المهمة 10: تقرير القروض المتأخرة وفهارس التغطية'],
  ['4.11', 'المهمة 11: التزامن والـ Deadlock'],
  ['5', 'الأخطاء التي ظهرت وحلولها'],
  ['6', 'الخاتمة'],
  ['7', 'الملاحق: كافة الأكواد والملفات']
];
for (const [n, t] of tocItems) {
  const isMain = !n.includes('.');
  add(new Paragraph({
    bidirectional: true, alignment: AlignmentType.RIGHT,
    spacing: { before: isMain ? 90 : 0, after: 30, line: 290 },
    indent: { start: isMain ? 0 : 280 },
    children: [new TextRun({
      text: n + '  ' + t, rightToLeft: true, font: AR,
      size: isMain ? 22 : 20, bold: isMain, boldComplexScript: isMain,
      color: isMain ? C.primary : '1C2430'
    })]
  }));
}
add(pageBreak());

// ============================================================================
// 1. INTRODUCTION
// ============================================================================
add(h1('1. مقدمة ونظرة عامة على المشروع', { before: 0 }));
add(para('تتكوّن هذه الوظيفة العملية لمقرر قواعد المعطيات 2 من جزأين رئيسيين. الجزء الأول يهدف إلى إعداد بيئة عمل Oracle وإدارة عناصرها الأساسية من مساحات تخزين وملفات تحكم وذاكرة ومستخدمين وصلاحيات ونسخ احتياطي. الجزء الثاني يهدف إلى تصميم قاعدة بيانات كاملة لنظام إدارة بنك (Bank Management System) باستخدام لغة SQL، ثم كتابة الإجراءات والدوال والمحفزات والفهارس المطلوبة، وتحليل أداء الاستعلامات وتقارير المخاطر، ودراسة مشكلة التزامن بين المعاملات المالية.'));
add(para('نُفِّذت جميع المهام على قاعدة بيانات Oracle 11g XE المثبتة على الجهاز، وتحقّقنا من النتائج عبر استعلامات على طرق العرض الديناميكية (V$ وDBA_) وعبر تشغيل الاختبارات الفعلية. جميع المخرجات المذكورة في هذا التقرير مأخوذة من تشغيل حقيقي، وليست أمثلة نظرية.'));
add(h3('أهم النتائج المحققة'));
add(
  bullet('إنشاء مساحة جداول homeworkts بحجم 1000 MB موزعة على 3 ملفات بيانات مع تمدد تلقائي 10 MB حتى 2000 MB.'),
  bullet('إنشاء مساحة مؤقتة homeworktemp بحجم 200 MB وجعلها الافتراضية على مستوى قاعدة البيانات.'),
  bullet('إنشاء بروفايل homeworkpf ومستخدم homeworku بدور homework_role، والتحقق من الصلاحيات بالاختبارات.'),
  bullet('تنفيذ تبديل مجموعة الـ Redo Log وعرض حالتها، وأخذ نسخة احتياطية كاملة لمخطط homeworku باستخدام expdp مع ملف Log.'),
  bullet('بناء 11 جدولاً و10 تسلسلات (Sequences) وإدخال بيانات تجريبية تشمل 60 حساباً و60 قرضاً وحوالي 9456 دفعة قرض.'),
  bullet('تنفيذ جميع مهام PL/SQL (دالة، إجراءان، محفزات، منظور، سجل تدقيق JSON) واختبارها بنجاح.'),
  bullet('تحسين الاستعلامات بالفهارس: انخفضت تكلفة استعلام دفعات القرض من 23 إلى 5، وتكلفة تقرير المتأخرات من 31 إلى 8 مع قراءة الفهارس فقط.'),
  bullet('إثبات مشكلة الـ Deadlock عملياً (ORA-00060) ثم حلها بقفل الحسابين بترتيب ثابت والتحقق من نجاح التحويلين المتزامنين.')
);
add(h3('طريقة تشغيل المشروع في SQL Developer'));
add(
  numItem(1, 'إنشاء اتصال جديد باسم homeworku: Username = homeworku، Password = Homework_2026، Hostname = localhost، Port = 1521، واختيار SID = xe (وليس Service name).'),
  numItem(2, 'لا حاجة إلى عمل import؛ جميع الكائنات موجودة في قاعدة البيانات. للتحقق من الجداول يمكن تنفيذ: SELECT table_name FROM user_tables ORDER BY table_name;'),
  numItem(3, 'لتشغيل اختبارات المهام 1 إلى 7: افتح الملف sql/part2/13_tests.sql واضغط F5.'),
  numItem(4, 'لإعادة بناء الجزء الثاني كاملاً: افتح sql/part2/run_all_XE.sql واضغط F5 (يحذف ويُنشئ ويعيد الاختبارات؛ لا يمس كائنات الجزء الأول).'),
  bullet('ملاحظة: خدمتا OracleServiceXE وOracleXETNSListener صارتا تعملان تلقائياً (Automatic) عند بدء تشغيل Windows، لذا لا حاجة لبدءهما يدوياً كل مرة.')
);
add(pageBreak());

// ============================================================================
// 2. PART 1
// ============================================================================
add(h1('2. الجزء الأول: مهام إدارة بيئة Oracle', { before: 0 }));
add(para('تُنفَّذ مهام هذا الجزء بحساب إداري (SYSTEM أو SYSDBA). فيما يلي نص كل مهمة، الأوامر المستخدمة، شرحها، ونتيجة التنفيذ والتحقق.'));

// ---- Task 1 ----
add(h2('2.1 المهمة 1: إنشاء مساحة الجداول homeworkts'));
add(para('المطلوب: إنشاء Tablespace باسم homeworkts حجمه 1000 MB، مؤلّف من ثلاثة ملفات بيانات (Datafile)، مع تفعيل خاصية التمدد التلقائي بزيادة 10 MB حتى حدّ أقصى 2000 MB.'));
addCodeFile('sql/01_tablespace.sql', 'الكود (1): 01_tablespace.sql — إنشاء المساحة والتحقق منها');
add(h3('الشرح'));
add(
  bullet('قُسّم الحجم إلى 334 MB + 333 MB + 333 MB = 1000 MB بالضبط، وكل ملف في مسار بيانات أوراكل (oradata/XE).'),
  bullet('AUTOEXTEND ON NEXT 10M MAXSIZE 2000M: عند امتلاء أي ملف يزيد حجمه 10 MB تلقائياً، ولا يتجاوز 2000 MB.'),
  bullet('LOGGING: تسجيل تغييرات الجداول في الـ Redo Log لضمان القدرة على الاسترجاع.'),
  bullet('EXTENT MANAGEMENT LOCAL AUTOALLOCATE: إدارة امتدادات المساحة محلياً داخل الـ Tablespace، وأوراكل تختار حجم الامتداد تلقائياً.'),
  bullet('SEGMENT SPACE MANAGEMENT AUTO: إدارة المساحة الحرة داخل الجداول تلقائياً (وليست هي فهارس Bitmap؛ هذا مفهوم مختلف).'),
  bullet('الاستعلام الأخير في الملف يقرأ من DBA_DATA_FILES ويعرض اسم كل ملف وحجمه وهل التمدد مفعّل والحجم الأقصى ومقدار الزيادة.')
);
addBox('النتيجة الفعلية', [
  'تم إنشاء 3 ملفات: HOMEWORKTS01.DBF (334 MB)، HOMEWORKTS02.DBF (333 MB)، HOMEWORKTS03.DBF (333 MB).',
  'المسار: D:\\University\\oraclexe\\app\\oracle\\oradata\\XE\\',
  'AUTOEXTENSIBLE = YES، MAX_MB = 2000، NEXT_MB = 10، والحجم الإجمالي = 1000 MB.'
]);

// ---- Task 2 ----
add(h2('2.2 المهمة 2: فحص ملفات التحكم قبل فتح قاعدة البيانات لكل المستخدمين'));
add(para('المطلوب: كيف يمكننا فحص ملفات التحكم (Control Files) قبل فتح قاعدة البيانات لكل المستخدمين، مع طباعة المخرجات.'));
addCodeFile('sql/02_controlfiles.sql', 'الكود (2): 02_controlfiles.sql — فحص ملفات التحكم');
add(h3('الشرح'));
add(para('يمرّ تشغيل قاعدة بيانات Oracle بثلاث مراحل: (1) NOMOUNT: قراءة ملف الإعدادات وتشغيل الذاكرة فقط دون فتح أي ملف بيانات. (2) MOUNT: فتح ملف التحكم وقراءة بنية قاعدة البيانات. (3) OPEN: فتح ملفات البيانات والـ Redo Log ليصبح الاتصال متاحاً لكل المستخدمين.'));
add(para('ملف التحكم يحتوي على مواقع ملفات البيانات والـ Redo Log ومعلومات الـ Checkpoint؛ لذلك لا تستطيع قاعدة البيانات أن تُفتح بدونه. الفحص "قبل فتحها للجميع" يكون في مرحلة MOUNT: حينها يكون ملف التحكم مفتوحاً ويمكن الاستعلام من V$CONTROLFILE، بينما قاعدة البيانات ما زالت غير مفتوحة. كما أن SHOW PARAMETER control_files يعرض مسار الملف من ملف الإعدادات قبل أي فتح.'));
addBox('النتيجة الفعلية', [
  'ملف تحكم واحد: D:\\University\\oraclexe\\app\\oracle\\oradata\\XE\\CONTROL.DBF',
  'BLOCK_SIZE = 16384 بايت، FILE_SIZE_BLKS = 594 بلوكاً.',
  'من V$CONTROLFILE_RECORD_SECTION: سجلات قسم DATAFILE المستخدمة = 7، وقسم TABLESPACE = 7.',
  'معلومة إضافية: يوجد في قاعدة البيانات مجموعتا Redo Log، كل مجموعة بحجم 50 MB وعضو واحد.'
]);

// ---- Task 3 ----
add(h2('2.3 المهمة 3: عرض الحجم الفعلي المخصص حالياً لكل مكوّن من مكوّنات الذاكرة'));
add(para('المطلوب: كتابة استعلام يعرض الحجم الفعلي المخصص حالياً لكل مكوّن من مكوّنات الذاكرة، مع طباعة المخرجات.'));
addCodeFile('sql/03_memory.sql', 'الكود (3): 03_memory.sql — مكوّنات الذاكرة');
add(h3('الشرح'));
add(
  bullet('MEMORY_TARGET = 1073741824 بايت = 1 GB، وهذا يعني أن Oracle يدير الذاكرة تلقائياً ويوزّعها بين SGA (ذاكرة مشتركة) وPGA (ذاكرة لكل جلسة).'),
  bullet('V$SGAINFO يعرض المكوّنات الأساسية وحجم كل منها: Buffer Cache، Shared Pool، Redo Buffers، Large Pool، Java Pool، Streams Pool…'),
  bullet('V$MEMORY_DYNAMIC_COMPONENTS يعرض الحجم الحالي للمكوّنات القابلة للتغيير تلقائياً.'),
  bullet('V$PGASTAT يعرض إحصاءات ذاكرة البرامج (PGA) مثل الهدف الحالي وإجمالي المخصص.')
);
addBox('النتيجة الفعلية', [
  'MEMORY_TARGET = 1 GB (1073741824)، SGA_TARGET = 0 وPGA_AGGREGATE_TARGET = 0 (لأن الإدارة تلقائية عبر MEMORY_TARGET).',
  'Maximum SGA Size = 1019.4 MB، Buffer Cache = 368 MB، Shared Pool = 212 MB، Shared IO Pool = 92 MB.',
  'Redo Buffers = 5.3 MB، Large Pool = 8 MB، Streams Pool = 8 MB، Java Pool = 4 MB، Fixed SGA = 2.2 MB.',
  'Free SGA Memory Available = 412 MB (تبقى متاحة للتوزيع التلقائي حسب الحاجة).'
]);

// ---- Task 4 ----
add(h2('2.4 المهمة 4: إنشاء Temporary Tablespace بحجم 200 MB وجعله الافتراضي'));
add(para('المطلوب: إنشاء Temporary Tablespace بحجم 200 MB وجعله افتراضياً على مستوى قاعدة البيانات.'));
addCodeFile('sql/04_temp_tablespace.sql', 'الكود (4): 04_temp_tablespace.sql — المساحة المؤقتة الافتراضية');
add(h3('الشرح والنتيجة'));
add(
  bullet('تُستخدم المساحة المؤقتة في عمليات الفرز (SORT) والـ Hash Joins والجداول المؤقتة والعمليات الكبيرة داخل PL/SQL.'),
  bullet('AUTOEXTEND OFF: أبقينا الحجم ثابتاً 200 MB كما هو مطلوب.'),
  bullet('ALTER DATABASE DEFAULT TEMPORARY TABLESPACE homeworktemp: أصبحت الافتراضية لأي مستخدم جديد ولأي عملية تحتاج مساحة مؤقتة.'),
  bullet('النتيجة: الملف HOMEWORKTEMP01.DBF حجمه 200 MB، وقيمة DEFAULT_TEMP_TABLESPACE في DATABASE_PROPERTIES = HOMEWORKTEMP.')
);

// ---- Task 5 ----
add(h2('2.5 المهمة 5: إنشاء البروفايل homeworkpf'));
add(para('المطلوب: إنشاء Profile باسم homeworkpf يفرض تغيير كلمة المرور كل 30 يوماً، ويقفل الحساب ليوم واحد بعد 3 محاولات كلمة مرور خاطئة متتالية، ويقطع الجلسة الخاملة بعد 15 دقيقة، ويمنع فتح أكثر من 6 جلسات في نفس الوقت.'));
addCodeFile('sql/05_profile.sql', 'الكود (5): 05_profile.sql — البروفايل والقيود');
add(h3('الشرح'));
add(
  bullet('PASSWORD_LIFE_TIME 30: عمر كلمة المرور 30 يوماً، وبعدها يُجبر المستخدم على تغييرها.'),
  bullet('FAILED_LOGIN_ATTEMPTS 3: بعد ثلاث محاولات خاطئة متتالية يُقفل الحساب.'),
  bullet('PASSWORD_LOCK_TIME 1: مدة القفل يوم واحد.'),
  bullet('IDLE_TIME 15: إذا بقيت الجلسة بلا نشاط 15 دقيقة تُقطع تلقائياً.'),
  bullet('SESSIONS_PER_USER 6: حد أقصى 6 جلسات متزامنة للمستخدم نفسه.'),
  bullet('RESOURCE_LIMIT=TRUE مهم جداً: قيود IDLE_TIME وSESSIONS_PER_USER لا تُطبَّق إلا عند تفعيل إدارة الموارد على مستوى النظام، وكانت FALSE افتراضياً.'),
  bullet('النتيجة: تحققنا من DBA_PROFILES أن القيم الخمس مطابقة للمطلوب.')
);

// ---- Task 6 ----
add(h2('2.6 المهمة 6: إنشاء المستخدم homeworku'));
add(para('المطلوب: إنشاء مستخدم جديد اسمه homeworku، مساحته التخزينية الافتراضية homeworkts، وحصة تخزينية 100 MB فقط، مع كتابة الأوامر التي تتيح له الاتصال بقاعدة البيانات وإنشاء الجداول فقط.'));
addCodeFile('sql/06_user.sql', 'الكود (6): 06_user.sql — المستخدم والصلاحيات');
add(h3('الشرح والنتيجة'));
add(
  bullet('DEFAULT TABLESPACE homeworkts: كل جدول أو فهرس ينشئه homeworku يُخزَّن في homeworkts.'),
  bullet('TEMPORARY TABLESPACE homeworktemp: العمليات المؤقتة للمستخدم تستخدم المساحة المؤقتة التي أنشأناها.'),
  bullet('QUOTA 100M ON homeworkts: سقف ما يستطيع المستخدم استهلاكه هو 100 MB من المساحة (وهذا ليس الحجم الابتدائي للمساحة).'),
  bullet('PROFILE homeworkpf: ربطنا المستخدم بالبروفايل الذي فرض القيود الخمس.'),
  bullet('GRANT CREATE SESSION, CREATE TABLE: صلاحيتان فقط؛ الاتصال وإنشاء الجداول. وقد أثبتنا لاحقاً أن إنشاء View يفشل بخطأ ORA-01031.'),
  bullet('النتيجة: DBA_USERS تعرض default_tablespace = HOMEWORKTS، temporary_tablespace = HOMEWORKTEMP، profile = HOMEWORKPF. وDBA_TS_QUOTAS تعرض QUOTA = 100 MB.')
);

// ---- Task 7 ----
add(h2('2.7 المهمة 7: الدور homework_role واختبار الصلاحيات'));
add(para('المطلوب: إنشاء دور ومنحه صلاحيات الاتصال بقاعدة البيانات وإنشاء الفهارس، إضافة إلى صلاحيات قراءة وDML على جدول معيّن من حساب آخر، ثم إسناده للحساب homeworku، وكتابة استعلامات اختبارية لإثبات صحة الصلاحيات الممنوحة.'));
addCodeFile('sql/07_role.sql', 'الكود (7): 07_role.sql — الدور والصلاحيات والاختبارات');
add(h3('الشرح'));
add(
  bullet('الدور (Role) مجموعة صلاحيات تُمنح للمستخدمين، فيسهل منحها أو سحبها دفعة واحدة.'),
  bullet('GRANT CREATE SESSION: يسمح بالاتصال بقاعدة البيانات.'),
  bullet('محاولة GRANT CREATE INDEX TO homework_role تعطي الخطأ ORA-00990 في Oracle 11g، لأن صلاحية CREATE INDEX ليست صلاحية نظام قابلة للمنح لدور في هذا الإصدار؛ البديل المتاح هو GRANT CREATE ANY INDEX.'),
  bullet('GRANT SELECT, INSERT, UPDATE, DELETE ON myuser.emp: صلاحيات قراءة وإدخال وتعديل وحذف على جدول emp الموجود في مخطط myuser (حساب آخر).'),
  bullet('GRANT homework_role TO homeworku: ربط الدور بالمستخدم.')
);
addTable(
  ['الاختبار (بحساب homeworku)', 'النتيجة', 'الدلالة'],
  [
    ['CREATE TABLE t_test (...)', 'نجح', 'صلاحية CREATE TABLE تعمل'],
    ['CREATE INDEX ix_t_test ON t_test(name)', 'نجح', 'صلاحية إنشاء الفهرس عبر الدور تعمل'],
    ['SELECT * FROM myuser.emp', 'نجح', 'صلاحية القراءة على جدول حساب آخر تعمل'],
    ['INSERT INTO myuser.emp ... ثم ROLLBACK', 'نجح', 'صلاحية DML تعمل'],
    ['CREATE VIEW v_test AS SELECT * FROM myuser.emp', 'فشل: ORA-01031', 'لا يملك صلاحية إنشاء View، وهذا يثبت أن الصلاحيات محددة بدقة']
  ],
  'جدول (3): نتائج اختبار صلاحيات homeworku'
);

// ---- Task 8 ----
add(h2('2.8 المهمة 8: إجبار Oracle على الانتقال إلى Redo Log التالي وعرض الحالة'));
add(para('المطلوب: كيف يمكن إجبار Oracle على الانتقال من ملف Redo Log الحالي إلى الملف التالي، مع كتابة استعلام يظهر حالة الملفات وطباعة المخرجات.'));
addCodeFile('sql/08_redolog.sql', 'الكود (8): 08_redolog.sql — تبديل الـ Redo Log وعرض حالته');
add(h3('الشرح والنتيجة'));
add(
  bullet('ALTER SYSTEM SWITCH LOGFILE: يجبر عملية LGWR على إغلاق مجموعة Redo الحالية والانتقال إلى مجموعة أخرى.'),
  bullet('ALTER SYSTEM CHECKPOINT: يجبر DBWn على كتابة التغييرات إلى ملفات البيانات، فيصبح الملف القديم INACTIVE وقابلاً لإعادة الاستخدام.'),
  bullet('الاستعلام من V$LOG يعرض رقم كل مجموعة ورقم التسلسل وحجمها وحالتها (CURRENT/ACTIVE/INACTIVE)، وV$LOGFILE يعرض مسار كل عضو.'),
  bullet('النتيجة الفعلية: Group 1 بالتسلسل 47 وحالته INACTIVE، وGroup 2 بالتسلسل 48 وحالته CURRENT (أي أن التبديل حدث فعلاً)، حجم كل مجموعة 50 MB، وملفاتها داخل FAST_RECOVERY_AREA\\XE\\ONLINELOG.')
);

// ---- Task 9 ----
add(h2('2.9 المهمة 9: النسخ الاحتياطي لكامل عناصر الحساب homeworku مع Log'));
add(para('المطلوب: كتابة التعليمات المناسبة لأخذ نسخة احتياطية لكامل عناصر الحساب homeworku، مع إضافة ملف Log للعملية.'));
addCodeFile('sql/09_backup.sql', 'الكود (9): 09_backup.sql — Directory وأوامر expdp / impdp');
add(h3('الأمر المنفَّذ فعلياً'));
addCode(String.raw`set ORACLE_HOME=D:\University\oraclexe\app\oracle\product\11.2.0\server
set ORACLE_SID=XE
"%ORACLE_HOME%\bin\expdp.exe" "/ as sysdba" SCHEMAS=homeworku ^
  DIRECTORY=backup_dir DUMPFILE=homeworku_20261222.dmp LOGFILE=homeworku_backup.log`, 'أمر Data Pump Export (من موجه أوامر Windows)');
add(h3('الشرح والنتيجة'));
add(
  bullet('قبل expdp أنشأنا Directory object باسم backup_dir يشير إلى المجلد D:\\DB2\\backup؛ لأن expdp أداة سيرفر وتحتاج مساراً مسجلاً داخل قاعدة البيانات.'),
  bullet('SCHEMAS=homeworku: تصدير كل كائنات المخطط (جداول، بيانات، قيود، فهارس، محفزات، views، packages، procedures، تسلسلات).'),
  bullet('DUMPFILE: ملف النسخة الاحتياطية، وLOGFILE: سجل العملية الذي يوضح كل كائن وعدد صفوفه ونتيجة المهمة.'),
  bullet('النتيجة الفعلية: العملية نجحت. الملفات الموجودة في D:\\DB2\\backup: HOMEWORKU_20261222.DMP (حوالي 1.2 MB) وhomeworku_backup.log (حوالي 3.3 KB).'),
  bullet('من ملخص السجل: LOAN_PAYMENT = 9458 صفاً، ACCOUNT = 60، CUSTOMER = 40، LOAN = 60، TRANSACTION = 203، AUDIT_LOG = 12، ثم "successfully completed".'),
  bullet('للاسترجاع لاحقاً يُستخدم impdp بنفس Directory وملف الـ Dump.')
);
add(h3('لقطة من نتيجة التنفيذ'));
addCode(String.raw`. . exported "HOMEWORKU"."LOAN_PAYMENT"                  488.2 KB    9458 rows
. . exported "HOMEWORKU"."AUDIT_LOG"                     14.85 KB      12 rows
. . exported "HOMEWORKU"."ACCOUNT"                       9.734 KB      60 rows
. . exported "HOMEWORKU"."LOAN"                          9.812 KB      60 rows
. . exported "HOMEWORKU"."CUSTOMER"                      10.63 KB      40 rows
. . exported "HOMEWORKU"."TRANSACTION"                   20.46 KB     203 rows
Dump file set for SYS.SYS_EXPORT_SCHEMA_01 is:
  D:\DB2\BACKUP\HOMEWORKU_20261222.DMP
Job "SYS"."SYS_EXPORT_SCHEMA_01" successfully completed`, 'مقتطف من مخرجات expdp');
add(pageBreak());

// ============================================================================
// 3. PART 2 SCHEMA
// ============================================================================
add(h1('3. الجزء الثاني: تصميم قاعدة بيانات نظام إدارة بنك', { before: 0 }));
add(para('المطلوب في مقدمة الجزء الثاني: بناء بنية البيانات المطلوبة ضمن مخطط (Schema) المستخدم السابق homeworku لنظام إدارة بنك (Bank Management System)، مع الالتزام بالمخطط المرفق في الوظيفة، واستخدام أنواع الحركات: WITHDRAWAL وTRANSFER وDEPOSIT، وتعبئة الجداول ببيانات صحيحة وتجريب الأكواد.'));

add(h2('3.1 الجداول والعلاقات (مخطط قاعدة البيانات)'));
add(para('يتكوّن المخطط من عشرة جداول أعمال، بالإضافة إلى جدول سجل التدقيق AUDIT_LOG الذي يُنشأ في المهمة 6. الجدول التالي يلخّص كل جدول ودوره:'));
addTable(
  ['الجدول', 'المفتاح الأساسي', 'أهم الأعمدة', 'العلاقات / الدور'],
  [
    ['BRANCH (فرع)', 'BRANCH_ID', 'BRANCH_CODE, ADDRESS, PHONE', 'فرع واحد له موظفون وحسابات كثيرة (1 إلى M)'],
    ['EMPLOYEE (موظف)', 'EMPLOYEE_ID', 'FIRST_NAME, LAST_NAME, POSITION', 'FK: BRANCH_ID. الموظف قد ينفّذ حركات كثيرة (0 إلى M)'],
    ['CUSTOMER (عميل)', 'CUSTOMER_ID', 'FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, ADDRESS, PHONE, EMAIL', 'له قروض وبطاقات كثيرة، ويشترك مع عملاء آخرين بحسابات (M إلى M)'],
    ['ACCOUNT (حساب)', 'ACCOUNT_ID', 'ACCOUNT_NUMBER, ACCOUNT_TYPE, BALANCE, OPENING_DATE', 'FK: BRANCH_ID. للحساب أكثر من مالك أحياناً عبر CUSTOMER_ACCOUNT، وله بطاقات ودفعات وحركات'],
    ['CUSTOMER_ACCOUNT', '(CUSTOMER_ID, ACCOUNT_ID)', 'OWNERSHIP_SHARE (نسبة الملكية %)', 'يحل علاقة M إلى M بين العميل والحساب؛ مجموع الحصص 100%'],
    ['CARD (بطاقة)', 'CARD_ID', 'CARD_NUMBER (فريد), CARD_TYPE, EXPIRATION_DATE, CVV_CODE, ISSUE_DATE, CARD_STATUS', 'FK: ACCOUNT_ID, CUSTOMER_ID. كل بطاقة تتبع حساباً وعميلاً'],
    ['LOAN (قرض)', 'LOAN_ID', 'LOAN_AMOUNT, INTEREST_RATE, TERM, APPLICATION_DATE, APPROVAL_STATUS', 'FK: CUSTOMER_ID؛ القرض له دفعات كثيرة'],
    ['LOAN_PAYMENT (دفعة قرض)', 'PAYMENT_ID', 'PAYMENT_DATE, PAYMENT_AMOUNT, REMAINING_BALANCE, PAYMENT_STATUS, LATE_FEE, ACCOUNT_CUT_OFF_DATE', 'FK: LOAN_ID, CUSTOMER_ID, ACCOUNT_ID؛ الدفعة تتبع قرضاً وتُخصم من حساب'],
    ['EXTERNAL_CUSTOMER (عميل خارجي)', 'ECUSTOMER_ID', 'FIRST_NAME, LAST_NAME, BANK_NAME, IBAN_NUMBER, ACCOUNT_NUMBER', 'عميل في بنك آخر، قد ترتبط به حركات'],
    ['TRANSACTION (حركة)', 'TRANSACTION_ID', 'TRANSACTION_DATE, TRANSACTION_TYPE, AMOUNT, DESCRIPTION', 'FK اختيارية: SENDER_ACCOUNT_ID, RECEIVER_ACCOUNT_ID, ECUSTOMER_ID, CARD_ID, EMPLOYEE_ID'],
    ['AUDIT_LOG (سجل التدقيق)', 'AUDIT_ID', 'TABLE_NAME, OPERATION_TYPE, OPERATION_DATE, DB_USER, OLD_VALUES, NEW_VALUES', 'جدول مستقل يخزّن القيم القديمة والجديدة بصيغة JSON']
  ],
  'جدول (4): جداول قاعدة البيانات والعلاقات'
);
add(para('ملاحظات على العلاقات المستخرجة من المخطط:'));
add(
  bullet('كل موظف ينتمي إلى فرع واحد، والفرع قد لا يحتوي أي موظف (0 إلى M).'),
  bullet('كل حساب ينتمي إلى فرع واحد، والفرع قد لا يحتوي أي حساب.'),
  bullet('الحساب والعميل بينهما علاقة Many-to-Many عبر جدول CUSTOMER_ACCOUNT؛ والحساب يجب أن يرتبط بعميل واحد على الأقل، والعميل يجب أن يملك حساباً واحداً على الأقل.'),
  bullet('كل بطاقة تتبع عميلاً واحداً وحساباً واحداً؛ والعميل قد لا يملك بطاقة.'),
  bullet('كل قرض يتبع عميلاً واحداً؛ والعميل قد لا يكون له قروض.'),
  bullet('كل دفعة قرض تتبع قرضاً واحداً وعميلاً واحداً، وتُخصم من حساب واحد؛ ولا توجد دفعة بدون قرض.'),
  bullet('الحركة (TRANSACTION) قد تكون مرتبطة بحساب مرسل وحساب مستقبل، أو بعميل خارجي، أو ببطاقة، أو بموظف؛ وموظف واحد قد ينفّذ حركات كثيرة، وقد تتم الحركة بدون موظف (ATM).')
);
addImage('report/images/schema_1.png', 570, 'شكل (1): مخطط قاعدة البيانات — الجزء الأول (Loan_Payment وعلاقاته مع Customer وLoan)');
addImage('report/images/schema_2.png', 570, 'شكل (2): مخطط قاعدة البيانات — الجزء الثاني (Customer وLoan وAccount وCard وBranch)');
addImage('report/images/schema_3.png', 570, 'شكل (3): مخطط قاعدة البيانات — الجزء الثالث (Transaction وEmployee وExternal_Customer وCard)');
add(pageBreak());

add(h2('3.2 أوامر إنشاء الجداول والقيود'));
add(para('الملف 02_schema.sql ينشئ الجداول العشرة وجدول AUDIT_LOG مع جميع المفاتيح الأساسية والأجنبية وقيود التحقق (CHECK) وقيود التفرد (UNIQUE)، بالإضافة إلى 10 تسلسلات (Sequences) لتوليد أرقام الصفوف الجديدة.'));
addCodeFile('sql/part2/02_schema.sql', 'الكود (10): 02_schema.sql — إنشاء المخطط كاملاً');
add(h3('ملاحظات على القيود'));
add(
  bullet('TRANSACTION_TYPE مقيّد بـ CHECK ضمن القيم الثلاث فقط: WITHDRAWAL وTRANSFER وDEPOSIT، كما هو مطلوب في الوظيفة.'),
  bullet('BALANCE لا يمكن أن يكون سالباً (CHECK balance >= 0)، وكذلك مبالغ التحويل والدفعات يجب أن تكون أكبر من صفر.'),
  bullet('CARD_STATUS مقيّد بـ ACTIVE / BLOCKED / EXPIRED، وCARD_TYPE بـ DEBIT / CREDIT.'),
  bullet('APPROVAL_STATUS للقروض: PENDING / APPROVED / REJECTED / CLOSED، وPAYMENT_STATUS: COMPLETED / PENDING / LATE / FAILED.'),
  bullet('OWNERSHIP_SHARE بين 0 و100 (حصص العملاء في الحساب المشترك).'),
  bullet('أعمدة TRASACTION المرتبطة بحساب مستقبل أو عميل خارجي أو بطاقة أو موظف كلها اختيارية (NULL) لأن الحركة قد لا تحتاجها، وهذا مطابق للمخطط.')
);

add(h2('3.3 البيانات التجريبية'));
add(para('وُلِّدت البيانات باستخدام كتل PL/SQL (الملف 03_seed_data.sql) لتكون قابلة للتكرار، وأُدخلت قبل إنشاء المحفزات حتى لا يمتلئ سجل التدقيق ببيانات البذرة. الكود الكامل موجود في الملحق (أ).'));
addTable(
  ['الجدول', 'عدد الصفوف', 'ملاحظات'],
  [
    ['BRANCH', '5', 'فروع في دمشق وحلب وحمص واللاذقية وحماة'],
    ['EMPLOYEE', '15', '3 موظفين لكل فرع'],
    ['CUSTOMER', '40', 'عملاء بأسماء وعناوين وبريد إلكتروني'],
    ['ACCOUNT', '60', 'ACCOUNT_ID من 101 إلى 160؛ أرصدة متنوعة (101 = 6000، 102 = 4000، 103 = 50000، 104 = 20000 …)'],
    ['CUSTOMER_ACCOUNT', '70', 'الحسابات 141–150 مشتركة بين عميلين بنسبة 60% و40% لتوضيح علاقة M:M'],
    ['CARD', '40', 'البطاقات 1–8 فعالة، 9 و18 و27 و36 محظورة، 10 و20 و30 و40 منتهية'],
    ['LOAN', '60', 'القروض 1–50 موافق عليها بقيمة 50000؛ 51–55 قيد الدراسة؛ 56–60 مرفوضة'],
    ['LOAN_PAYMENT', '9456', 'حوالي 180–200 دفعة لكل قرض من 1 إلى 50، قيمة الدفعة 200، وبعضها متأخر مع LATE_FEE إيجابي'],
    ['EXTERNAL_CUSTOMER', '10', 'عملاء في بنوك أخرى'],
    ['TRANSACTION', '200', 'حركات تاريخية متنوعة (WITHDRAWAL, DEPOSIT, TRANSFER)']
  ],
  'جدول (5): البيانات التجريبية'
);
add(para('سبب الإكثار من دفعات القروض (9456 صفاً) هو جعل حجم الجدول كافياً لإظهار الفرق الواضح في خطة التنفيذ والتكلفة قبل إنشاء الفهارس وبعدها. حجم المخطط كله صغير (حوالي 4 MB) ويقع ضمن حصة 100 MB الممنوحة للمستخدم.'));
add(pageBreak());

// ============================================================================
// 4. PART 2 TASKS
// ============================================================================
add(h1('4. الجزء الثاني: PL/SQL والفهارس والتقارير والتزامن', { before: 0 }));
add(para('يشمل هذا القسم المهام 1 إلى 11 المطلوبة في الوظيفة: الدوال والإجراءات والمحفزات والمنظورات وسجل التدقيق، ثم الفهارس وتحسين الأداء، وأخيراً تحليل التزامن.'));

// ---- 4.1 Task 1 ----
add(h2('4.1 المهمة 1: دالة صافي أرصدة العميل'));
add(para('المطلوب: بناء Function يعيد صافي كافة أرصدة العميل بناءً على حصته في كل حساب، ثم طرح إجمالي المبالغ المتبقية غير المسددة من قروض هذا العميل. ويُستخدم في استعلام يعيد رقم العميل واسمه وصافي رصيده.'));
addCodeFile('sql/part2/04_function_net_balance.sql', 'الكود (11): 04_function_net_balance.sql — الدالة والاستعلام');
add(h3('شرح المنطق'));
add(
  bullet('الخطوة الأولى: جمع أرصدة الحسابات مضروبة بنسبة ملكية العميل: SUM(a.balance * ca.ownership_share / 100). فإذا كان رصيد الحساب 20000 ويملك العميل 60% منه، تُحسب له 12000.'),
  bullet('الخطوة الثانية: لكل قرض حالة APPROVED للعميل، نأخذ آخر REMAINING_BALANCE من جدول LOAN_PAYMENT بترتيب payment_date DESC ثم payment_id DESC. إذا لم تكن هناك أي دفعة بعد، يكون المتبقي هو loan_amount كاملاً.'),
  bullet('القروض غير الموافق عليها (PENDING أو REJECTED) لا تُحسب ضمن المتبقي لأنها ليست التزامات فعلية.'),
  bullet('القيمة النهائية: الرصيد الكلي للحسابات ناقص إجمالي المتبقي من القروض، مقرّبة إلى منزلتين.'),
  bullet('استخدمنا الدالة داخل استعلام SELECT عادي، وهذا هو الفرق العملي بين Function وProcedure: الدالة تُرجع قيمة ويمكن استخدامها داخل SQL.')
);
add(h3('نتيجة التنفيذ'));
addTable(
  ['CUSTOMER_ID', 'الاسم الكامل', 'صافي الرصيد'],
  [
    ['1', 'Ahmad Alhassan', '-8801.80'], ['2', 'Omar Khatib', '-8412.80'], ['3', 'Sara Haddad', '38304.20'],
    ['4', 'Lina Sleiman', '9021.20'], ['5', 'Nour Nasser', '-2261.80'], ['6', 'Khaled Alhassan', '2455.20'],
    ['7', 'Hala Khatib', '-5827.80'], ['8', 'Youssef Haddad', '16889.20'], ['9', 'Rania Sleiman', '1606.20'],
    ['10', 'Maya Nasser', '8323.20']
  ],
  'جدول (6): أول 10 عملاء من نتيجة الدالة (قبل اختبارات الدفعات)'
);
add(para('العميل 3 موجب لأن رصيد حسابه 103 كبير (50000) مع حصته في الحساب المشترك 143، بينما متبقي قروضه أقل. أما العميل 1 فصافي رصيده سالب لأن متبقي قرضيه (13800 + 10000) أكبر من مجموع رصيد حسابيه (101 وحصته في 141). القيم السالبة طبيعية ولا تعني خطأً.'));

// ---- 4.2 Task 2 ----
add(h2('4.2 المهمة 2: إجراء التحويل المالي بين الحسابات'));
add(para('المطلوب: بناء Procedure ينفّذ تحويلاً مالياً داخلياً بين الحسابات، يتحقق من: صحة المبلغ، عدم تطابق الحسابين، قفل سجل الحساب المرسل والتحقق من وجوده وكفاية رصيده، التحقق من وجود الحساب المستقبل، ثم خصم المبلغ من المرسل وإضافته للمستقبل وتسجيل الحركة في جدول TRANSACTION.'));
addCodeFile('sql/part2/05_procedure_transfer.sql', 'الكود (12): 05_procedure_transfer.sql — إجراء التحويل');
add(h3('شرح الإجراء'));
add(
  bullet('التحقق من المبلغ: إذا كان NULL أو أصغر من أو يساوي صفراً نرفع الخطأ -20001.'),
  bullet('منع التحويل لنفس الحساب: إذا كان الحسابان متساويين نرفع الخطأ -20002.'),
  bullet('التحقق من الوجود بجملتي SELECT COUNT(*) لإعطاء رسالة واضحة (-20003 للمرسل و-20005 للمستقبل).'),
  bullet('قفل الحسابين: نستخدم SELECT ... FOR UPDATE لقفل صفّي الحسابين. القفل يمنع أي جلسة أخرى من تعديل الرصيد حتى نهاية المعاملة.'),
  bullet('ترتيب القفل: نقفل الحساب صاحب الرقم الأصغر أولاً ثم الأكبر، بغض النظر عن اتجاه التحويل. هذا الترتيب الثابت يمنع حدوث Deadlock (سيتم شرحه في المهمة 11).'),
  bullet('التحقق من الرصيد بعد القفل: إذا كان رصيد المرسل أقل من المبلغ نرفع الخطأ -20004.'),
  bullet('التحديث: خصم المبلغ من المرسل وإضافته إلى المستقبل، ثم إدخال صف في TRANSACTION نوعه TRANSFER مع رقم تسلسلي جديد وتاريخ SYSDATE.'),
  bullet('COMMIT عند النجاح، وROLLBACK مع إعادة رفع الخطأ (RAISE) عند أي استثناء، لتحرير الأقفال وعدم ترك تعديلات جزئية.')
);
add(h3('نتائج الاختبار'));
addCode(`قبل التحويل:   101 = 6000     102 = 4000
تنفيذ:        EXEC transfer_funds(101, 102, 1000, 'Test transfer 101 to 102');
بعد التحويل:   101 = 5000     102 = 5000

Zero amount      -> ORA-20001: Transfer amount must be greater than zero.
Same account     -> ORA-20002: Sender and receiver accounts must be different.
Insufficient     -> ORA-20004: Insufficient balance in account 101. Balance = 5000, requested = 999999
Missing sender   -> ORA-20003: Sender account 999 does not exist.
Missing receiver -> ORA-20005: Receiver account 999 does not exist.`, 'مخرجات اختبار إجراء التحويل (13_tests.sql)');

// ---- 4.3 Task 3 ----
add(h2('4.3 المهمة 3: الدفع بالبطاقة المصرفية (إجراء ومحفز)'));
add(para('المطلوب: عند تنفيذ أي عملية مالية عبر بطاقة مصرفية، التحقق من صحة البطاقة وحالتها ومطابقتها لحسابها البنكي.'));
addCodeFile('sql/part2/06_procedure_card_payment.sql', 'الكود (13): 06_procedure_card_payment.sql — إجراء الدفع بالبطاقة');
addCodeFile('sql/part2/07_card_trigger.sql', 'الكود (14): 07_card_trigger.sql — محفز التحقق من البطاقة');
add(h3('شرح الحل'));
add(
  bullet('الإجراء process_card_payment يُستخدم عند الدفع: يتحقق من أن المبلغ موجب، يقرأ بيانات البطاقة ويتأكد من وجودها (-20024)، حالتها ACTIVE (-20021)، وتاريخ انتهائها (-20022).'),
  bullet('ثم يقفل حساب البطاقة بـ FOR UPDATE، يتحقق من كفاية الرصيد (-20023)، يخصم المبلغ، ويسجّل حركة WITHDRAWAL مع CARD_ID في جدول TRANSACTION.'),
  bullet('المحفز trg_transaction_card_bi يعمل BEFORE INSERT ON TRANSACTION عند وجود CARD_ID: يتحقق من وجود البطاقة وحالتها ACTIVE وصلاحية تاريخها، وأن نوع الحركة WITHDRAWAL، وأن SENDER_ACCOUNT_ID هو حساب البطاقة نفسه (-20010 إلى -20014).'),
  bullet('وجود المحفز يحمي قاعدة البيانات حتى لو حاول برنامج آخر إدخال حركة بطاقة مباشرة دون استدعاء الإجراء.')
);
add(h3('نتائج الاختبار'));
addCode(`بطاقة 1 (ACTIVE، حساب 101) — دفع 500: نجح، الرصيد 5000 -> 4500
Blocked card 9 -> ORA-20021: Card 9 is not active (status = BLOCKED).
Expired card 10 -> ORA-20021: Card 10 is not active (status = EXPIRED).
Missing card 999 -> ORA-20024: Card 999 does not exist.
إدخال مباشر بحركة CARD_ID=1 لكن SENDER_ACCOUNT_ID=102:
  ORA-20013: Card 1 belongs to account 101, not to sender account 102.
  ORA-06512: at "HOMEWORKU.TRG_TRANSACTION_CARD_BI", line 30
  ORA-04088: error during execution of trigger 'HOMEWORKU.TRG_TRANSACTION_CARD_BI'`, 'مخرجات اختبار الدفع بالبطاقة');
add(para('ملاحظة: البطاقة 10 مسجّلة في البيانات التجريبية بحالة EXPIRED (منتهية) وتاريخ انتهائها أيضاً في الماضي، لذلك رفضها الإجراء من فحص الحالة أولاً برسالة ORA-20021. ولو كانت حالتها ACTIVE وتاريخها منتهياً لرفضها فحص التاريخ برسالة ORA-20022.'));

// ---- 4.4 Task 4 ----
add(h2('4.4 المهمة 4: محفز دفعات القرض'));
add(para('المطلوب: عند تسجيل دفعة قرض جديدة، يتم حساب الرصيد المتبقي للقرض تلقائياً، ويتم خصم قيمة القسط من حساب العميل.'));
addCodeFile('sql/part2/08_loan_payment_trigger.sql', 'الكود (15): 08_loan_payment_trigger.sql — محفز دفعات القرض');
add(h3('شرح المحفز'));
add(
  bullet('المحفز BEFORE INSERT ON LOAN_PAYMENT لكل صف، لأننا بحاجة لتعديل القيمة الجديدة :new.remaining_balance قبل حفظها.'),
  bullet('يتحقق من وجود القرض (-20036)، ومن أن العميل هو صاحب القرض (-20035)، ومن أن الحساب مرتبط بالعميل في CUSTOMER_ACCOUNT (-20034).'),
  bullet('يحسب المتبقي السابق: آخر remaining_balance للقرض نفسه حسب التاريخ ثم رقم الدفعة، وإذا لم توجد دفعات سابقة يكون المتبقي = loan_amount.'),
  bullet('إذا كان مبلغ الدفعة أكبر من المتبقي السابق يرفض العملية (-20031).'),
  bullet('يضبط remaining_balance الجديد = المتبقي السابق − مبلغ الدفعة.'),
  bullet('يقفل الحساب بـ FOR UPDATE ويتحقق من كفاية الرصيد (-20033)، ثم يخصم مبلغ الدفعة من رصيد الحساب.'),
  bullet('إذا لم تُحدَّد payment_date أو payment_status تُملأ تلقائياً بـ SYSDATE وCOMPLETED.')
);
add(h3('نتيجة الاختبار'));
addCode(`القرض 1 (العميل 1، الحساب 101):
  قبل الدفعة:  آخر دفعة رقم 181 بتاريخ 2026-12-22، المتبقي = 13800، رصيد الحساب 101 = 4500
  إدخال: INSERT INTO loan_payment (...) VALUES (seq_loan_payment.NEXTVAL, 1, 1, 101, SYSDATE, 150, 0, 'COMPLETED');
  بعد الدفعة:  PAYMENT_ID = 20000، PAYMENT_AMOUNT = 150، REMAINING_BALANCE = 13650، PAYMENT_STATUS = COMPLETED
              رصيد الحساب 101 = 4350`, 'نتيجة اختبار محفز الدفعة');
add(para('أي أن الرصيد المتبقي حُسب تلقائياً (13800 − 150 = 13650)، والمبلغ خُصم تلقائياً من الحساب (4500 − 150 = 4350) دون أي أمر UPDATE من المستخدم.'));

// ---- 4.5 Task 5 ----
add(h2('4.5 المهمة 5: المنظور المركب ومحفز INSTEAD OF'));
add(para('المطلوب: إنشاء منظور (View) مركّب يربط جدول العميل وجدول القرض وجدول دفعات القرض، ثم إنشاء محفز عليه يسمح بإدخال دفعات القرض ويوجّهها إلى الجدول الأساسي مباشرة، مع حساب الرصيد المتبقي وخصم قيمة الدفعة من رصيد العميل.'));
addCodeFile('sql/part2/09_view_loan_payments.sql', 'الكود (16): 09_view_loan_payments.sql — المنظور ومحفز INSTEAD OF');
add(h3('شرح الحل'));
add(
  bullet('المنظور vw_loan_payments يجمع CUSTOMER مع LOAN مع LOAN_PAYMENT باستخدام JOIN (وLEFT JOIN للدفعات حتى تظهر القروض التي بلا دفعات).'),
  bullet('المنظور الناتج عن ربط عدة جداول غير قابل للإدخال مباشرة في Oracle، لذلك أنشأنا محفز INSTEAD OF INSERT عليه.'),
  bullet('عند تنفيذ INSERT على المنظور، يعمل المحفز بدلاً من الإدخال: يتحقق من loan_id والمبلغ، يجلب customer_id من القرض، ويحدد account_id (من المدخلات أو أول حساب للعميل)، ثم يُدخل الصف في جدول LOAN_PAYMENT الأساسي.'),
  bullet('محفز الجدول trg_loan_payment_bi (المهمة 4) يعمل تلقائياً على الصف المُدخل فيحسب REMAINING_BALANCE ويخصم المبلغ من الحساب؛ بهذا يكون منطق العمل في مكان واحد فقط.'),
  bullet('قيمة remaining_balance تمرَّر 0 من محفز المنظور ثم يعيد المحفز الأساسي حسابها الصحيح قبل الحفظ (العمود NOT NULL).')
);
add(h3('نتيجة الاختبار'));
addCode(`INSERT INTO vw_loan_payments (loan_id, account_id, payment_amount, payment_date)
VALUES (2, 102, 250, SYSDATE);

النتيجة: PAYMENT_ID = 20001، LOAN_ID = 2، CUSTOMER_ID = 2، PAYMENT_AMOUNT = 250، REMAINING_BALANCE = 13350
        رصيد الحساب 102: 5000 -> 4750`, 'نتيجة الإدخال عبر المنظور');
add(para('القرض 2 يتبع العميل 2، وكان المتبقي السابق 13600، فأصبح بعد دفعة 250 يساوي 13350، ونقص رصيد الحساب 102 من 5000 إلى 4750.'));

// ---- 4.6 Task 6 ----
add(h2('4.6 المهمة 6: سجل تدقيق JSON لكل الجداول والعمليات'));
add(para('المطلوب: بناء سجل متابعة لكل الجداول ولكل العمليات يخزّن القيم القديمة والجديدة للسجلات بصيغة حقل JSON، مع تحديد نوع العملية وتاريخ وزمن العملية والحساب الذي تم من خلاله تنفيذ العملية. ويجب بناء الجدول ومتابعة جدول الحسابات كمثال بطريقة Trigger.'));
add(para('قمنا ببناء جدول AUDIT_LOG وحزمة audit_pkg لتوليد JSON، ثم أنشأنا 10 محفزات AFTER INSERT OR UPDATE OR DELETE لكل جداول الأعمال (وليس جدول الحسابات فقط). فيما يلي بنية الجدول وحزمة JSON ومحفز ACCOUNT كمثال، أما بقية المحفزات فمدرجة كاملة في الملحق (ب).'));
addCode(auditDdl, 'الكود (17): جدول AUDIT_LOG (من 02_schema.sql)');
addCodeFile('sql/part2/10_package_audit.sql', 'الكود (18): 10_package_audit.sql — حزمة audit_pkg');
addCode(accountTrigger, 'الكود (19): محفز trg_audit_account (مثال، من 11_audit_triggers_account.sql)');
add(h3('شرح الحل'));
add(
  bullet('Oracle 11g لا يملك نوع بيانات JSON (أُضيف في 12c)، لذلك خزّنا نص JSON في عمودين من نوع CLOB: old_values وnew_values.'),
  bullet('الدالة json_num تحوّل الأرقام إلى JSON (أو null)، وjson_str تهرّب علامات التنصيص والشرطة المائلة والأسطر الجديدة ثم تضع النص بين علامتي تنصيص، وjson_date تحوّل التاريخ إلى نص.'),
  bullet('الإجراء log_change يُدخل صفاً في AUDIT_LOG مع رقم من seq_audit، ووقت العملية SYSTIMESTAMP، واسم المستخدم المتصل SYS_CONTEXT(\'USERENV\',\'SESSION_USER\')، ومفتاح الصف record_key.'),
  bullet('كل محفز يعمل AFTER INSERT OR UPDATE OR DELETE: في INSERT يبني JSON الجديد فقط، وفي UPDATE يبني القديم والجديد، وفي DELETE يبني القديم فقط.'),
  bullet('المحفزات أُنشئت بعد إدخال البيانات التجريبية، لذلك لا تظهر عمليات البذرة في السجل.'),
  bullet('لم نستخدم PRAGMA AUTONOMOUS_TRANSACTION في سجل التدقيق، ليبقى السجل ضمن نفس معاملة التغيير: إذا تم Rollback للتغيير يُلغى معه السجل، وإذا نجح التغيير يُحفظ السجل. (داخل المحفز لا يجوز تنفيذ COMMIT أصلاً).')
);
add(h3('نتيجة الاختبار (مقتطف من AUDIT_LOG)'));
add(para('بعد تنفيذ اختبارات المهام 1–7 صار عدد صفوف AUDIT_LOG = 12 صفاً. المثال التالي يوضح عملية تحويل 15000 من الحساب 103 إلى الحساب 104:'));
addCode(`OLD 10: {"ACCOUNT_ID":103,"ACCOUNT_NUMBER":"ACC00000103","ACCOUNT_TYPE":"SAVINGS",
         "BALANCE":50000,"OPENING_DATE":"2026-10-08 00:00:00","BRANCH_ID":3}
NEW 10: {"ACCOUNT_ID":103,"ACCOUNT_NUMBER":"ACC00000103","ACCOUNT_TYPE":"SAVINGS",
         "BALANCE":35000,"OPENING_DATE":"2026-10-08 00:00:00","BRANCH_ID":3}
OLD 11: {"ACCOUNT_ID":104,"ACCOUNT_NUMBER":"ACC00000104","ACCOUNT_TYPE":"CURRENT",
         "BALANCE":20000,"OPENING_DATE":"2026-09-13 00:00:00","BRANCH_ID":4}
NEW 11: {"ACCOUNT_ID":104,"ACCOUNT_NUMBER":"ACC00000104","ACCOUNT_TYPE":"CURRENT",
         "BALANCE":35000,"OPENING_DATE":"2026-09-13 00:00:00","BRANCH_ID":4}`, 'قيم JSON القديمة والجديدة من سجل التدقيق');
addTable(
  ['AUDIT_ID', 'TABLE_NAME', 'OPERATION', 'RECORD_KEY', 'DB_USER', 'الوقت (2026-12-22)'],
  [
    ['1', 'ACCOUNT', 'UPDATE', '101', 'HOMEWORKU', '17:08:47'], ['2', 'ACCOUNT', 'UPDATE', '102', 'HOMEWORKU', '17:08:47'],
    ['3', 'TRANSACTION', 'INSERT', '1000', 'HOMEWORKU', '17:08:47'], ['4', 'ACCOUNT', 'UPDATE', '101', 'HOMEWORKU', '17:08:47'],
    ['5', 'TRANSACTION', 'INSERT', '1001', 'HOMEWORKU', '17:08:47'], ['6', 'ACCOUNT', 'UPDATE', '101', 'HOMEWORKU', '17:08:47'],
    ['7', 'LOAN_PAYMENT', 'INSERT', '20000', 'HOMEWORKU', '17:08:47'], ['8', 'ACCOUNT', 'UPDATE', '102', 'HOMEWORKU', '17:08:47'],
    ['9', 'LOAN_PAYMENT', 'INSERT', '20001', 'HOMEWORKU', '17:08:47'], ['10', 'ACCOUNT', 'UPDATE', '103', 'HOMEWORKU', '17:08:47'],
    ['11', 'ACCOUNT', 'UPDATE', '104', 'HOMEWORKU', '17:08:47'], ['12', 'TRANSACTION', 'INSERT', '1003', 'HOMEWORKU', '17:08:47']
  ],
  'جدول (7): سجل التدقيق بعد تشغيل الاختبارات'
);

// ---- 4.7 Task 7 ----
add(h2('4.7 المهمة 7: استعلام التعديلات التي تغيّر بها الرصيد بأكثر من 10,000'));
add(para('المطلوب: كتابة استعلام يعرض كل التعديلات التي تم بها تغيير الرصيد بأكثر من 10,000، مع طباعة المخرجات.'));
addCode(`SELECT audit_id,
       TO_CHAR(operation_date,'YYYY-MM-DD HH24:MI:SS') AS changed_at,
       record_key AS account_id,
       TO_NUMBER(REGEXP_SUBSTR(old_values,'"BALANCE":(-?[0-9.]+)',1,1,NULL,1)) AS old_balance,
       TO_NUMBER(REGEXP_SUBSTR(new_values,'"BALANCE":(-?[0-9.]+)',1,1,NULL,1)) AS new_balance,
       TO_NUMBER(REGEXP_SUBSTR(new_values,'"BALANCE":(-?[0-9.]+)',1,1,NULL,1))
       - TO_NUMBER(REGEXP_SUBSTR(old_values,'"BALANCE":(-?[0-9.]+)',1,1,NULL,1)) AS balance_change
FROM   audit_log
WHERE  table_name = 'ACCOUNT' AND operation_type = 'UPDATE'
  AND  ABS(
        TO_NUMBER(REGEXP_SUBSTR(new_values,'"BALANCE":(-?[0-9.]+)',1,1,NULL,1))
        - TO_NUMBER(REGEXP_SUBSTR(old_values,'"BALANCE":(-?[0-9.]+)',1,1,NULL,1))
       ) > 10000
ORDER  BY audit_id;`, 'الكود (20): استعلام التعديلات الأكبر من 10,000');
add(h3('شرح الاستعلام والنتيجة'));
add(
  bullet('نأخذ من سجل التدقيق صفوف جدول ACCOUNT التي نوع عمليتها UPDATE فقط.'),
  bullet('بما أن Oracle 11g لا يملك دوال JSON، نستخرج قيمة BALANCE من نص JSON باستخدام REGEXP_SUBSTR مع النمط "BALANCE":(-?[0-9.]+). القوسان يحددان مجموعة الالتقاط الأولى (إشارة سالب اختيارية ثم أرقام ونقطة عشرية)، والمعامل الأخير 1 يعني إعادة هذه المجموعة.'),
  bullet('TO_NUMBER يحوّل النص المستخرج إلى رقم، ثم نحسب الفرق بين الرصيد الجديد والقديم.'),
  bullet('ABS(الفرق) > 10000 يختار التعديلات التي تغيّر فيها الرصيد بأكثر من 10,000 صعوداً أو هبوطاً.'),
  bullet('لتوليد مثال حقيقي نفّذنا تحويلاً بمبلغ 15,000 من الحساب 103 إلى الحساب 104.')
);
addTable(
  ['AUDIT_ID', 'ACCOUNT_ID', 'OLD_BALANCE', 'NEW_BALANCE', 'BALANCE_CHANGE'],
  [['10', '103', '50000.00', '35000.00', '-15000.00'], ['11', '104', '20000.00', '35000.00', '15000.00']],
  'جدول (8): نتيجة الاستعلام'
);
add(para('ظهر التعديلان معاً: خصم 15000 من الحساب 103 وزيادة 15000 على الحساب 104، وكلاهما يتجاوز 10000 بالقيمة المطلقة.'));

// ---- 4.8 Task 8 ----
add(h2('4.8 المهمة 8: الفهارس النقطية Bitmap Indexes'));
add(para('المطلوب: تحديد الجداول والحقول المناسبة لبناء Bitmap Indexes مع توضيح الأسباب.'));
addTable(
  ['الجدول / العمود', 'عدد القيم المختلفة', 'السبب'],
  [
    ['TRANSACTION.TRANSACTION_TYPE', '3 قيم (WITHDRAWAL, TRANSFER, DEPOSIT)', 'تقارير الحركات حسب النوع وتستخدم شروط = و IN'],
    ['LOAN.APPROVAL_STATUS', '4 قيم (PENDING, APPROVED, REJECTED, CLOSED)', 'فلترة القروض حسب حالة الموافقة'],
    ['CARD.CARD_STATUS', '3 قيم (ACTIVE, BLOCKED, EXPIRED)', 'تقارير البطاقات وتصفيتها حسب الحالة'],
    ['LOAN_PAYMENT.PAYMENT_STATUS', '4 قيم (COMPLETED, PENDING, LATE, FAILED)', 'تقارير الدفعات المتأخرة/المدفوعة'],
    ['ACCOUNT.ACCOUNT_TYPE', '3 قيم (CURRENT, SAVINGS, BUSINESS)', 'تقارير الحسابات حسب النوع']
  ],
  'جدول (9): الأعمدة المناسبة للفهارس النقطية'
);
add(h3('لماذا هذه الأعمدة؟'));
add(
  bullet('الفهرس النقطي (Bitmap Index) يمثّل لكل قيمة مختلفة مجموعة بتات تدل على الصفوف الحاملة لها؛ لذلك يكون فعّالاً جداً عندما تكون تفرّدية العمود منخفضة (Cardinality قليلة: 3–4 قيم فقط).'),
  bullet('يفيد في الاستعلامات التحليلية والتقارير التي تجمع شروطاً متعددة بـ AND/OR على أعمدة منخفضة التفرّد، لأن Oracle يستطيع دمج الـ bitmap بعمليات بت سريعة.'),
  bullet('لا يُستخدم على أعمدة عالية التفرّد مثل ACCOUNT_ID أو CARD_NUMBER أو EMAIL، لأن B-tree أنسب لها.'),
  bullet('ولا يُنصح به على أعمدة تُعدَّل بكثرة في أنظمة OLTP، لأن قفل الـ bitmap قد يؤثر على عدة صفوف في الوقت نفسه.')
);
addCodeFile('sql/part2/12_bitmap_indexes.sql', 'الكود (21): 12_bitmap_indexes.sql — أوامر Bitmap Indexes (Enterprise/Standard)');
addBox('ملاحظة مهمة جداً — قيد نسخة Oracle 11g XE', [
  'عند تنفيذ CREATE BITMAP INDEX على Oracle 11g Express Edition ظهر الخطأ:',
  'ORA-00439: feature not enabled: Bit-mapped indexes',
  'أي أن نسخة XE لا تدعم الفهارس النقطية. لذلك أبقينا أوامر Bitmap في الملف 12_bitmap_indexes.sql للنسخ Standard/Enterprise، وأنشأنا على XE فهارس B-tree عادية على نفس الأعمدة ضمن الملف 12b_xe_indexes.sql.'
], 'FFF5E6', 'D98B00');
addCodeFile('sql/part2/12b_xe_indexes.sql', 'الكود (22): 12b_xe_indexes.sql — البديل العامل على XE');
add(para('النتيجة الفعلية: تم إنشاء خمسة فهارس B-tree على الأعمدة الخمسة نفسها (IX_TRANSACTION_TYPE، IX_LOAN_STATUS، IX_CARD_STATUS، IX_LOAN_PAYMENT_STATUS، IX_ACCOUNT_TYPE)، وجميعها بحالة VALID. هذا يحقق نفس هدف التصميم (فهرسة أعمدة الفلترة منخفضة التفرّد) ضمن إمكانات نسخة XE.'));

// ---- 4.9 Task 9 ----
add(h2('4.9 المهمة 9: تحسين أداء الاستعلام المتكرر عن دفعات قرض معيّن'));
add(para('المطلوب: يُستخدم بشكل يومي ومتكرر استعلام عن دفعات القروض لقرض معيّن. كيف يمكننا تحسين أداء هذا الاستعلام؟ مع طباعة خطة التنفيذ (EXPLAIN PLAN) قبل وبعد.'));
addCode(`SELECT payment_id, loan_id, payment_date, payment_amount, remaining_balance, payment_status
FROM   loan_payment
WHERE  loan_id = 5
ORDER  BY payment_date DESC;

CREATE INDEX idx_lp_loan_date ON loan_payment (loan_id, payment_date DESC);`, 'الكود (23): الاستعلام والفهرس المقترح');
add(h3('شرح التحسين'));
add(
  bullet('قبل الفهرس: لا يوجد فهرس يبدأ بالعمود LOAN_ID؛ الموجود هو فهرس المفتاح الأساسي PAYMENT_ID وفهرس PAYMENT_STATUS. لذلك ينفّذ Oracle مسحاً كاملاً للجدول (TABLE ACCESS FULL) ثم يفرز النتائج (SORT ORDER BY).'),
  bullet('الفهرس المركّب idx_lp_loan_date على (loan_id, payment_date DESC): العمود loan_id أولاً لأنه شرط المساواة (أعلى انتقائية)، ثم payment_date بترتيب تنازلي ليطابق ORDER BY payment_date DESC.'),
  bullet('النتيجة: INDEX RANGE SCAN يجلب صفوف القرض 5 فقط، والترتيب جاهز من الفهرس فلا حاجة لفرز إضافي، ثم يقرأ Oracle الصفوف الكاملة عبر ROWID.'),
  bullet('حُدِّثت إحصاءات الجدول بـ DBMS_STATS قبل أخذ الخطتين حتى تكون تقديرات المخطط الأمثل دقيقة.')
);
addCode(t9Before, 'خطة التنفيذ قبل الفهرس — التكلفة 23');
addCode(t9After, 'خطة التنفيذ بعد الفهرس — التكلفة 5');
addTable(
  ['العنصر', 'قبل الفهرس', 'بعد الفهرس'],
  [
    ['العملية على LOAN_PAYMENT', 'TABLE ACCESS FULL', 'INDEX RANGE SCAN على IDX_LP_LOAN_DATE ثم TABLE ACCESS BY INDEX ROWID'],
    ['الفرز', 'SORT ORDER BY', 'لا يوجد فرز (الترتيب من الفهرس)'],
    ['التكلفة (Cost)', '23', '5'],
    ['عدد الصفوف', '185', '185']
  ],
  'جدول (10): مقارنة خطة التنفيذ قبل وبعد الفهرس'
);

// ---- 4.10 Task 10 ----
add(h2('4.10 المهمة 10: تقرير القروض المتأخرة باستخدام Covering Index'));
add(para('المطلوب: تقرير يومي متكرر لإدارة المخاطر والتحصيل يعرض ملخص القروض التي تعتبر دفعات سدادها متأخرة (Late_Fee > 0). يعرض لكل عميل وقرض متأخر: رقم العميل واسمه الكامل، رقم القرض وقيمته الإجمالية، عدد الدفعات المتأخرة، إجمالي غرامات التأخير، وتاريخ آخر دفعة متأخرة، مرتبة تنازلياً حسب إجمالي غرامات التأخير. مع خطة التنفيذ قبل بناء الفهارس ثم إنشاء Covering Index مناسب وإعادة خطة التنفيذ بعده.'));
addCode(`SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       l.loan_id,
       l.loan_amount,
       COUNT(*)          AS late_payment_count,
       SUM(lp.late_fee)  AS total_late_fees,
       TO_CHAR(MAX(lp.payment_date), 'YYYY-MM-DD') AS last_late_payment_date
FROM   customer c
JOIN   loan l          ON l.customer_id = c.customer_id
JOIN   loan_payment lp ON lp.loan_id = l.loan_id
WHERE  lp.late_fee > 0
GROUP  BY c.customer_id, c.first_name, c.last_name, l.loan_id, l.loan_amount
ORDER  BY total_late_fees DESC;`, 'الكود (24): استعلام تقرير القروض المتأخرة');
add(h3('شرح الاستعلام'));
add(
  bullet('نربط CUSTOMER مع LOAN عبر customer_id، ثم مع LOAN_PAYMENT عبر loan_id، ونبقي فقط الدفعات التي فيها late_fee > 0 (أي المتأخرة).'),
  bullet('GROUP BY لكل عميل وقرض، ثم: COUNT(*) = عدد الدفعات المتأخرة، SUM(late_fee) = إجمالي الغرامات، MAX(payment_date) = تاريخ آخر دفعة متأخرة.'),
  bullet('ORDER BY total_late_fees DESC يرتّب النتائج تنازلياً حسب إجمالي الغرامات كما هو مطلوب.'),
  bullet('استخدمنا COUNT(*) بدلاً من COUNT(payment_id) لأن payment_id هو المفتاح الأساسي وغير فارغ، وبذلك لا نحتاج عمود payment_id في الفهرس (شرط أساسي للـ Covering Index).')
);
addCode(t10Before, 'خطة التنفيذ قبل الفهارس — التكلفة 31');
addCode(`CREATE INDEX idx_lp_overdue_cover   ON loan_payment (late_fee, loan_id, payment_date);
CREATE INDEX idx_loan_overdue_cover ON loan (customer_id, loan_id, loan_amount);
CREATE INDEX idx_cust_overdue_cover ON customer (customer_id, first_name, last_name);`, 'الكود (25): فهارس التغطية Covering Indexes');
add(h3('ما هو Covering Index ولماذا هذه الفهارس؟'));
add(
  bullet('Covering Index هو فهرس يحتوي على كل الأعمدة التي يحتاجها الاستعلام من ذلك الجدول، فيستطيع Oracle قراءة كل المطلوب من الفهرس نفسه دون الرجوع إلى الجدول (بدون TABLE ACCESS BY INDEX ROWID).'),
  bullet('idx_lp_overdue_cover: يبدأ بعمود الشرط late_fee (لنطاق late_fee > 0) ثم loan_id للربط ثم payment_date لحساب MAX؛ كل ما نحتاجه من LOAN_PAYMENT موجود في الفهرس.'),
  bullet('idx_loan_overdue_cover: يغطي customer_id وloan_id وloan_amount، وهي كل الأعمدة المطلوبة من LOAN.'),
  bullet('idx_cust_overdue_cover: يغطي customer_id والاسم الأول والأخير، وهي كل الأعمدة المطلوبة من CUSTOMER.'),
  bullet('بهذا يصبح تنفيذ التقرير بالكامل من الفهارس: INDEX RANGE SCAN وINDEX FULL SCAN، دون أي TABLE ACCESS.')
);
addCode(t10After, 'خطة التنفيذ بعد الفهارس — التكلفة 8');
addTable(
  ['العنصر', 'قبل الفهارس', 'بعد الفهارس'],
  [
    ['التكلفة (Cost)', '31', '8'],
    ['قراءة LOAN_PAYMENT', 'TABLE ACCESS FULL (تكلفة 22)', 'INDEX RANGE SCAN على IDX_LP_OVERDUE_COVER (تكلفة 3)'],
    ['قراءة LOAN', 'TABLE ACCESS FULL', 'INDEX FULL SCAN على IDX_LOAN_OVERDUE_COVER'],
    ['قراءة CUSTOMER', 'TABLE ACCESS BY INDEX ROWID + INDEX FULL SCAN', 'INDEX FULL SCAN على IDX_CUST_OVERDUE_COVER'],
    ['العودة إلى الجداول (Table Access)', 'نعم', 'لا (قراءة فهارس فقط)']
  ],
  'جدول (11): مقارنة خطة تنفيذ تقرير المتأخرات قبل وبعد الفهارس'
);
add(h3('نتيجة التقرير'));
add(para('أعاد التقرير 50 صفاً (قرضاً متأخراً). فيما يلي أول 8 صفوف مرتبة تنازلياً حسب إجمالي الغرامات:'));
addTable(
  ['CUSTOMER_ID', 'CUSTOMER_NAME', 'LOAN_ID', 'LOAN_AMOUNT', 'LATE_PAYMENT_COUNT', 'TOTAL_LATE_FEES', 'LAST_LATE_PAYMENT_DATE'],
  [
    ['36', 'Khaled Alhassan', '36', '50000', '10', '1750', '2026-12-22'],
    ['16', 'Khaled Alhassan', '16', '50000', '10', '1750', '2026-12-15'],
    ['20', 'Maya Nasser', '20', '50000', '10', '1750', '2026-11-17'],
    ['40', 'Maya Nasser', '40', '50000', '10', '1750', '2026-11-24'],
    ['8', 'Youssef Haddad', '48', '50000', '9', '1625', '2026-10-06'],
    ['8', 'Youssef Haddad', '8', '50000', '9', '1625', '2026-09-22'],
    ['24', 'Lina Sleiman', '24', '50000', '9', '1625', '2026-10-27'],
    ['32', 'Omar Khatib', '32', '50000', '9', '1625', '2026-09-01']
  ],
  'جدول (12): أول 8 صفوف من تقرير القروض المتأخرة'
);
add(para('ملاحظة: تواريخ الدفعات تعتمد على تاريخ تشغيل السكربت (اليوم 2026-12-22)؛ لذلك يمكن أن تختلف قليلاً إذا أُعيد التشغيل في يوم آخر. المهم أن الترتيب والمنطق ثابتان.'));

// ---- 4.11 Task 11 ----
add(h2('4.11 المهمة 11: التزامن — تحويلان متزامنان بين الحسابين 101 و102'));
add(para('السيناريو: أثناء تشغيل النظام، قد يقوم عميلان في اللحظة نفسها بتنفيذ عمليتي تحويل مالي متزامنتين. العملية الأولى تحويل مبلغ 500 دولار من الحساب 101 إلى الحساب 102، والعملية الثانية تحويل مبلغ 300 دولار من الحساب 102 إلى الحساب 101. المطلوب: شرح ما هي المشكلة المحتملة، ما الخطأ الذي قد يظهر، كيف نكتشف الجلسات المتعارضة، وما الطريقة الصحيحة لتنفيذ التحويل دون أخطاء.'));
add(h3('1) المشكلة: الـ Deadlock (الانتظار الدائري)'));
add(para('إذا كان الإجراء يقفل الحساب المرسل أولاً ثم المستقبل (وهي الطريقة الخاطئة)، يحصل التسلسل التالي:'));
add(
  numItem(1, 'الجلسة A تقفل صف الحساب 101 (FOR UPDATE) لأنها ستخصم منه.'),
  numItem(2, 'الجلسة B تقفل صف الحساب 102 (FOR UPDATE) لأنها ستخصم منه.'),
  numItem(3, 'الجلسة A تطلب قفل الحساب 102 لتزيد رصيده، لكنه مقفول بيد B، فتبدأ بالانتظار.'),
  numItem(4, 'الجلسة B تطلب قفل الحساب 101 لتزيد رصيده، لكنه مقفول بيد A، فتبدأ بالانتظار.'),
  numItem(5, 'النتيجة: A ينتظر B و B ينتظر A (Circular Wait)، ولا يستطيع أي منهما المتابعة. هذه حالة Deadlock.')
);
add(para('يكتشف Oracle هذه الحلقة خلال ثوانٍ، فيختار إحدى الجلستين ويلغي جملتها الحالية ويرجع الخطأ:'));
addBox('رسالة الخطأ', ['ORA-00060: deadlock detected while waiting for resource'], 'FDECEC', 'C0392B');
add(para('تُلغى معاملة الجلسة الخاسرة (ROLLBACK) وتُحرَّر أقفالها، فتستمر الجلسة الثانية وتُكمل عملها بنجاح. كما يكتب Oracle تقرير Deadlock Graph في ملف التنبيه (Alert Log) وملف Trace.'));
add(h3('2) التجربة الفعلية وإثبات المشكلة'));
add(para('أنشأنا إجراءً تجريبياً خاطئاً عمداً باسم transfer_funds_unsafe_demo (الملف 16_deadlock_demo.sql) يقفل المرسل، ثم ينام 6 ثوانٍ باستخدام DBMS_LOCK.SLEEP، ثم يقفل المستقبل. شغّلنا الجلستين في نفس اللحظة فكانت النتيجة:'));
addCode(deadA, 'مخرجات الجلسة A: تحويل 500 من 101 إلى 102 — فشلت بسبب Deadlock');
addCode(deadB, 'مخرجات الجلسة B: تحويل 300 من 102 إلى 101 — نجحت');
add(para('بعدها صار رصيد الحساب 101 هو 4650 (4350 + 300) والحساب 102 هو 4450 (4750 − 300)، أي أن تحويل B فقط هو الذي نُفّذ، بينما أُلغي تحويل A بالكامل.'));
add(h3('3) كيف نكتشف الجلسات المتعارضة ونشخّصها؟'));
addCode(`SELECT s.sid, s.serial#, s.status, s.event, s.blocking_session,
       s.seconds_in_wait, s.sql_id
FROM   v$session s
WHERE  s.username = 'HOMEWORKU';

SELECT l.sid, l.type, l.lmode, l.request, l.block,
       CASE WHEN l.type = 'TM' THEN o.object_name END AS object_name
FROM   v$lock l LEFT JOIN dba_objects o ON o.object_id = l.id1
WHERE  l.sid IN (SELECT sid FROM v$session WHERE username = 'HOMEWORKU')
ORDER  BY l.sid, l.type;`, 'الكود (26): استعلامات تشخيص التعارض (V$SESSION و V$LOCK)');
add(para('أثناء تنفيذ الجلستين استعلمنا كـ SYSDBA فظهرت النتيجة التالية:'));
addCode(deadDiag, 'نتيجة التشخيص أثناء التعارض');
addTable(
  ['SID', 'الحالة', 'الحدث (EVENT)', 'BLOCKING_SESSION', 'التفسير'],
  [
    ['137', 'ACTIVE', 'enq: TX - row lock contention', '152', 'تنتظر قفل صف (معاملة TX) ممسوكاً من الجلسة 152'],
    ['152', 'ACTIVE', 'PL/SQL lock timer', '—', 'نائمة في DBMS_LOCK.SLEEP وتملك أقفال الصفوف']
  ],
  'جدول (13): تفسير نتيجة التشخيص'
);
add(para('في V$LOCK تحمل الجلستان قفل TM (قفل جدول) على ACCOUNT بنمط lmode=3، والجلسة 137 عندها TX بقيمة request=6 (تنتظر قفل معاملة) بينما الجلسة 152 تحمل TX بقيمة lmode=6 (تملك قفل الصف).'));
add(h3('أدوات أخرى للتشخيص'));
add(
  bullet('V$SESSION.BLOCKING_SESSION: رقم الجلسة التي تعيق الجلسة الحالية.'),
  bullet('V$SESSION.EVENT وSECONDS_IN_WAIT: نوع الانتظار ومدته بالثواني (مثل enq: TX - row lock contention).'),
  bullet('V$LOCK: أنواع الأقفال وحالاتها؛ القيمة request غير الصفر تعني أن الجلسة تنتظر قفلاً.'),
  bullet('ملف التنبيه (Alert Log) وملفات Trace: عند الـ Deadlock يُكتب تقرير Deadlock Graph يتضمن الجلسات والجملة المسببة.'),
  bullet('في SQL Developer: يمكن فتح أكثر من ورقة عمل/اتصال لتشغيل جلستين في الوقت نفسه ومراقبة السلوك.')
);
add(h3('4) الطريقة الصحيحة لتنفيذ التحويل دون أخطاء'));
add(
  numItem(1, 'قفل الحسابين دائماً بترتيب ثابت (مثلاً الأصغر رقم حساب ثم الأكبر) في كل الإجراءات التي تلمس أكثر من حساب. هذا يمنع الانتظار الدائري تماماً.'),
  numItem(2, 'في إجرائنا الصحيح transfer_funds: بغض النظر عن اتجاه التحويل، يُقفل الحساب 101 أولاً ثم 102 (لأن 101 < 102).'),
  numItem(3, 'إبقاء المعاملة قصيرة وتقليل عدد الأقفال الممسوكة، وعدم انتظار إدخال المستخدم داخل المعاملة.'),
  numItem(4, 'معالجة الاستثناءات بـ ROLLBACK لتحرير الأقفال فوراً، وفي التطبيقات الحقيقية يمكن استخدام FOR UPDATE NOWAIT أو WAIT n مع إعادة المحاولة عند ORA-00060.'),
  numItem(5, 'القفل على مستوى الصف (Row Lock) كافٍ؛ لا داعي لقفل الجدول كاملاً بـ LOCK TABLE.'),
  numItem(6, 'استخدام مستوى عزل مناسب (مثل READ COMMITTED الافتراضي) وتجنّب المعاملات الطويلة.')
);
add(para('الاختبار الصحيح: شغّلنا الجلستين في نفس اللحظة مستخدمين الإجراء الصحيح transfer_funds، والنتيجة:'));
addCode(`الجلسة A: EXEC transfer_funds(101, 102, 500, 'Safe concurrent transfer 101 to 102');
  -> PL/SQL procedure successfully completed.

الجلسة B: EXEC transfer_funds(102, 101, 300, 'Safe concurrent transfer 102 to 101');
  -> PL/SQL procedure successfully completed.`, 'مخرجات الاختبار الصحيح للتحويلين المتزامنين');
add(para('الجلسة B انتظرت قليلاً حتى أنهت A عملها (لأنها تنتظر قفل 101)، ثم أكملت دون أي خطأ. النتيجة النهائية: تمت العمليتان معاً، وأُضيفت الحركتان رقم 1005 (500 من 101 إلى 102) ورقم 1006 (300 من 102 إلى 101) في جدول TRANSACTION، وأصبح الرصيد:'));
addTable(
  ['الحساب', 'الرصيد قبل التحويلين', 'العملية', 'الرصيد النهائي'],
  [
    ['101', '4650', '+300 (من B) − 500 (إلى A)', '4450'],
    ['102', '4450', '+500 (من A) − 300 (إلى B)', '4650']
  ],
  'جدول (14): النتيجة النهائية للتحويلين المتزامنين الصحيحين'
);
add(para('خلاصة المهمة: المشكلة ليست في Oracle بل في ترتيب قفل الموارد. الترتيب الثابت للأقفال + المعاملات القصيرة + معالجة الأخطاء = تنفيذ آمن دون Deadlock ولا فقدان أموال.'));
add(pageBreak());

// ============================================================================
// 5. ERRORS
// ============================================================================
add(h1('5. الأخطاء التي ظهرت وحلولها', { before: 0 }));
addTable(
  ['الخطأ / الرسالة', 'السبب', 'الحل'],
  [
    ['ORA-12505: TNS:listener does not currently know of SID given in connect descriptor', 'خدمتا Oracle كانتا Manual أو قاعدة البيانات ما زالت في مرحلة الإقلاع، فوصل الطلب للـ Listener قبل تسجيل SID xe', 'جعل الخدمتين Automatic، الانتظار 30–60 ثانية بعد بدء التشغيل، ثم إعادة Connect'],
    ['ORA-00990: missing or invalid privilege عند GRANT CREATE INDEX TO homework_role', 'Oracle 11g لا يملك صلاحية نظام CREATE INDEX قابلة للمنح لدور', 'استخدام GRANT CREATE ANY INDEX TO homework_role، وشرح ذلك في التقرير'],
    ['ORA-00439: feature not enabled: Bit-mapped indexes', 'نسخة Oracle 11g XE لا تدعم الفهارس النقطية Bitmap', 'الاحتفاظ بأوامر Bitmap في ملف 12_bitmap_indexes.sql للنسخ Enterprise/Standard، وإنشاء فهارس B-tree على نفس الأعمدة في 12b_xe_indexes.sql'],
    ['ORA-00060: deadlock detected while waiting for resource', 'جلستان تقفلان الحسابين بترتيب معاكس (قفل المرسل أولاً)', 'قفل الحسابين بترتيب تصاعدي ثابت في transfer_funds، مع ROLLBACK عند الخطأ وإعادة المحاولة عند الحاجة'],
    ['PLS-00302: component SLEEP must be declared في DBMS_SESSION', 'الدالة DBMS_SESSION.SLEEP غير موجودة في Oracle 11g', 'استخدام DBMS_LOCK.SLEEP مع منح EXECUTE ON DBMS_LOCK للمستخدم (خاص بإجراء التجربة فقط)'],
    ['الأخطاء المخصصة من -20001 إلى -20043', 'أخطاء عمل نرفعها نحن بـ RAISE_APPLICATION_ERROR للتحقق من المدخلات', 'ليست أعطالاً بل رسائل تحقق مقصودة (مبلغ خاطئ، رصيد غير كافٍ، بطاقة محظورة، حساب غير موجود…)'],
    ['صيغة FETCH FIRST غير مدعومة', 'FETCH FIRST صيغة Oracle 12c والمشروع على 11g', 'استخدام WHERE ROWNUM = 1 داخل استعلام فرعي مرتب بدلاً منها']
  ],
  'جدول (15): الأخطاء والحلول'
);

// ============================================================================
// 6. CONCLUSION
// ============================================================================
add(h1('6. الخاتمة'));
add(para('أنجز المشروع الجزأين المطلوبين بالكامل: أُعدّت بيئة Oracle (مساحات الجداول، الملفات المؤقتة، البروفايل، المستخدم، الدور، الصلاحيات، الـ Redo Log، النسخ الاحتياطي)، ثم صُمّمت قاعدة بيانات نظام إدارة بنك بمخطط متكامل وبيانات تجريبية واقعية.'));
add(para('على مستوى البرمجة، نُفِّذت دالة صافي الرصيد، وإجراء التحويل الآمن ضد التزامن، وإجراء ومحفز البطاقة، ومحفز دفعات القرض، والمنظور المركب مع محفز INSTEAD OF، وسجل تدقيق JSON لكل الجداول مع استعلام التعديلات الكبيرة. كما حُسِّن أداء استعلامين متكررين بفهارس مناسبة ظهر أثرها في انخفاض التكلفة من 23 إلى 5 ومن 31 إلى 8، وصولاً إلى قراءة الفهارس فقط في تقرير المتأخرات. وأخيراً عولجت مشكلة التزامن عملياً بإثبات الـ Deadlock ثم منعه بترتيب قفل ثابت.'));
add(para('النتائج والأكواد في هذا التقرير قابلة لإعادة الإنتاج بالكامل عبر سكربتات المشروع المرفقة، وهذا يسهّل عرض المشروع والدفاع عنه في يوم المقابلة.'));

// ============================================================================
// 7. APPENDICES
// ============================================================================
add(h1('7. الملاحق: كافة الأكواد والملفات', { before: 0 }));
add(para('يضم هذا القسم الأكواد الكاملة المتبقية التي لم تُدرج كاملة في متن التقرير، حتى يحتوي التقرير على كل الأكواد المطلوبة.'));

add(h2('الملحق (أ): كود البيانات التجريبية — 03_seed_data.sql'));
addCodeFile('sql/part2/03_seed_data.sql', 'الكود (27): 03_seed_data.sql');

add(h2('الملحق (ب): محفزات التدقيق لكل الجداول — 11_audit_triggers_account.sql'));
addCodeFile('sql/part2/11_audit_triggers_account.sql', 'الكود (28): 11_audit_triggers_account.sql');

add(h2('الملحق (ج): كود الاختبارات الكامل — 13_tests.sql'));
addCodeFile('sql/part2/13_tests.sql', 'الكود (29): 13_tests.sql');

add(h2('الملحق (د): الملفات المساندة'));
add(h3('د.1 منح صلاحيات الجزء الثاني — 00_grants_homeworku.sql (يُنفَّذ كـ SYSTEM)'));
addCodeFile('sql/part2/00_grants_homeworku.sql', 'الكود (30): 00_grants_homeworku.sql');
add(h3('د.2 حذف كائنات الجزء الثاني — 01_drop_part2.sql (يُنفَّذ كـ homeworku)'));
addCodeFile('sql/part2/01_drop_part2.sql', 'الكود (31): 01_drop_part2.sql');
add(h3('د.3 تشغيل كل الجزء الثاني على XE — run_all_XE.sql'));
addCodeFile('sql/part2/run_all_XE.sql', 'الكود (32): run_all_XE.sql');
add(h3('د.4 إجراء تجربة الـ Deadlock — 16_deadlock_demo.sql (اختبار فقط، غير جزء من المخطط النهائي)'));
addCodeFile('sql/part2/16_deadlock_demo.sql', 'الكود (33): 16_deadlock_demo.sql');
add(h3('د.5 حذف جميع كائنات الجزء الأول (اختياري) — 00_drop_all.sql (يُنفَّذ كـ SYSTEM)'));
addCodeFile('sql/00_drop_all.sql', 'الكود (34): 00_drop_all.sql');

add(h2('الملحق (هـ): قائمة الملفات والمخرجات'));
addTable(
  ['المسار', 'المحتوى'],
  [
    ['sql/01_tablespace.sql … sql/09_backup.sql', 'سكربتات الجزء الأول (9 مهام)'],
    ['sql/00_drop_all.sql', 'حذف كائنات الجزء الأول (اختياري)'],
    ['sql/part2/00_grants_homeworku.sql', 'منح صلاحيات الجزء الثاني للمستخدم homeworku'],
    ['sql/part2/01_drop_part2.sql', 'حذف كائنات الجزء الثاني لإعادة التنفيذ'],
    ['sql/part2/02_schema.sql', 'إنشاء الجداول والقيود والتسلسلات'],
    ['sql/part2/03_seed_data.sql', 'البيانات التجريبية'],
    ['sql/part2/04_function_net_balance.sql', 'دالة صافي الرصيد (المهمة 1)'],
    ['sql/part2/05_procedure_transfer.sql', 'إجراء التحويل (المهمة 2)'],
    ['sql/part2/06_procedure_card_payment.sql و07_card_trigger.sql', 'الدفع بالبطاقة (المهمة 3)'],
    ['sql/part2/08_loan_payment_trigger.sql', 'محفز دفعات القرض (المهمة 4)'],
    ['sql/part2/09_view_loan_payments.sql', 'المنظور ومحفز INSTEAD OF (المهمة 5)'],
    ['sql/part2/10_package_audit.sql و11_audit_triggers_account.sql', 'سجل التدقيق JSON (المهمة 6)'],
    ['sql/part2/12_bitmap_indexes.sql و12b_xe_indexes.sql', 'الفهارس النقطية وبديل XE (المهمة 8)'],
    ['sql/part2/13_tests.sql', 'اختبارات المهام 1–7'],
    ['sql/part2/14_tuning_task9.sql', 'تحسين استعلام الدفعات (المهمة 9)'],
    ['sql/part2/15_tuning_task10.sql', 'تقرير المتأخرات والـ Covering Index (المهمة 10)'],
    ['sql/part2/16_deadlock_demo.sql', 'تجربة الـ Deadlock (المهمة 11)'],
    ['sql/part2/run_all_XE.sql', 'تشغيل الجزء الثاني كاملاً دفعة واحدة'],
    ['backup/HOMEWORKU_20261222.DMP + homeworku_backup.log', 'النسخة الاحتياطية الكاملة لمخطط homeworku'],
    ['report/images/schema_1.png … schema_3.png', 'صور مخطط قاعدة البيانات'],
    ['report/شرح_المشروع_الكامل.html', 'ملف شرح إضافي (HTML) لكل النقاط وأسئلة المقابلة'],
    ['output/*.txt', 'مخرجات التشغيل الفعلية: full_run.txt، task9_tuning.txt، task10_tuning.txt، deadlock_*.txt، safe_*.txt، final_checks.txt']
  ],
  'جدول (16): قائمة الملفات'
);

// ============================================================================
// BUILD DOCUMENT
// ============================================================================
const doc = new Document({
  creator: 'DB2 Project Group',
  title: 'تقرير مشروع DB2 — بنية قاعدة بيانات نظام إدارة بنك',
  description: 'تقرير كامل: بيئة Oracle 11g XE + نظام إدارة بنك (PL/SQL، فهارس، تقارير، تزامن)',
  styles: {
    default: {
      document: {
        run: { font: AR, size: 22, rightToLeft: true },
        paragraph: { bidirectional: true, spacing: { after: 120, line: 320 } }
      },
      heading1: {
        run: { font: AR, size: 34, bold: true, boldComplexScript: true, color: C.primary, rightToLeft: true },
        paragraph: { bidirectional: true, alignment: AlignmentType.RIGHT, spacing: { before: 280, after: 180, line: 340 } }
      },
      heading2: {
        run: { font: AR, size: 28, bold: true, boldComplexScript: true, color: C.secondary, rightToLeft: true },
        paragraph: { bidirectional: true, alignment: AlignmentType.RIGHT, spacing: { before: 260, after: 110, line: 320 } }
      },
      heading3: {
        run: { font: AR, size: 23, bold: true, boldComplexScript: true, color: C.accent, rightToLeft: true },
        paragraph: { bidirectional: true, alignment: AlignmentType.RIGHT, spacing: { before: 180, after: 70, line: 300 } }
      }
    }
  },
  sections: [{
    properties: {
      page: {
        size: { width: 11906, height: 16838 },
        margin: { top: 1000, right: 1000, bottom: 1000, left: 1000, header: 500, footer: 500 }
      }
    },
    headers: {
      default: new Header({
        children: [new Paragraph({
          bidirectional: true, alignment: AlignmentType.RIGHT,
          border: { bottom: { style: BorderStyle.SINGLE, size: 4, color: C.border, space: 4 } },
          children: [new TextRun({ text: 'تقرير مشروع DB2 — نظام إدارة بنك (Bank Management System) — Oracle 11g XE', rightToLeft: true, font: AR, size: 16, color: C.gray })]
        })]
      })
    },
    footers: {
      default: new Footer({
        children: [new Paragraph({
          bidirectional: true, alignment: AlignmentType.CENTER,
          children: [new TextRun({ children: ['صفحة ', PageNumber.CURRENT, ' من ', PageNumber.TOTAL_PAGES], rightToLeft: true, font: AR, size: 17, color: C.gray })]
        })]
      })
    },
    children: body
  }]
});

const outPath = rp('report', 'DB2_Project_Report.docx');
Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(outPath, buf);
  console.log('Wrote', outPath, buf.length, 'bytes; paragraphs/blocks:', body.length);
}).catch((e) => {
  console.error('ERROR building report:', e);
  process.exit(1);
});
