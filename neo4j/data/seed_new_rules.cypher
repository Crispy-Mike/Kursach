// Добавление 10 новых правил для проверки курсовых работ

// 1. Ссылки на источники
MERGE (r1:Requirement {code: "REQ-REFERENCES-001"})
SET r1.title = "References section is required",
    r1.category = "structure",
    r1.severity = "high",
    r1.condition_json = "{\"type\":\"required_section\",\"section\":\"references\",\"min_occurrences\":1}",
    r1.message_template = "Document must contain a References/Bibliography section.",
    r1.recommendation = "Add a References section listing all cited sources.",
    r1.version = "1.0.0",
    r1.is_active = true;

// 2. Нумерация страниц
MERGE (r2:Requirement {code: "REQ-PAGE-NUMBERS-001"})
SET r2.title = "Page numbers are required",
    r2.category = "formatting",
    r2.severity = "medium",
    r2.condition_json = "{\"type\":\"page_numbers\",\"position\":\"bottom_center\"}",
    r2.message_template = "Document must have page numbers.",
    r2.recommendation = "Add page numbers to the footer or header.",
    r2.version = "1.0.0",
    r2.is_active = true;

// 3. Оглавление
MERGE (r3:Requirement {code: "REQ-TOC-001"})
SET r3.title = "Table of Contents is required",
    r3.category = "structure",
    r3.severity = "medium",
    r3.condition_json = "{\"type\":\"required_section\",\"section\":\"table_of_contents\",\"min_occurrences\":1}",
    r3.message_template = "Document must contain a Table of Contents for documents longer than 5 pages.",
    r3.recommendation = "Add an auto-generated Table of Contents after the title page.",
    r3.version = "1.0.0",
    r3.is_active = true;

// 4. Поля документа
MERGE (r4:Requirement {code: "REQ-MARGINS-001"})
SET r4.title = "Standard margins are required",
    r4.category = "formatting",
    r4.severity = "low",
    r4.condition_json = "{\"type\":\"margins\",\"left\":30,\"right\":10,\"top\":20,\"bottom\":20,\"unit\":\"mm\"}",
    r4.message_template = "Document margins must follow standard requirements (left 30mm, others 10-20mm).",
    r4.recommendation = "Set page margins: left 30mm, right 10mm, top/bottom 20mm.",
    r4.version = "1.0.0",
    r4.is_active = true;

// 5. Форматирование заголовков
MERGE (r5:Requirement {code: "REQ-HEADINGS-001"})
SET r5.title = "Headings must be formatted consistently",
    r5.category = "formatting",
    r5.severity = "medium",
    r5.condition_json = "{\"type\":\"heading_style\",\"bold\":true,\"no_ending_period\":true}",
    r5.message_template = "Section headings should be bold without ending periods.",
    r5.recommendation = "Format all section headings in bold, without periods at the end.",
    r5.version = "1.0.0",
    r5.is_active = true;

// 6. Списки литературы по ГОСТ
MERGE (r6:Requirement {code: "REQ-BIBLIOGRAPHY-GOST-001"})
SET r6.title = "Bibliography must follow GOST standards",
    r6.category = "citation",
    r6.severity = "high",
    r6.condition_json = "{\"type\":\"citation_style\",\"style\":\"gost_2008\"}",
    r6.message_template = "Bibliography entries must follow GOST R 7.0.5-2008 format.",
    r6.recommendation = "Format all bibliography entries according to GOST R 7.0.5-2008 standards.",
    r6.version = "1.0.0",
    r6.is_active = true;

// 7. Заголовок страницы
MERGE (r7:Requirement {code: "REQ-TITLE-PAGE-001"})
SET r7.title = "Title page must follow template",
    r7.category = "structure",
    r7.severity = "high",
    r7.condition_json = "{\"type\":\"required_section\",\"section\":\"title_page\",\"must_match_template\":true}",
    r7.message_template = "Title page must match the official template.",
    r7.recommendation = "Use the official title page template from your department.",
    r7.version = "1.0.0",
    r7.is_active = true;

// 8. Объём документа
MERGE (r8:Requirement {code: "REQ-PAGE-COUNT-001"})
SET r8.title = "Document must meet page count requirements",
    r8.category = "requirements",
    r8.severity = "high",
    r8.condition_json = "{\"type\":\"page_count\",\"min\":25,\"max\":35,\"includes_appendices\":false}",
    r8.message_template = "Document must be between 25-35 pages (excluding appendices).",
    r8.recommendation = "Ensure document body is 25-35 pages, excluding appendices and bibliography.",
    r8.version = "1.0.0",
    r8.is_active = true;

// 9. Подписи к иллюстрациям
MERGE (r9:Requirement {code: "REQ-FIGURE-CAPTIONS-001"})
SET r9.title = "All figures must have captions",
    r9.category = "content",
    r9.severity = "medium",
    r9.condition_json = "{\"type\":\"figure_captions\",\"required\":true,\"format\":\"Figure N: Description\"}",
    r9.message_template = "All figures, charts, and tables must have numbered captions.",
    r9.recommendation = "Add captions to all figures in format: 'Figure 1: Description of figure'.",
    r9.version = "1.0.0",
    r9.is_active = true;

// 10. Приложения
MERGE (r10:Requirement {code: "REQ-APPENDICES-001"})
SET r10.title = "Appendices must be properly formatted",
    r10.category = "structure",
    r10.severity = "low",
    r10.condition_json = "{\"type\":\"appendices\",\"label_format\":\"APPENDIX A\",\"separate_pages\":true}",
    r10.message_template = "Appendices must be labeled and placed on separate pages.",
    r10.recommendation = "Label appendices as APPENDIX A, B, C... and start each on a new page.",
    r10.version = "1.0.0",
    r10.is_active = true;

// Связываем все новые правила с типом документа и семестром
MATCH (type:DocumentType {code: "COURSE_PROJECT_NOTE"})
MATCH (semester:Semester {number: 4})
MATCH (r:Requirement)
WHERE r.code IN [
  "REQ-REFERENCES-001",
  "REQ-PAGE-NUMBERS-001",
  "REQ-TOC-001",
  "REQ-MARGINS-001",
  "REQ-HEADINGS-001",
  "REQ-BIBLIOGRAPHY-GOST-001",
  "REQ-TITLE-PAGE-001",
  "REQ-PAGE-COUNT-001",
  "REQ-FIGURE-CAPTIONS-001",
  "REQ-APPENDICES-001"
]
MERGE (r)-[:APPLIES_TO_TYPE]->(type)
MERGE (r)-[:APPLIES_TO_SEMESTER]->(semester);

// Проверка: сколько всего правил теперь
MATCH (r:Requirement) WHERE r.is_active = true RETURN count(r) as total_active_rules;
