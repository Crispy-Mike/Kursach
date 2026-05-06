from dataclasses import dataclass

from app.application.dto.report import (
    AppliedRuleDTO,
    ReportResponseDTO,
    ReportViolationDTO,
)
from app.application.ports.analysis_repository import AnalysisRepository
from app.core.errors import AppError
from app.domain.value_objects.analysis_status import AnalysisStatus
from app.infrastructure.neo4j.client import Neo4jClient


@dataclass(frozen=True, slots=True)
class GetReportUseCase:
    repository: AnalysisRepository
    client: Neo4jClient

    def execute(self, *, check_id: str) -> ReportResponseDTO:
        status = self.repository.get_status(check_id=check_id)
        if status is None:
            raise AppError(
                code="ANALYSIS_NOT_FOUND",
                message="Analysis was not found.",
                status_code=404,
            )

        if status.status is not AnalysisStatus.REPORT_READY:
            raise AppError(
                code="REPORT_NOT_READY",
                message="Report is not ready yet.",
                status_code=409,
                details={"status": status.status.value},
            )

        report = self.repository.get_report(check_id=check_id)
        if report is None:
            raise AppError(
                code="REPORT_NOT_FOUND",
                message="Report was not found.",
                status_code=404,
            )

        # Load full rule details from Neo4j
        applied_rules_dto = []
        for rule_code in report.rules:
            rule_data = self._get_rule_details(rule_code)
            applied_rules_dto.append(
                AppliedRuleDTO(
                    code=rule_code,
                    title=rule_data.get("title"),
                    category=rule_data.get("category"),
                    severity=rule_data.get("severity"),
                )
            )

        return ReportResponseDTO(
            check_id=report.check_id,
            overall_status=report.overall_status,
            determined_type=report.document_type,
            determined_semester=report.semester,
            applied_rules=applied_rules_dto,
            violations=[
                ReportViolationDTO(
                    violation_id=violation.violation_id,
                    code=violation.code,
                    message=violation.message,
                    severity=violation.severity,
                    confidence=violation.confidence,
                    evidence=violation.evidence_json,
                )
                for violation in report.violations
            ],
            recommendations=report.recommendations,
            summary=report.summary,
            type=report.document_type,
            semester=report.semester,
            rules=report.rules,
        )

    def _get_rule_details(self, rule_code: str) -> dict:
        """Fetch rule details from Neo4j."""
        query = """
        MATCH (r:Requirement {code: $code})
        RETURN r.title AS title, r.category AS category, r.severity AS severity
        """
        with self.client.get_session() as session:
            result = session.run(query, code=rule_code)
            record = result.single()
            if record:
                data = record.data()
                return {
                    "title": data.get("title"),
                    "category": data.get("category"),
                    "severity": data.get("severity"),
                }
        return {"title": None, "category": None, "severity": None}
