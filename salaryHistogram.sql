USE university;

CREATE OR ALTER PROCEDURE dbo.salaryHistogram
    @numIntervalos INT
AS
BEGIN
    DECLARE @minSalario FLOAT;
    DECLARE @maxSalario FLOAT;
    DECLARE @tamanhoIntervalo FLOAT;

    SELECT
        @minSalario = MIN(salary),
        @maxSalario = MAX(salary)
    FROM dbo.instructor;

    SET @tamanhoIntervalo = (@maxSalario - @minSalario) / @numIntervalos;

    WITH intervalos AS (
        SELECT
            n.numero,
            ROUND(@minSalario + (n.numero - 1) * @tamanhoIntervalo, 0) AS valorMinimo,
            ROUND(@minSalario +  n.numero      * @tamanhoIntervalo, 0) AS valorMaximo
        FROM (
            SELECT TOP (@numIntervalos)
                ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS numero
            FROM sys.objects
        ) n
    )
    SELECT
        i.numero,
        CAST(i.valorMinimo AS INT) AS valorMinimo,
        CAST(i.valorMaximo AS INT) AS valorMaximo,
        COUNT(inst.salary)         AS total
    FROM intervalos i
    LEFT JOIN dbo.instructor inst
        ON inst.salary >= i.valorMinimo
        AND inst.salary <= i.valorMaximo
    GROUP BY i.numero, i.valorMinimo, i.valorMaximo
    ORDER BY i.numero;
END;

-- Teste
EXEC dbo.salaryHistogram 5;
