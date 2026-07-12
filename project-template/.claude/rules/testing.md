---
paths:
  - "**/*.spec.ts"
  - "**/*.test.ts"
  - "**/*.test.tsx"
  - "**/*.e2e-spec.ts"
  - "tests/**"
  - "**/*Test.java"
  - "jest.config.*"
  - "vitest.config.*"
---

# Regras de Testes

## Naming por stack
| Tipo | Backend NestJS | Frontend Vite/React | Java/Spring |
|---|---|---|---|
| Unit | `*.spec.ts` | `*.test.ts(x)` | `*Test.java` |
| Integration | `*.integration-spec.ts` | `*.integration.test.ts` | `*IT.java` |
| E2E | `*.e2e-spec.ts` em `./test/` | `*.e2e.spec.ts` em `./tests/e2e/` | `*E2ETest.java` |

## Localização
- **Unit**: co-localizado com o código (`user.service.ts` + `user.service.spec.ts` no mesmo diretório)
- **Integration**: pasta `./test/integration/` (precisam de banco, fixtures, mocks pesados)
- **E2E**: pasta `./test/e2e/` ou `./tests/e2e/` (sobem app inteira)

## Estrutura padrão de um teste (AAA + describe/it)
```ts
// ./src/users/user.service.spec.ts
describe('UserService', () => {
  describe('createUser', () => {
    it('deve criar usuário com dados válidos', async () => {
      // Arrange
      const dto = { name: 'João', email: 'joao@example.com' };

      // Act
      const result = await service.createUser(dto);

      // Assert
      expect(result.id).toBeDefined();
      expect(result.email).toBe(dto.email);
    });

    it('deve falhar quando email já existe', async () => {
      // ...
    });
  });
});
```

- `describe`: nome da classe/módulo (em **inglês**, seguindo convenção do framework)
- `it`: comportamento esperado (em **pt-BR**, começando com "deve")
- Estrutura **AAA**: Arrange (setup), Act (executar), Assert (verificar)

## Cobertura mínima (thresholds)
Configurar no `jest.config` / `vitest.config` pra **falhar o build** se cair abaixo:

```js
// jest.config.ts ou vitest.config.ts
coverageThreshold: {
  global: {
    statements: 70,
    branches: 70,
    functions: 70,
    lines: 70,
  },
  // Código crítico exige mais
  './src/auth/': {
    statements: 90,
    branches: 90,
  },
  './src/payments/': {
    statements: 90,
    branches: 90,
  },
}
```

## O que NÃO testar
- Código gerado (`./src/generated/`)
- Configurações puras (`./src/config/*.ts` que só lê env)
- Tipos TypeScript (`*.d.ts`)
- Index files de re-export

Excluir no `coveragePathIgnorePatterns`.

## Mocks
- Mockar **dependências externas** (banco, APIs HTTP, filesystem, tempo)
- **Não** mockar o código que está sendo testado
- Para data/hora: usar `vi.useFakeTimers()` (Vitest) ou `jest.useFakeTimers()`
- Para HTTP: `nock` (Node) ou MSW (frontend)

## Fixtures e seeds de teste
- Pasta `./test/fixtures/` com dados reutilizáveis
- Builders/factories pra criar entities (`UserBuilder.aUser().withEmail('x').build()`)
- Banco de teste: **SQLite em memória** quando possível, ou Postgres em container Docker

## Antes de cada PR
- `npm run test` deve passar 100%
- `npm run test:cov` deve respeitar thresholds
- `npm run test:e2e` em ambiente de HML antes de merge pra `production`

## Comandos esperados
```bash
npm run test         # roda unit tests
npm run test:watch   # modo watch (desenvolvimento)
npm run test:cov     # com coverage
npm run test:e2e     # end-to-end
```

## Antes de criar testes novos
- Verificar se já existe teste pro mesmo cenário (evitar duplicação)
- Confirmar a estrutura do projeto (unit co-localizado ou pasta separada?)
