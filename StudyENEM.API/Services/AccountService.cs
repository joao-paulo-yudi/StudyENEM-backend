using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using StudyENEM.API.Data;
using StudyENEM.API.DTOs;

namespace StudyENEM.API.Services;

/// <summary>
/// Direitos do titular (LGPD, art. 18): acesso e portabilidade (exportação em JSON), registro do aceite
/// dos termos e eliminação dos dados (exclusão da conta).
/// </summary>
public class AccountService(AppDbContext db, IOptions<DemoOptions> demo)
{
    public const string DeleteConfirmationWord = "EXCLUIR";

    public async Task<AccountDto> GetAsync(int userId)
    {
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == userId)
                   ?? throw new KeyNotFoundException("Conta não encontrada.");
        int attempts = await db.Attempts.CountAsync(a => a.UserId == userId);

        return new AccountDto(
            user.Name, user.Email, user.CreatedAt,
            HasPassword: user.PasswordHash is not null,
            HasGoogle: user.GoogleId is not null,
            user.TermsVersion, user.TermsAcceptedAt, LegalTerms.CurrentVersion,
            LegalTerms.IsConsentRequired(user),
            user.AgeGroup, user.GuardianConsent, attempts,
            IsDemo: DemoSeed.IsDemoAccount(demo.Value, user.Email));
    }

    /// <summary>Registra o aceite da versão vigente dos termos (contas criadas antes dela).</summary>
    public async Task<AuthUserDto> AcceptTermsAsync(int userId, ConsentDto dto)
    {
        var error = LegalTerms.Validate(dto);
        if (error is not null) throw new ArgumentException(error);

        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == userId)
                   ?? throw new KeyNotFoundException("Conta não encontrada.");
        LegalTerms.Apply(user, dto, DateTime.UtcNow);
        await db.SaveChangesAsync();
        return AuthService.ToDto(user);
    }

    /// <summary>
    /// Todos os dados pessoais que o StudyENEM guarda sobre o estudante, em formato legível por máquina.
    /// O hash e o salt da senha ficam de fora: não identificam a pessoa e só serviriam a um atacante.
    /// </summary>
    public async Task<object> ExportAsync(int userId)
    {
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == userId)
                   ?? throw new KeyNotFoundException("Conta não encontrada.");

        var attempts = await db.Attempts.AsNoTracking()
            .Where(a => a.UserId == userId)
            .OrderBy(a => a.StartedAt)
            .Select(a => new
            {
                id = a.Id,
                tipo = a.Mode,
                area = a.Area == null ? null : a.Area.Code,
                conteudo = a.Topic == null ? null : a.Topic.Name,
                linguaEstrangeira = a.ForeignLanguage,
                inicio = a.StartedAt,
                fim = a.FinishedAt,
                tempoLimiteSegundos = a.TimeLimitSeconds,
                tempoTotalSegundos = a.TimeTakenSeconds,
                respostas = a.Answers.OrderBy(r => r.Order).Select(r => new
                {
                    ordem = r.Order,
                    questao = new { ano = r.Question.Year, numero = r.Question.Number, linguaEstrangeira = r.Question.ForeignLanguage },
                    alternativaMarcada = r.SelectedOption == null ? null : r.SelectedOption.ToString(),
                    correta = r.IsCorrect,
                    tempoSegundos = r.TimeSpentSeconds,
                }),
                resultadosPorArea = a.Results.Select(r => new
                {
                    area = r.Area.Code,
                    questoes = r.TotalQuestions,
                    acertos = r.TotalCorrect,
                    percentual = r.Percentage,
                    notaTri = r.TriScore,
                    erroPadraoTri = r.TriStandardError,
                    tempoMedioSegundos = r.AverageTimeSeconds,
                }),
            })
            .ToListAsync();

        return new
        {
            exportadoEm = DateTime.UtcNow,
            descricao = "Dados pessoais guardados pelo StudyENEM (LGPD, art. 18, II e V). " +
                        "O plano de estudos e os indicadores são recalculados a partir destes simulados.",
            conta = new
            {
                nome = user.Name,
                email = user.Email,
                dataCadastro = user.CreatedAt,
                loginComSenha = user.PasswordHash is not null,
                contaGoogleVinculada = user.GoogleId is not null,
                faixaEtaria = user.AgeGroup,
                autorizacaoDoResponsavel = user.GuardianConsent,
                versaoTermosAceita = user.TermsVersion,
                dataAceiteTermos = user.TermsAcceptedAt,
            },
            simulados = attempts,
        };
    }

    /// <summary>
    /// Exclui a conta e, em cascata no banco, todos os simulados, respostas e resultados do estudante.
    /// A exclusão é imediata e definitiva.
    /// </summary>
    public async Task DeleteAsync(int userId, DeleteAccountDto dto)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == userId)
                   ?? throw new KeyNotFoundException("Conta não encontrada.");

        if (DemoSeed.IsDemoAccount(demo.Value, user.Email))
            throw new InvalidOperationException("Contas de demonstração são compartilhadas e não podem ser excluídas.");

        if (!string.Equals(dto.Confirmation?.Trim(), DeleteConfirmationWord, StringComparison.OrdinalIgnoreCase))
            throw new ArgumentException($"Digite {DeleteConfirmationWord} para confirmar a exclusão.");

        if (user.PasswordHash is not null &&
            !PasswordHasher.Verify(dto.Password ?? string.Empty, user.PasswordHash, user.PasswordSalt))
            throw new ArgumentException("Senha incorreta.");

        // usuario → simulado → resposta/resultado têm ON DELETE CASCADE.
        await db.Users.Where(u => u.Id == userId).ExecuteDeleteAsync();
    }
}
