namespace TrilhasCarreira.Domain.Rules;

/// <summary>
/// RN06 – uma conexão (próximo passo) só aparece para o colaborador se o
/// salário-base do cargo destino for igual ou maior que o do cargo de origem.
/// O valor nunca é exibido: esta regra roda apenas no backend.
/// </summary>
public static class RegraSalarial
{
    /// <summary>
    /// Indica se a conexão origem → destino pode ser mostrada.
    /// Sem salário cadastrado em um dos lados, a regra não pode ser validada:
    /// a conexão fica oculta até o RH completar o cadastro.
    /// </summary>
    public static bool ConexaoPermitida(decimal? salarioOrigem, decimal? salarioDestino) =>
        salarioOrigem.HasValue && salarioDestino.HasValue && salarioDestino.Value >= salarioOrigem.Value;

    /// <summary>
    /// Dada a sequência de salários de uma trilha (na ordem das etapas),
    /// devolve o índice do próximo passo válido a partir de <paramref name="indiceOrigem"/>,
    /// ou null quando a etapa seguinte não respeita a regra (ou não existe).
    /// </summary>
    public static int? ProximoPasso(IReadOnlyList<decimal?> salariosPorEtapa, int indiceOrigem)
    {
        ArgumentNullException.ThrowIfNull(salariosPorEtapa);
        var proximo = indiceOrigem + 1;
        if (indiceOrigem < 0 || proximo >= salariosPorEtapa.Count) return null;
        return ConexaoPermitida(salariosPorEtapa[indiceOrigem], salariosPorEtapa[proximo]) ? proximo : null;
    }
}
