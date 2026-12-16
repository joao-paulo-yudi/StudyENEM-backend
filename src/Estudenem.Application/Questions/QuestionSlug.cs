namespace Estudenem.Application.Questions;

/// <summary>
/// Trecho do endereço público de uma questão: o número no caderno ("42") e, nas questões 1 a 5 de
/// língua estrangeira, também a língua ("3-ingles", "3-espanhol").
/// </summary>
public static class QuestionSlug
{
    private static readonly string[] Languages = ["ingles", "espanhol"];

    public static string For(int number, string? foreignLanguage) =>
        foreignLanguage is null ? number.ToString(System.Globalization.CultureInfo.InvariantCulture) : $"{number}-{foreignLanguage}";

    public static bool TryParse(string? slug, out int number, out string? foreignLanguage)
    {
        number = 0;
        foreignLanguage = null;
        if (string.IsNullOrWhiteSpace(slug)) return false;

        var parts = slug.Trim().ToLowerInvariant().Split('-', 2);
        if (!int.TryParse(parts[0], System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out number)
            || number <= 0)
            return false;
        if (parts.Length == 2)
        {
            if (!Languages.Contains(parts[1])) return false;
            foreignLanguage = parts[1];
        }
        return true;
    }
}
