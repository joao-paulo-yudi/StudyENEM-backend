using Estudenem.Application.Materials;

namespace Estudenem.Application.Diagnosis;

/// <summary>
/// Diagnóstico das dificuldades além do conteúdo: habilidades fundamentais (leitura de gráficos, cálculo,
/// interpretação de texto…), eixos cognitivos do ENEM, evolução ao longo dos simulados e desempenho pelas
/// unidades temáticas e categorias da BNCC.
/// </summary>
public sealed record DiagnosisDto(
    int AnsweredQuestions,
    // Habilidades com dificuldade ou atenção, da mais grave para a menos grave (sem os eixos cognitivos).
    List<FoundationalSkillResultDto> Priorities,
    List<FoundationalSkillGroupDto> Groups,
    List<SkillTimelinePointDto> Timeline,
    List<BnccUnitPerformanceDto> ByBnccUnit
);

public sealed record FoundationalSkillGroupDto(string Group, string Label, List<FoundationalSkillResultDto> Skills);

/// <summary>
/// Resultado de uma habilidade fundamental. ObservedRate e ExpectedRate em %, Gap em pontos percentuais;
/// Status: "dificuldade", "atenção", "adequada", "ponto forte" ou "poucos dados".
/// </summary>
public sealed record FoundationalSkillResultDto(
    int Id,
    string Code,
    string Name,
    string Group,
    string Description,
    int Answered,
    int Correct,
    double Expected,
    double ObservedRate,
    double ExpectedRate,
    double Gap,
    double? Z,
    string Status,
    string Explanation,
    MaterialLinkDto? Material
);

/// <summary>Diferença observado − esperado (pontos percentuais) de cada habilidade depois de um simulado; nula com poucos dados.</summary>
public sealed record SkillTimelinePointDto(DateTime Date, Dictionary<string, double?> Gap);

/// <summary>Desempenho agregado por unidade temática, campo de atuação ou categoria da BNCC.</summary>
public sealed record BnccUnitPerformanceDto(string AreaCode, string Unit, int Total, int Correct, double Percentage, int Topics);
