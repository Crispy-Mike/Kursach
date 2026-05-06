MATCH (d:Document {document_id: $document_id})
RETURN
    d.document_id AS document_id,
    d.filename AS filename,
    d.format AS format,
    d.status AS status,
    d.storage_path AS storage_path,
    d.sha256 AS sha256,
    d.size_bytes AS size_bytes,
    d.uploaded_at AS uploaded_at;
