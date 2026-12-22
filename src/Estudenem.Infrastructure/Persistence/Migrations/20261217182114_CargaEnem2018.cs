using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Estudenem.Infrastructure.Persistence.Migrations
{
    /// <summary>
    /// Carga do banco de questões do ENEM 2018 (1ª aplicação, caderno azul): habilidades, disciplinas, conteúdos,
    /// escalas da TRI, 180 questões e suas alternativas (as de inglês não têm fonte textual). Ciências da Natureza fica sem escala
    /// da TRI: os parâmetros publicados pelo INEP não reproduzem as notas oficiais.
    /// O script SQL (Persistence/Migrations/Sql/enem_2018.sql) é gerado por tools/enem-import/importar_enem.py
    /// e fica embutido no assembly.
    /// </summary>
    public partial class CargaEnem2018 : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(SqlScript.Load("enem_2018.sql"));
        }

        /// <inheritdoc cref="SqlScript.RemoveEnemEdition" />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(SqlScript.RemoveEnemEdition(2018));
        }
    }
}
