using Estudenem.Application.Questions;

namespace Estudenem.Tests;

/// <summary>Endereços e textos das páginas públicas de questões.</summary>
public class PublicQuestionsTests
{
    [Theory]
    [InlineData(42, null, "42")]
    [InlineData(3, "ingles", "3-ingles")]
    [InlineData(3, "espanhol", "3-espanhol")]
    public void For_GeraEndereco_EVoltaPeloTryParse(int number, string? language, string slug)
    {
        Assert.Equal(slug, QuestionSlug.For(number, language));
        Assert.True(QuestionSlug.TryParse(slug, out int parsedNumber, out string? parsedLanguage));
        Assert.Equal(number, parsedNumber);
        Assert.Equal(language, parsedLanguage);
    }

    [Theory]
    [InlineData("")]
    [InlineData("0")]
    [InlineData("-3")]
    [InlineData("3-frances")]
    [InlineData("abc")]
    [InlineData("3-")]
    public void TryParse_EnderecoInvalido_RetornaFalso(string slug)
    {
        Assert.False(QuestionSlug.TryParse(slug, out _, out _));
    }

    [Fact]
    public void Paragraphs_TiraImagensLinksEMarcacao()
    {
        const string markdown = "**TEXTO I**\n\n![Charge](/midia/enem/2022/q01/a.webp)\n\nVeja [o mapa](http://x.y) e _responda_.\n\n";

        var paragraphs = PlainText.Paragraphs(markdown);

        Assert.Equal(["TEXTO I", "Veja o mapa e responda."], paragraphs);
    }

    [Fact]
    public void Excerpt_TextoLongo_CortaNoFimDeUmaPalavra()
    {
        string excerpt = PlainText.Excerpt("O desmatamento da Amazônia cresceu muito nas últimas décadas.", 30);

        Assert.Equal("O desmatamento da Amazônia…", excerpt);
        Assert.True(excerpt.Length <= 30);
    }
}
