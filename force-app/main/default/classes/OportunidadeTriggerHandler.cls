/**
 * OportunidadeTriggerHandler
 * --------------------------
 * Onde mora a REGRA DE NEGÓCIO do trigger.
 *
 * Regra: quando uma venda muda de estágio PARA "Closed Won" (fechada/ganha),
 * criar automaticamente uma tarefa de follow-up para o dono da venda.
 *
 * Regra extra: se a venda for "grande" (valor >= VALOR_VENDA_GRANDE),
 * a tarefa vira URGENTE (prazo menor).
 */
public with sharing class OportunidadeTriggerHandler {

    private static final String ESTAGIO_GANHO = 'Closed Won';

    // Vendas a partir deste valor recebem atenção prioritária.
    // Num projeto real, isso viria de Custom Metadata para ser
    // configurável sem alterar código.
    private static final Decimal VALOR_VENDA_GRANDE = 100000;

    public static void aoFecharVenda(List<Opportunity> novas, Map<Id, Opportunity> antigasPorId) {

        List<Task> tarefasParaCriar = new List<Task>();

        for (Opportunity venda : novas) {
            Opportunity versaoAntiga = antigasPorId.get(venda.Id);

            // Só age quando o estágio MUDOU para "Closed Won".
            Boolean acabouDeFechar = venda.StageName == ESTAGIO_GANHO
                                  && versaoAntiga.StageName != ESTAGIO_GANHO;

            if (!acabouDeFechar) {
                continue; // pula pra próxima venda
            }

            // Lógica condicional: a venda é "grande"?
            Boolean vendaGrande = venda.Amount != null && venda.Amount >= VALOR_VENDA_GRANDE;

            tarefasParaCriar.add(new Task(
                Subject      = vendaGrande
                                 ? 'URGENTE: enviar contrato (venda grande)'
                                 : 'Enviar contrato e nota fiscal',
                WhatId       = venda.Id,                        // vincula a tarefa à venda
                OwnerId      = venda.OwnerId,                   // atribui ao dono da venda
                ActivityDate = Date.today().addDays(vendaGrande ? 1 : 3),
                Status       = 'Not Started',
                Priority     = 'High',
                Description  = 'Venda fechada: ' + venda.Name +
                               ' (R$ ' + venda.Amount + '). Enviar documentos ao cliente.'
            ));
        }

        // BULKIFICAÇÃO: um único DML fora do laço.
        if (!tarefasParaCriar.isEmpty()) {
            insert tarefasParaCriar;
        }
    }
}
