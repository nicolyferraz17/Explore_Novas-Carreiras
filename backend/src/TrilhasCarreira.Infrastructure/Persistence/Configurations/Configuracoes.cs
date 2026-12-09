using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TrilhasCarreira.Domain.Entities;

namespace TrilhasCarreira.Infrastructure.Persistence.Configurations;

// Mapeamento Fluent API — espelha database/01_schema.sql (PostgreSQL).
// Os nomes viram snake_case no TrilhasDbContext (ex.: SalarioBase → salario_base),
// por isso as restrições CHECK abaixo já usam os nomes das colunas no banco.

internal static class Colunas
{
    public const string DataHora = "timestamp with time zone";
    public const string Agora = "now()";
}

internal sealed class AreaConfiguration : IEntityTypeConfiguration<Area>
{
    public void Configure(EntityTypeBuilder<Area> b)
    {
        b.ToTable("Area");
        b.HasKey(x => x.Id);
        b.Property(x => x.Id).UseIdentityByDefaultColumn();
        b.Property(x => x.Nome).HasMaxLength(100).IsRequired();
        b.Property(x => x.Descricao).HasMaxLength(500);
        b.Property(x => x.Ordem).HasDefaultValue(0);
        b.Property(x => x.Ativa).HasDefaultValue(true);
        b.Property(x => x.CriadoEm).HasColumnType(Colunas.DataHora).HasDefaultValueSql(Colunas.Agora);
        b.Property(x => x.AtualizadoEm).HasColumnType(Colunas.DataHora);
        b.HasIndex(x => x.Nome).IsUnique().HasDatabaseName("UQ_Area_Nome");
    }
}

internal sealed class CargoConfiguration : IEntityTypeConfiguration<Cargo>
{
    public void Configure(EntityTypeBuilder<Cargo> b)
    {
        b.ToTable("Cargo", t => t.HasCheckConstraint("ck_cargo_salario_base", "salario_base IS NULL OR salario_base >= 0"));
        b.HasKey(x => x.Id);
        b.Property(x => x.Id).UseIdentityByDefaultColumn();
        b.Property(x => x.Nome).HasMaxLength(150).IsRequired();
        b.Property(x => x.Setor).HasMaxLength(100);
        b.Property(x => x.CodigoCbo).HasMaxLength(10);
        b.Property(x => x.SalarioBase).HasPrecision(12, 2);
        b.Property(x => x.Missao).HasColumnType("text");
        b.Property(x => x.Responsabilidades).HasColumnType("text");
        b.Property(x => x.Requisitos).HasColumnType("text");
        b.Property(x => x.Competencias).HasColumnType("text");
        b.Property(x => x.Indicadores).HasColumnType("text");
        b.Property(x => x.Ativo).HasDefaultValue(true);
        b.Property(x => x.CriadoEm).HasColumnType(Colunas.DataHora).HasDefaultValueSql(Colunas.Agora);
        b.Property(x => x.AtualizadoEm).HasColumnType(Colunas.DataHora);

        b.HasOne(x => x.Area).WithMany(a => a.Cargos).HasForeignKey(x => x.AreaId)
            .OnDelete(DeleteBehavior.Restrict).HasConstraintName("FK_Cargo_Area");
        b.HasIndex(x => new { x.AreaId, x.Nome }).IsUnique().HasDatabaseName("UQ_Cargo_Area_Nome");
        b.HasIndex(x => x.Nome).HasDatabaseName("IX_Cargo_Nome");
    }
}

internal sealed class TrilhaConfiguration : IEntityTypeConfiguration<Trilha>
{
    public void Configure(EntityTypeBuilder<Trilha> b)
    {
        b.ToTable("Trilha");
        b.HasKey(x => x.Id);
        b.Property(x => x.Id).UseIdentityByDefaultColumn();
        b.Property(x => x.Nome).HasMaxLength(150).IsRequired();
        b.Property(x => x.Descricao).HasMaxLength(500);
        b.Property(x => x.Ativa).HasDefaultValue(true);
        b.Property(x => x.CriadoEm).HasColumnType(Colunas.DataHora).HasDefaultValueSql(Colunas.Agora);
        b.Property(x => x.AtualizadoEm).HasColumnType(Colunas.DataHora);

        b.HasOne(x => x.Area).WithMany(a => a.Trilhas).HasForeignKey(x => x.AreaId)
            .OnDelete(DeleteBehavior.Restrict).HasConstraintName("FK_Trilha_Area");
        b.HasIndex(x => new { x.AreaId, x.Nome }).IsUnique().HasDatabaseName("UQ_Trilha_Area_Nome");
    }
}

internal sealed class TrilhaEtapaConfiguration : IEntityTypeConfiguration<TrilhaEtapa>
{
    public void Configure(EntityTypeBuilder<TrilhaEtapa> b)
    {
        b.ToTable("TrilhaEtapa", t => t.HasCheckConstraint("ck_trilha_etapa_ordem", "ordem >= 1"));
        b.HasKey(x => x.Id);
        b.Property(x => x.Id).UseIdentityByDefaultColumn();

        b.HasOne(x => x.Trilha).WithMany(t => t.Etapas).HasForeignKey(x => x.TrilhaId)
            .OnDelete(DeleteBehavior.Cascade).HasConstraintName("FK_TrilhaEtapa_Trilha");
        b.HasOne(x => x.Cargo).WithMany(c => c.Etapas).HasForeignKey(x => x.CargoId)
            .OnDelete(DeleteBehavior.Restrict).HasConstraintName("FK_TrilhaEtapa_Cargo");

        b.HasIndex(x => new { x.TrilhaId, x.Ordem }).IsUnique().HasDatabaseName("UQ_TrilhaEtapa_Ordem");
        b.HasIndex(x => new { x.TrilhaId, x.CargoId }).IsUnique().HasDatabaseName("UQ_TrilhaEtapa_Cargo");
        b.HasIndex(x => x.CargoId).HasDatabaseName("IX_TrilhaEtapa_CargoId");
    }
}
