/**
 * OportunidadeTriggerHandler
 * --------------------------
 * Onde mora a REGRA DE NEGÓCIO do trigger.
 *
 * Regra: quando uma venda muda de estágio PARA "Closed Won" (fechada/ganha),
 * criar automaticamente uma tarefa de follow-up para o dono da venda.
 */
public with sharing class OportunidadeTriggerHandler {

    private static final String ESTAGIO_GANHO = 'Closed Won';

    public static void aoFecharVenda(List<Opportunity> novas, Map<Id, Opportunity> antigasPorId) {

        List<Task> tarefasParaCriar = new List<Task>();

        for (Opportunity venda : novas) {
            Opportunity versaoAntiga = antigasPorId.get(venda.Id);

            // Só age quando o estágio MUDOU para "Closed Won".
            // (Sem essa checagem, qualquer edição numa venda já ganha
            //  criaria uma tarefa duplicada.)
            Boolean acabouDeFechar = venda.StageName == ESTAGIO_GANHO
                                  && versaoAntiga.StageName != ESTAGIO_GANHO;

            if (acabouDeFechar) {
                tarefasParaCriar.add(new Task(
                    Subject      = 'Enviar contrato e nota fiscal',
                    WhatId       = venda.Id,          // vincula a tarefa à venda
                    OwnerId      = venda.OwnerId,     // atribui ao dono da venda
                    ActivityDate = Date.today().addDays(3),
                    Status       = 'Not Started',
                    Priority     = 'High',
                    Description  = 'Venda fechada: ' + venda.Name + '. Enviar documentos ao cliente.'
                ));
            }
        }

        // BULKIFICAÇÃO: um único DML fora do laço.
        // Se fizéssemos "insert" dentro do for, estouraríamos o
        // governor limit de 150 operações DML com 151+ registros.
        if (!tarefasParaCriar.isEmpty()) {
            insert tarefasParaCriar;
        }
    }
}
