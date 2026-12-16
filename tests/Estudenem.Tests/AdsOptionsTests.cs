using System.ComponentModel.DataAnnotations;
using Estudenem.Api.Http;

namespace Estudenem.Tests;

/// <summary>Configuração do Google AdSense: formato do ID de editor, ads.txt e blocos por tela.</summary>
public class AdsOptionsTests
{
    private static List<ValidationResult> Validate(AdsOptions options) =>
        options.Validate(new ValidationContext(options)).ToList();

    [Fact]
    public void Validate_SemPublisherId_DesligadoESemErros()
    {
        var options = new AdsOptions();

        Assert.False(options.Enabled);
        Assert.Empty(Validate(options));
    }

    [Theory]
    [InlineData("ca-pub-1234567890123456")]
    [InlineData("pub-1234567890123456")]
    public void AdsTxt_ComOuSemPrefixoCa_GeraALinhaDoGoogle(string publisherId)
    {
        var options = new AdsOptions { PublisherId = publisherId };

        Assert.Empty(Validate(options));
        Assert.Equal("ca-pub-1234567890123456", options.AdClient);
        Assert.Equal("google.com, pub-1234567890123456, DIRECT, f08c47fec0942fa0\n", options.AdsTxt);
    }

    [Fact]
    public void Validate_PublisherIdInvalido_RetornaErro()
    {
        var options = new AdsOptions { PublisherId = "1234567890123456" };

        Assert.Single(Validate(options));
    }

    [Fact]
    public void Validate_SlotNaoNumerico_RetornaErro()
    {
        var options = new AdsOptions { PublisherId = "ca-pub-1234567890123456" };
        options.Slots["home"] = "1234567890";
        options.Slots["plano"] = "abc";

        var errors = Validate(options);

        Assert.Single(errors);
        Assert.Contains("plano", errors[0].ErrorMessage);
    }
}
