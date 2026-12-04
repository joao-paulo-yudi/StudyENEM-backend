using StudyENEM.API.DTOs;
using StudyENEM.API.Models;
using StudyENEM.API.Services;
using Xunit;

namespace StudyENEM.Tests;

public class LegalTermsTests
{
    [Fact]
    public void Adulto_que_aceitou_os_termos_e_valido() =>
        Assert.Null(LegalTerms.Validate(new ConsentDto(true, LegalTerms.Adult)));

    [Fact]
    public void Sem_aceite_dos_termos_e_recusado()
    {
        Assert.NotNull(LegalTerms.Validate(null));
        Assert.NotNull(LegalTerms.Validate(new ConsentDto(false, LegalTerms.Adult)));
    }

    [Fact]
    public void Adolescente_exige_autorizacao_do_responsavel()
    {
        Assert.NotNull(LegalTerms.Validate(new ConsentDto(true, LegalTerms.Teen, GuardianConsent: false)));
        Assert.Null(LegalTerms.Validate(new ConsentDto(true, LegalTerms.Teen, GuardianConsent: true)));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("crianca")]
    public void Faixa_etaria_ausente_ou_desconhecida_e_recusada(string? ageGroup) =>
        Assert.NotNull(LegalTerms.Validate(new ConsentDto(true, ageGroup, GuardianConsent: true)));

    [Fact]
    public void Aceite_registra_a_versao_vigente_e_descarta_autorizacao_de_adulto()
    {
        var user = new User();
        var now = new DateTime(2026, 12, 4, 12, 0, 0, DateTimeKind.Utc);
        LegalTerms.Apply(user, new ConsentDto(true, LegalTerms.Adult, GuardianConsent: true), now);

        Assert.Equal(LegalTerms.CurrentVersion, user.TermsVersion);
        Assert.Equal(now, user.TermsAcceptedAt);
        Assert.Equal(LegalTerms.Adult, user.AgeGroup);
        Assert.False(user.GuardianConsent);
        Assert.False(LegalTerms.IsConsentRequired(user));
    }

    [Fact]
    public void Conta_sem_aceite_ou_com_versao_antiga_precisa_aceitar()
    {
        Assert.True(LegalTerms.IsConsentRequired(new User()));
        Assert.True(LegalTerms.IsConsentRequired(new User { TermsVersion = "2026-01-01" }));
    }
}
