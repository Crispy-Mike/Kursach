from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime

from app.application.ports.document_repository import DocumentRecord, DocumentRepository
from app.infrastructure.neo4j.client import Neo4jClient
from app.infrastructure.neo4j.cypher import CypherFileLoader


@dataclass(frozen=True, slots=True)
class Neo4jDocumentRepository(DocumentRepository):
    client: Neo4jClient
    cypher_loader: CypherFileLoader

    def save(self, *, document: DocumentRecord) -> None:
        query = self.cypher_loader.load_query("queries/save_document.cypher")

        with self.client.get_session() as session:
            session.run(
                query,
                document_id=document.document_id,
                filename=document.filename,
                format=document.format,
                status=document.status,
                storage_path=document.storage_path,
                sha256=document.sha256,
                size_bytes=document.size_bytes,
                uploaded_at=document.uploaded_at.isoformat(),
            ).consume()

    def get_by_id(self, *, document_id: str) -> DocumentRecord | None:
        query = self.cypher_loader.load_query("queries/get_document_by_id.cypher")

        with self.client.get_session() as session:
            result = session.run(query, document_id=document_id)
            record = result.single()
            if not record:
                return None

            data = record.data()
            return DocumentRecord(
                document_id=data["document_id"],
                filename=data["filename"],
                format=data["format"],
                status=data["status"],
                storage_path=data["storage_path"],
                sha256=data["sha256"],
                size_bytes=data["size_bytes"],
                uploaded_at=datetime.fromisoformat(data["uploaded_at"]),
            )
