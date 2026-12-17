using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Estudenem.Infrastructure.Persistence.Migrations
{
    /// <summary>
    /// Carga do banco de questões do ENEM 2019 (1ª aplicação, caderno azul): habilidades, disciplinas, conteúdos,
    /// escalas da TRI, 180 questões e suas alternativas (as de inglês não têm fonte textual). Matemática fica sem escala da TRI:
    /// os parâmetros publicados pelo INEP não reproduzem as notas oficiais.
    /// O script SQL (Persistence/Migrations/Sql/enem_2019.sql) é gerado por tools/enem-import/importar_enem.py
    /// e fica embutido no assembly.
    /// </summary>
    public partial class CargaEnem2019 : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(SqlScript.Load("enem_2019.sql"));
        }

        /// <inheritdoc cref="SqlScript.RemoveEnemEdition" />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(SqlScript.RemoveEnemEdition(2019));
        }
    }
}
