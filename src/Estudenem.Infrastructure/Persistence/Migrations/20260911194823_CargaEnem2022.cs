using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Estudenem.Infrastructure.Persistence.Migrations
{
    /// <summary>
    /// Carga do banco de questões do ENEM 2022 (1ª aplicação, caderno azul): áreas, habilidades da
    /// Matriz de Referência, disciplinas, conteúdos, escalas da TRI, 185 questões e suas alternativas.
    /// O script SQL (Persistence/Migrations/Sql/enem_2022.sql) é gerado por tools/enem-import/importar_enem.py
    /// e fica embutido no assembly.
    /// </summary>
    public partial class CargaEnem2022 : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(SqlScript.Load("enem_2022.sql"));
        }

        /// <inheritdoc cref="SqlScript.RemoveEnemEdition" />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(SqlScript.RemoveEnemEdition(2022));
        }
    }
}
