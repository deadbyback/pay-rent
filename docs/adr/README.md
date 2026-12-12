# Архитектурные решения (ADR)

Решения 1–6 записаны кратко в таблице [ARCHITECTURE.md §10](../ARCHITECTURE.md#10-архитектурные-решения-adr-кратко). С этапа 3 каждое решение — отдельный файл: контекст, решение, альтернативы, последствия. Серверные ADR (0007, 0009, 0010) живут в репозитории [pay-rent-server](https://github.com/deadbyback/pay-rent-server/tree/main/docs/adr), нумерация общая. Принятое решение не правится; если передумали — новый ADR со ссылкой «заменяет NNNN».

| # | Решение | Статус |
|---|---|---|
| [0007](https://github.com/deadbyback/pay-rent-server/blob/main/docs/adr/0007-backend-go-postgres.md) | Сервер на Go + PostgreSQL, chi, sqlc, goose, OpenAPI | принято, в pay-rent-server |
| [0008](0008-object-storage-seaweedfs.md) | Фото в SeaweedFS (S3 API) вместо MinIO | принято 2026-12-02 |
| [0009](https://github.com/deadbyback/pay-rent-server/blob/main/docs/adr/0009-auth-email-code-google.md) | Вход по email-коду и Google, JWT access + ротируемый refresh | предложено, в pay-rent-server |
| [0010](https://github.com/deadbyback/pay-rent-server/blob/main/docs/adr/0010-hosting-single-vps-eu.md) | Один VPS в ЕС, Docker Compose, WAL-G + restic | предложено, в pay-rent-server |
| [0011](0011-separate-server-repo.md) | Сервер в отдельном репозитории `pay-rent-server`, контракт OpenAPI с тегами | принято 2026-12-02 |
| [0012](0012-sync-protocol.md) | Синхронизация строками: версии жилья, LWW, детерминированные id смет | предложено |
| [0013](0013-ukraine-polygon-then-poland.md) | Украина — полигон, выход в Польшу по метрикам | предложено, пороги ждут подтверждения |
