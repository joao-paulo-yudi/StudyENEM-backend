using System.Text;

namespace Estudenem.Infrastructure.Persistence;

/// <summary>Lê os scripts SQL embutidos no assembly (pasta Persistence/Migrations/Sql), usados pelas migrations.</summary>
public static class SqlScript
{
    public static string Load(string fileName)
    {
        var assembly = typeof(SqlScript).Assembly;
        var resource = assembly.GetManifestResourceNames()
            .SingleOrDefault(name => name.EndsWith("." + fileName, StringComparison.Ordinal))
            ?? throw new FileNotFoundException($"Script SQL embutido não encontrado: {fileName}");

        using var stream = assembly.GetManifestResourceStream(resource)!;
        using var reader = new StreamReader(stream, Encoding.UTF8);
        return reader.ReadToEnd();
    }

    /// <summary>
    /// Desfaz a carga de uma edição do ENEM (o Down das migrations CargaEnem&lt;ano&gt;): apaga as questões, as
    /// alternativas e as escalas da TRI do ano e, em seguida, os conteúdos, disciplinas, habilidades e áreas que
    /// ficaram sem uso. Falha (e a migration é desfeita) se alguma questão do ano já tiver sido respondida em simulados.
    /// </summary>
    public static string RemoveEnemEdition(int year) => $"""
        DELETE FROM alternativa WHERE questao_id IN (SELECT id FROM questao WHERE ano = {year});
        DELETE FROM questao WHERE ano = {year};
        DELETE FROM escala_tri WHERE ano = {year};
        DELETE FROM conteudo c
         WHERE NOT EXISTS (SELECT 1 FROM questao q WHERE q.conteudo_id = c.id)
           AND NOT EXISTS (SELECT 1 FROM simulado s WHERE s.conteudo_id = c.id);
        DELETE FROM disciplina d
         WHERE NOT EXISTS (SELECT 1 FROM conteudo c WHERE c.disciplina_id = d.id)
           AND NOT EXISTS (SELECT 1 FROM questao q WHERE q.disciplina_id = d.id);
        DELETE FROM habilidade h
         WHERE NOT EXISTS (SELECT 1 FROM questao q WHERE q.habilidade_id = h.id);
        DELETE FROM area a
         WHERE NOT EXISTS (SELECT 1 FROM disciplina d WHERE d.area_id = a.id)
           AND NOT EXISTS (SELECT 1 FROM habilidade h WHERE h.area_id = a.id)
           AND NOT EXISTS (SELECT 1 FROM escala_tri e WHERE e.area_id = a.id)
           AND NOT EXISTS (SELECT 1 FROM questao q WHERE q.area_id = a.id)
           AND NOT EXISTS (SELECT 1 FROM simulado s WHERE s.area_id = a.id)
           AND NOT EXISTS (SELECT 1 FROM resultado r WHERE r.area_id = a.id);
        """;
}
