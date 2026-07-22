# ⚡ Automação de Vendas — Salesforce Apex Trigger

> Automação em **Apex** que, ao fechar uma venda, cria automaticamente uma **tarefa de follow-up** para o vendedor. Implementado com o **Trigger Handler Pattern**, bulkificado e com **100% de cobertura de testes**.

![Salesforce](https://img.shields.io/badge/Salesforce-00A1E0?style=flat&logo=salesforce&logoColor=white)
![Apex](https://img.shields.io/badge/Apex-1798c1?style=flat&logo=salesforce&logoColor=white)
![Coverage](https://img.shields.io/badge/cobertura-100%25-brightgreen)

---

## 🎯 O problema

Quando um vendedor fecha um negócio, alguém precisa lembrar de enviar o contrato e a nota fiscal ao cliente. Fazer isso manualmente é falho — e-mails são esquecidos, clientes ficam sem resposta.

## 💡 A solução

Um **Apex Trigger** no objeto `Opportunity` que detecta quando o estágio muda para **"Closed Won"** e cria automaticamente uma `Task` de follow-up, atribuída ao dono da venda, com prazo de 3 dias e prioridade alta.

**Escalonamento por valor:** se a venda for grande (≥ R$ 100.000), a tarefa vira **urgente**, com prazo reduzido para 1 dia — lógica condicional de negócio.

## 🏗️ Arquitetura — Trigger Handler Pattern

```
OportunidadeTrigger.trigger          ← "magro": só detecta o evento e delega
        │
        ▼
OportunidadeTriggerHandler.cls       ← a regra de negócio vive aqui
        │
        ▼
OportunidadeTriggerHandlerTest.cls   ← 4 testes, 100% de cobertura
```

Separar o trigger da lógica é a **boa prática exigida no mercado**: deixa o código testável, reutilizável e evita o anti-padrão de "lógica dentro do trigger".

## ✅ Boas práticas aplicadas

| Prática | Como foi feito |
|---|---|
| **Trigger Handler Pattern** | Trigger apenas delega; a lógica fica na classe Handler |
| **Bulkificação** | Um único `insert` fora do laço — suporta 200+ registros sem estourar os *governor limits* |
| **Prevenção de duplicidade** | Compara `Trigger.new` com `Trigger.oldMap`: só age quando o estágio **muda** para ganho |
| **Cobertura de testes** | 100% (o Salesforce exige ≥ 75% para produção) |
| **Teste em massa** | Um teste processa **200 registros de uma vez**, provando a bulkificação |

## 🧪 Testes

| Teste | O que valida |
|---|---|
| `criaTarefaAoFecharVenda` | Caso feliz: fechou a venda → criou a tarefa |
| `naoCriaTarefaSeVendaNaoFechou` | Caso negativo: mudou de estágio mas não fechou → nenhuma tarefa |
| `naoDuplicaTarefaSeJaEstavaGanha` | Anti-duplicidade: editar uma venda já ganha não cria tarefa nova |
| `funcionaComMuitosRegistros` | Bulk: 200 vendas de uma vez → 200 tarefas, sem estourar limites |
| `escalonaVendaGrandeComTarefaUrgente` | Venda ≥ R$ 100.000 → tarefa urgente com prazo de 1 dia |

**Resultado:** 5/5 testes passando · **100% de cobertura** no trigger e no handler.

## 🚀 Como rodar

```bash
# autorizar sua org
sf org login web --alias minhaOrg --set-default

# deploy
sf project deploy start --source-dir force-app

# rodar os testes com cobertura
sf apex run test --tests OportunidadeTriggerHandlerTest --code-coverage --result-format human
```

## 📚 Conceitos demonstrados

- Apex Triggers (contexto `after update`, `Trigger.new`, `Trigger.oldMap`)
- Trigger Handler Pattern
- Bulkificação e Governor Limits
- DML e relacionamentos polimórficos (`Task.WhatId`)
- Classes de teste (`@isTest`, `Test.startTest/stopTest`, `Assert`)

## 🔗 Contato

- GitHub: [@thiagomirandahs](https://github.com/thiagomirandahs)
