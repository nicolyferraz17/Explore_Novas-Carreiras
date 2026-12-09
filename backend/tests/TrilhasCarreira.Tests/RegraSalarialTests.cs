using TrilhasCarreira.Domain.Rules;

namespace TrilhasCarreira.Tests;

public class RegraSalarialTests
{
    [Theory]
    [InlineData(2000, 2500, true)]   // destino maior
    [InlineData(2000, 2000, true)]   // destino igual
    [InlineData(3262, 2635, false)]  // destino menor (caso real: Assistente → Analista de Sinistro I)
    public void ConexaoPermitida_compara_salarios(double origem, double destino, bool esperado) =>
        Assert.Equal(esperado, RegraSalarial.ConexaoPermitida((decimal)origem, (decimal)destino));

    [Fact]
    public void ConexaoPermitida_sem_salario_fica_oculta()
    {
        Assert.False(RegraSalarial.ConexaoPermitida(null, 2000m));
        Assert.False(RegraSalarial.ConexaoPermitida(2000m, null));
    }

    [Fact]
    public void ProximoPasso_respeita_a_regra_e_os_limites()
    {
        decimal?[] salarios = [1000m, 1500m, 1400m];
        Assert.Equal(1, RegraSalarial.ProximoPasso(salarios, 0));
        Assert.Null(RegraSalarial.ProximoPasso(salarios, 1));   // 1500 → 1400 não pode
        Assert.Null(RegraSalarial.ProximoPasso(salarios, 2));   // última etapa
        Assert.Null(RegraSalarial.ProximoPasso(salarios, -1));
    }
}
