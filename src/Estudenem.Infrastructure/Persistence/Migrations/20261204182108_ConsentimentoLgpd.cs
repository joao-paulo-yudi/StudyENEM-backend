using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Estudenem.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class ConsentimentoLgpd : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "consentimento_responsavel",
                table: "usuario",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<DateTime>(
                name: "data_aceite_termos",
                table: "usuario",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "faixa_etaria",
                table: "usuario",
                type: "character varying(12)",
                maxLength: 12,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "versao_termos",
                table: "usuario",
                type: "character varying(20)",
                maxLength: 20,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "consentimento_responsavel",
                table: "usuario");

            migrationBuilder.DropColumn(
                name: "data_aceite_termos",
                table: "usuario");

            migrationBuilder.DropColumn(
                name: "faixa_etaria",
                table: "usuario");

            migrationBuilder.DropColumn(
                name: "versao_termos",
                table: "usuario");
        }
    }
}
