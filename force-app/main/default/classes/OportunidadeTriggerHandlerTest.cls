/**
 * OportunidadeTriggerHandlerTest
 * ------------------------------
 * Testes do trigger de automação de vendas.
 * Cobre: caso feliz, caso negativo, caso de duplicação e teste em MASSA.
 */
@isTest
private class OportunidadeTriggerHandlerTest {

    // Helper: cria uma venda em aberto.
    private static Opportunity novaVenda(String nome, String estagio) {
        return new Opportunity(
            Name = nome,
            StageName = estagio,
            CloseDate = Date.today().addDays(10)
        );
    }

    // CASO FELIZ: ao fechar a venda, a tarefa é criada.
    @isTest
    static void criaTarefaAoFecharVenda() {
        Opportunity venda = novaVenda('Venda teste', 'Prospecting');
        insert venda;

        Test.startTest();
        venda.StageName = 'Closed Won';
        update venda;
        Test.stopTest();

        List<Task> tarefas = [
            SELECT Id, Subject, Priority, WhatId
            FROM Task
            WHERE WhatId = :venda.Id
        ];

        Assert.areEqual(1, tarefas.size(), 'Deveria criar exatamente 1 tarefa de follow-up');
        Assert.areEqual('Enviar contrato e nota fiscal', tarefas[0].Subject, 'Assunto da tarefa incorreto');
        Assert.areEqual('High', tarefas[0].Priority, 'A tarefa deveria ser de alta prioridade');
    }

    // CASO NEGATIVO: mudou de estágio, mas NÃO fechou -> nenhuma tarefa.
    @isTest
    static void naoCriaTarefaSeVendaNaoFechou() {
        Opportunity venda = novaVenda('Venda em andamento', 'Prospecting');
        insert venda;

        Test.startTest();
        venda.StageName = 'Qualification';
        update venda;
        Test.stopTest();

        Integer total = [SELECT COUNT() FROM Task WHERE WhatId = :venda.Id];
        Assert.areEqual(0, total, 'Nao deveria criar tarefa para venda que nao fechou');
    }

    // ANTI-DUPLICAÇÃO: venda que JÁ estava ganha, ao ser editada, não gera nova tarefa.
    @isTest
    static void naoDuplicaTarefaSeJaEstavaGanha() {
        Opportunity venda = novaVenda('Venda ja ganha', 'Closed Won');
        insert venda;

        Test.startTest();
        venda.Description = 'apenas editando outro campo';
        update venda;
        Test.stopTest();

        Integer total = [SELECT COUNT() FROM Task WHERE WhatId = :venda.Id];
        Assert.areEqual(0, total, 'Nao deveria criar tarefa se a venda ja estava ganha antes');
    }

    // TESTE EM MASSA: 200 vendas de uma vez (prova que o codigo e bulkificado).
    @isTest
    static void funcionaComMuitosRegistros() {
        List<Opportunity> vendas = new List<Opportunity>();
        for (Integer i = 0; i < 200; i++) {
            vendas.add(novaVenda('Venda ' + i, 'Prospecting'));
        }
        insert vendas;

        for (Opportunity v : vendas) {
            v.StageName = 'Closed Won';
        }

        Test.startTest();
        update vendas;
        Test.stopTest();

        Integer total = [SELECT COUNT() FROM Task WHERE WhatId IN :vendas];
        Assert.areEqual(200, total, 'Deveria criar 1 tarefa para cada uma das 200 vendas');
    }

    // VENDA GRANDE: valor alto -> tarefa urgente com prazo de 1 dia.
    @isTest
    static void escalonaVendaGrandeComTarefaUrgente() {
        Opportunity venda = novaVenda('Venda grande', 'Prospecting');
        venda.Amount = 250000;
        insert venda;

        Test.startTest();
        venda.StageName = 'Closed Won';
        update venda;
        Test.stopTest();

        Task t = [SELECT Subject, ActivityDate FROM Task WHERE WhatId = :venda.Id LIMIT 1];
        Assert.areEqual('URGENTE: enviar contrato (venda grande)', t.Subject,
            'Venda grande deveria gerar tarefa urgente');
        Assert.areEqual(Date.today().addDays(1), t.ActivityDate,
            'Venda grande deveria ter prazo de 1 dia');
    }
}
