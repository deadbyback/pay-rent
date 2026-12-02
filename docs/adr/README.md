# Архитектурные решения (ADR)

Решения 1–6 записаны кратко в таблице [ARCHITECTURE.md §10](../ARCHITECTURE.md#10-архитектурные-решения-adr-кратко). С этапа 3 каждое решение — отдельный файл: контекст, решение, альтернативы, последствия. Принятое решение не правится; если передумали — новый ADR со ссылкой «заменяет NNNN».

| # | Решение | Статус |
|---|---|---|
| [0007](0007-backend-go-postgres.md) | Сервер на Go + PostgreSQL, chi, sqlc, goose, OpenAPI | предложено |
| [0008](0008-object-storage-seaweedfs.md) | Фото в SeaweedFS (S3 API) вместо MinIO | принято 2026-12-02 |
| [0009](0009-auth-email-code-google.md) | Вход по email-коду и Google, JWT access + ротируемый refresh | предложено |
| [0010](0010-hosting-single-vps-eu.md) | Один VPS в ЕС, Docker Compose, WAL-G + restic | предложено |
| [0011](0011-separate-server-repo.md) | Сервер в отдельном репозитории `pay-rent-server`, контракт OpenAPI с тегами | принято 2026-12-02 |
| [0012](0012-sync-protocol.md) | Синхронизация строками: версии жилья, LWW, детерминированные id смет | предложено |
