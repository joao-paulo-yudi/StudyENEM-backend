using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace Estudenem.Infrastructure.Persistence.Migrations
{
    /// <summary>
    /// Taxonomia da BNCC e matriz Q das habilidades fundamentais.
    /// <list type="bullet">
    /// <item>Esquema: código, unidade temática, habilidades da BNCC e resumo em <c>conteudo</c>; tabelas
    /// <c>componente</c> (habilidades fundamentais e eixos cognitivos) e <c>questao_componente</c> (matriz Q);
    /// <c>simulado.componente_id</c> para o treino de uma habilidade fundamental.</item>
    /// <item>Dados: Persistence/Migrations/Sql/bncc_taxonomia.sql, gerado por tools/enem-import/classificar_bncc.py,
    /// renomeia áreas e disciplinas para a BNCC, cria os objetos de conhecimento, reclassifica as questões de 2017 a
    /// 2023, leva simulados e fontes de estudo para a nova taxonomia e grava a matriz Q.</item>
    /// </list>
    /// O <c>Down</c> desfaz só o esquema: a reclassificação das questões não volta para a taxonomia anterior.
    /// </summary>
    public partial class TaxonomiaBncc : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "componente_id",
                table: "simulado",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "codigo",
                table: "conteudo",
                type: "character varying(20)",
                maxLength: 20,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "habilidades_bncc",
                table: "conteudo",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "resumo",
                table: "conteudo",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "unidade_tematica",
                table: "conteudo",
                type: "text",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "componente",
                columns: table => new
                {
                    id = table.Column<int>(type: "integer", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    codigo = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    nome = table.Column<string>(type: "text", nullable: false),
                    grupo = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    descricao = table.Column<string>(type: "text", nullable: false),
                    ordem = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_componente", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "questao_componente",
                columns: table => new
                {
                    questao_id = table.Column<int>(type: "integer", nullable: false),
                    componente_id = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_questao_componente", x => new { x.questao_id, x.componente_id });
                    table.ForeignKey(
                        name: "FK_questao_componente_componente_componente_id",
                        column: x => x.componente_id,
                        principalTable: "componente",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_questao_componente_questao_questao_id",
                        column: x => x.questao_id,
                        principalTable: "questao",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_simulado_componente_id",
                table: "simulado",
                column: "componente_id");

            migrationBuilder.CreateIndex(
                name: "IX_conteudo_codigo",
                table: "conteudo",
                column: "codigo",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_componente_codigo",
                table: "componente",
                column: "codigo",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_questao_componente_componente_id",
                table: "questao_componente",
                column: "componente_id");

            migrationBuilder.AddForeignKey(
                name: "FK_simulado_componente_componente_id",
                table: "simulado",
                column: "componente_id",
                principalTable: "componente",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.Sql(SqlScript.Load("bncc_taxonomia.sql"));
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_simulado_componente_componente_id",
                table: "simulado");

            migrationBuilder.DropTable(
                name: "questao_componente");

            migrationBuilder.DropTable(
                name: "componente");

            migrationBuilder.DropIndex(
                name: "IX_simulado_componente_id",
                table: "simulado");

            migrationBuilder.DropIndex(
                name: "IX_conteudo_codigo",
                table: "conteudo");

            migrationBuilder.DropColumn(
                name: "componente_id",
                table: "simulado");

            migrationBuilder.DropColumn(
                name: "codigo",
                table: "conteudo");

            migrationBuilder.DropColumn(
                name: "habilidades_bncc",
                table: "conteudo");

            migrationBuilder.DropColumn(
                name: "resumo",
                table: "conteudo");

            migrationBuilder.DropColumn(
                name: "unidade_tematica",
                table: "conteudo");
        }
    }
}
