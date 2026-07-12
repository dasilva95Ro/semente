---
paths:
  - "src/**/*.ts"
  - "src/**/*.tsx"
  - "src/**/*.java"
  - "src/common/logger/**"
  - "src/config/logging.*"
---

# Regras de Logging

## Princípios
- **Produção**: logs em JSON (parseável por agregadores tipo Loki, ELK, Datadog)
- **Desenvolvimento**: logs pretty/colorizados (legível no terminal)
- **Nunca** usar `console.log` em código de produção; sempre o logger oficial do projeto
- Toda request HTTP gera um **correlation ID** que aparece em todos os logs daquela operação

## Bibliotecas recomendadas
- **NestJS**: `nestjs-pino` (Pino é mais rápido e tem suporte nativo a JSON estruturado)
- **Spring Boot**: Logback com encoder JSON (`logstash-logback-encoder`)
- **Frontend (apenas em dev)**: console nativo + nunca logar dados sensíveis

## Níveis de log
| Nível | Quando usar |
|---|---|
| `trace` | Detalhes ultra-finos, normalmente desligado em PROD |
| `debug` | Diagnóstico durante desenvolvimento |
| `info` | Eventos esperados (request recebida, job iniciado) |
| `warn` | Algo inesperado mas recuperável (retry, fallback) |
| `error` | Falha que afeta o usuário (exception, timeout) |
| `fatal` | Falha que requer intervenção imediata (DB down, OOM) |

Em PROD, nível padrão é `info`. Variável de ambiente: `LOG_LEVEL=info|debug|warn|error`.

## Correlation ID (request tracing)
Toda request HTTP recebe (ou gera) um `X-Correlation-ID`:
- Se já vier no header, propagar
- Se não vier, gerar UUID v4
- Adicionar ao contexto do logger por toda a chain da request
- Retornar no response header pro cliente poder referenciar em suporte

**NestJS** (com `nestjs-pino`):
```ts
// ./src/main.ts
import { Logger as PinoLogger } from 'nestjs-pino';

app.useLogger(app.get(PinoLogger));
// O correlation ID é injetado automaticamente via genReqId
```

**Spring Boot** (com MDC):
```java
// Em filtro/interceptor:
String correlationId = request.getHeader("X-Correlation-ID");
if (correlationId == null) correlationId = UUID.randomUUID().toString();
MDC.put("correlationId", correlationId);
```

## Estrutura do log JSON (produção)
Todo log deve conter no mínimo:
```json
{
  "timestamp": "2026-05-17T12:34:56.789Z",
  "level": "info",
  "correlationId": "uuid-v4",
  "service": "[nome-app]-backend",
  "environment": "production",
  "message": "User created",
  "context": "UsersService",
  "userId": 42
}
```

## O que NUNCA logar
Mesmo em DEV, **nunca** registrar:
- Senhas (mesmo hash)
- Tokens JWT, refresh tokens, API keys
- CPF, CNPJ, RG completos (mascarar: `123.***.***-45`)
- Dados de cartão de crédito
- Conteúdo de `.env`
- Stack trace bruto contendo paths absolutos do servidor (ofuscar)

## O que sempre logar em handlers de erro
- Mensagem do erro
- Stack (em PROD, considerar truncar paths sensíveis)
- Correlation ID
- Usuário autenticado (apenas o `id`, nunca dados pessoais)
- Endpoint atingido
- Payload **sanitizado** (sem campos sensíveis)

## Auditoria (logs de negócio)
Eventos importantes pra auditoria têm logger separado ou tag `audit: true`:
- Login bem-sucedido e falho
- Mudança de senha
- Criação/exclusão de recurso crítico
- Mudança de permissão
- Acesso a dados sensíveis

Mantidos por período maior (90+ dias, dependendo da LGPD/política).

## Saída em servidor Linux
- Logs **sempre** via `stdout/stderr` (12-factor app)
- `systemd` captura via journal: `journalctl -u [nome-app] -f`
- Rotação automática pelo journald (não criar lógica custom de rotação na app)
- Para agregação centralizada: Promtail → Loki, Filebeat → ELK, Vector → qualquer destino
