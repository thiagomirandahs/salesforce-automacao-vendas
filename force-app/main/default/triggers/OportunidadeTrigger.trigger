/**
 * OportunidadeTrigger
 * -------------------
 * Dispara automaticamente quando uma Oportunidade (venda) é ALTERADA.
 *
 * BOA PRÁTICA: o trigger é "magro" — ele NÃO contém regra de negócio.
 * Ele apenas delega para a classe Handler. Isso se chama
 * "Trigger Handler Pattern" e é o padrão exigido no mercado.
 */
trigger OportunidadeTrigger on Opportunity (after update) {

    if (Trigger.isAfter && Trigger.isUpdate) {
        OportunidadeTriggerHandler.aoFecharVenda(Trigger.new, Trigger.oldMap);
    }
}
