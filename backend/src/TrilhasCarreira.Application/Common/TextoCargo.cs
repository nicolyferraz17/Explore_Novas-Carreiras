using System.Text.RegularExpressions;

namespace TrilhasCarreira.Application.Common;

/// <summary>Converte os textos livres da base de cargos em listas para a tela.</summary>
public static partial class TextoCargo
{
    private static readonly char[] Marcadores = ['•', '-', '*', ' ', '\t'];

    /// <summary>Requisitos: um por linha ou separados por ponto e vírgula.</summary>
    public static IReadOnlyList<string> Requisitos(string? texto) =>
        Quebrar(texto, ['\n', '\r', ';']);

    /// <summary>Competências: uma por linha ou separadas por ponto e vírgula.</summary>
    public static IReadOnlyList<string> Competencias(string? texto) =>
        Quebrar(texto, ['\n', '\r', ';']);

    /// <summary>
    /// Responsabilidades: texto corrido da Planilha Mor, quebrado em frases
    /// (ponto seguido de letra maiúscula) e em linhas.
    /// </summary>
    public static IReadOnlyList<string> Responsabilidades(string? texto)
    {
        if (string.IsNullOrWhiteSpace(texto)) return [];
        return FimDeFrase().Split(texto.Replace('\u00A0', ' '))
            .Select(frase => frase.Trim().TrimStart(Marcadores).TrimEnd('.', ';', ' ').Trim())
            .Where(frase => frase.Length > 0)
            .ToArray();
    }

    [GeneratedRegex(@"(?<=[.;])\s+(?=\p{Lu})|\r?\n")]
    private static partial Regex FimDeFrase();

    /// <summary>Indicadores: separados por ponto.</summary>
    public static IReadOnlyList<string> Indicadores(string? texto) =>
        Quebrar(texto, ['.', '\n', '\r']);

    private static string[] Quebrar(string? texto, char[] separadores)
    {
        if (string.IsNullOrWhiteSpace(texto)) return [];
        return texto
            .Split(separadores, StringSplitOptions.RemoveEmptyEntries)
            .Select(parte => parte.Trim().TrimStart(Marcadores).TrimEnd('.', ' ').Trim())
            .Where(parte => parte.Length > 0)
            .ToArray();
    }
}
