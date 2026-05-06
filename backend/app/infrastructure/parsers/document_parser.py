from __future__ import annotations

import logging
from dataclasses import dataclass
from io import BytesIO
from typing import Protocol

logger = logging.getLogger(__name__)


@dataclass(frozen=True, slots=True)
class ParsedDocument:
    text: str
    metadata: dict[str, object]


class DocumentParser(Protocol):
    def parse(self, content: bytes, filename: str) -> ParsedDocument:
        ...


class DocxParser:
    """Parser for .docx documents using python-docx."""

    def parse(self, content: bytes, filename: str) -> ParsedDocument:
        try:
            from docx import Document
        except ImportError:
            logger.error("python-docx is not installed. Install with: pip install python-docx")
            raise

        doc_buffer = BytesIO(content)
        doc = Document(doc_buffer)

        paragraphs = []
        for para in doc.paragraphs:
            text = para.text.strip()
            if text:
                paragraphs.append(text)

        full_text = "\n\n".join(paragraphs)

        metadata = {
            "filename": filename,
            "paragraph_count": len(doc.paragraphs),
            "has_tables": len(doc.tables) > 0,
        }

        return ParsedDocument(text=full_text, metadata=metadata)


class PdfParser:
    """Parser for .pdf documents using pdfplumber."""

    def parse(self, content: bytes, filename: str) -> ParsedDocument:
        try:
            import pdfplumber
        except ImportError:
            logger.error("pdfplumber is not installed. Install with: pip install pdfplumber")
            raise

        pdf_buffer = BytesIO(content)

        paragraphs = []
        with pdfplumber.open(pdf_buffer) as pdf:
            for page in pdf.pages:
                text = page.extract_text()
                if text:
                    paragraphs.append(text)

        full_text = "\n\n".join(paragraphs)

        metadata = {
            "filename": filename,
            "page_count": len(pdf.pages) if "pdf" in dir() else 0,
        }

        return ParsedDocument(text=full_text, metadata=metadata)


def get_parser_for_format(format: str) -> DocumentParser:
    """Factory function to get the appropriate parser for a file format."""
    if format == "docx":
        return DocxParser()
    elif format == "pdf":
        return PdfParser()
    else:
        raise ValueError(f"Unsupported document format: {format}")
