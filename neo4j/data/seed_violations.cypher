// Seed violations for testing
// Этапы:
// 1. Находим существующие проверки с REPORT_READY
// 2. Обновляем их статус на ERROR
// 3. Добавляем нарушения в Report

// Шаг 1: Находим проверки
MATCH (check:Check {check_id: "57d8c8a8-6a99-416e-ae62-5ba37f8b571c"})
RETURN check;

// Шаг 2: Создаём violations и обновляем Report
MATCH (check:Check {check_id: "57d8c8a8-6a99-416e-ae62-5ba37f8b571c"})
MATCH (check)-[:FOR_CHECK]->(report:Report)
SET report.violations_json = '[
  {
    "violation_id": "viol-001",
    "code": "REQ-CONCLUSION-001",
    "message": "Раздел Conclusion отсутствует в документе.",
    "severity": "high",
    "category": "structure",
    "confidence": 0.95,
    "evidence_json": {"section": "conclusion", "found": false}
  },
  {
    "violation_id": "viol-002", 
    "code": "REQ-FONT-001",
    "message": "Основной текст использует шрифт Arial вместо Times New Roman 14pt.",
    "severity": "medium",
    "category": "formatting",
    "confidence": 0.87,
    "evidence_json": {"expected_font": "Times New Roman", "actual_font": "Arial", "expected_size": 14}
  }
]'
SET report.overall_status = 'non-compliant'
RETURN report;

// Шаг 3: Обновляем статус проверки на ERROR
MATCH (check:Check {check_id: "57d8c8a8-6a99-416e-ae62-5ba37f8b571c"})
SET check.status = 'ERROR',
    check.error = 'Правила нарушены: 2 нарушения найдено',
    check.finished_at = datetime()
RETURN check;
