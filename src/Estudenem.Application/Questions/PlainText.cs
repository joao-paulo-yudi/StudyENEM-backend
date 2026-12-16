using System.Text.RegularExpressions;

namespace Estudenem.Application.Questions;

/// <summary>
/// Texto simples a partir do Markdown das questões, para resumos (listas, descrição da página) e para
/// o HTML que o servidor entrega a robôs de busca sem JavaScript. Imagens saem; links viram o texto.
/// </summary>
public static partial class PlainText
{
    /// <summary>Parágrafos do texto, sem marcação; imagens e linhas vazias são descartadas.</summary>
    public static IReadOnlyList<string> Paragraphs(string? markdown) =>
        BlankLines().Split(markdown ?? string.Empty)
            .Select(Inline)
            .Where(p => p.Length > 0)
            .ToList();

    /// <summary>Começo do texto em uma linha, cortado no fim de uma palavra.</summary>
    public static string Excerpt(string? markdown, int maxLength)
    {
        string text = string.Join(' ', Paragraphs(markdown));
        if (text.Length <= maxLength) return text;
        int cut = text.LastIndexOf(' ', maxLength - 1);
        return text[..(cut > maxLength / 2 ? cut : maxLength - 1)].TrimEnd(',', ';', ':', '.', ' ') + "…";
    }

    private static string Inline(string block)
    {
        string text = Image().Replace(block, " ");
        text = Link().Replace(text, "$1");
        text = Heading().Replace(text, string.Empty);
        text = Emphasis().Replace(text, string.Empty);
        text = TableRule().Replace(text, " ");
        text = text.Replace('|', ' ').Replace('\\', ' ');
        return Spaces().Replace(text, " ").Trim();
    }

    [GeneratedRegex(@"\r?\n\s*\r?\n")] private static partial Regex BlankLines();
    [GeneratedRegex(@"!\[[^\]]*\]\([^)]*\)")] private static partial Regex Image();
    [GeneratedRegex(@"\[([^\]]*)\]\([^)]*\)")] private static partial Regex Link();
    [GeneratedRegex(@"(?m)^\s{0,3}(#{1,6}|>)\s*")] private static partial Regex Heading();
    [GeneratedRegex(@"\*\*|__|(?<!\w)[*_]|[*_](?!\w)")] private static partial Regex Emphasis();
    [GeneratedRegex(@"(?m)^\s*\|?\s*:?-{3,}.*$")] private static partial Regex TableRule();
    [GeneratedRegex(@"\s+")] private static partial Regex Spaces();
}
