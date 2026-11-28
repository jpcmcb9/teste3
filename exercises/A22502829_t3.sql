/*José Boieiro, 22502829, N01EINF01, 10:00, Alunos em Estágio*/
USE ULHT_DB26;


GO
CREATE SCHEMA a22502829;

--1
GO
CREATE TABLE a22502829.alunos (
    aluno_id INT            NOT NULL,
    nome     NVARCHAR (200) NOT NULL
);

CREATE TABLE a22502829.estagios (
    estagio_id   INT            NOT NULL,
    aluno_id     INT            NOT NULL,
    nome_empresa NVARCHAR (200) NOT NULL,
    funcao NVARCHAR (200) NOT NULL,
    data_inicio  DATE           NOT NULL
);

ALTER TABLE a22502829.alunos
ADD CONSTRAINT PK_alunos PRIMARY KEY (aluno_id);

ALTER TABLE a22502829.estagios
ADD CONSTRAINT PK_estagios PRIMARY KEY (estagio_id);

/* ALTER TABLE a12345.estagios
ADD CONSTRAINT CK_estagios_aluno_id
CHECK (); */

--1.1
SELECT TABLE_SCHEMA, TABLE_NAME, TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'a22502829'
ORDER BY TABLE_NAME;

-- Verificar COLUMNS de cada tabela.
SELECT TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME, DATA_TYPE,
       CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'a22502829'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

--2.
INSERT INTO a22502829.alunos (aluno_id, nome)
VALUES (1, N'Manel'),
       (2, N'Alberta'),
       (3, N'Ana');

INSERT INTO a22502829.estagios (estagio_id, aluno_id, nome_empresa, funcao, data_inicio)
VALUES (1, 1, N'McDonald',  'Cozinheiro', '2025-01-01'),
       (2, 2, N'BurgerKing', 'Cozinheiro', '2025-01-01'),
       (3, 2, N'AquaIsLife', 'Provador', '2026-01-01');

--2.1
SELECT * FROM a22502829.alunos ORDER BY nome;
SELECT * FROM a22502829.estagios ORDER BY nome_empresa;

--2.2
SELECT e.nome_empresa, e.funcao, a.nome 
FROM a22502829.estagios AS e
INNER JOIN a22502829.alunos AS a ON a.aluno_id = e.aluno_id;

--2.3
SELECT  e.nome_empresa, e.funcao, a.nome
FROM a22502829.estagios AS e
LEFT JOIN a22502829.alunos AS a ON a.aluno_id = e.aluno_id;

--3 
ALTER TABLE a22502829.estagios
ADD data_fim DATE NULL;
GO

ALTER TABLE a22502829.estagios ADD CONSTRAINT CK_diferenca_1_mes
CHECK (data_fim >= DATEADD(MONTH, 1, data_inicio));

UPDATE a22502829.estagios SET data_fim = '2026-02-13' WHere estagio_id = 3

--3.1
SELECT * FROM a22502829.estagios ORDER BY nome_empresa;

--3.2
SELECT * FROM a22502829.estagios WHERE (NOT(data_fim is null));

--4
SELECT a.aluno_id, a.nome, COUNT(e.estagio_id) AS estagios
FROM a22502829.alunos AS a
LEFT JOIN a22502829.estagios AS e ON e.aluno_id = a.aluno_id
WHERE a.aluno_id = '1'
GROUP BY a.aluno_id, a.nome;

UPDATE a22502829.alunos
SET aluno_id = 5
WHERE aluno_id = 1;

--4.1
SELECT a.aluno_id, a.nome, COUNT(e.estagio_id) AS estagios
FROM a22502829.alunos AS a
LEFT JOIN a22502829.estagios AS e ON e.aluno_id = a.aluno_id
WHERE a.aluno_id = '5'
GROUP BY a.aluno_id, a.nome;
GO

--5
CREATE OR ALTER PROCEDURE a22502829.usp_ApagarEstagio
    @estagio_id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM a22502829.estagios WITH (UPDLOCK, HOLDLOCK)
                       WHERE estagio_id = @estagio_id)
            THROW 50001, N'O estágio indicado não existe.', 1;

        DELETE FROM a22502829.estagios WHERE estagio_id = @estagio_id;

        COMMIT TRANSACTION;
        PRINT 'O estágio foi removido com sucesso.';
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

        IF ERROR_NUMBER() = 50001
            PRINT N'Aviso: não existe nenhum estágio com o id fornecido. Nada foi apagado.';
        ELSE
            PRINT N'Erro: não foi possível remover o estágio indicado. Nada foi apagado. Motivo: ' + ERROR_MESSAGE();
        RETURN 1;
    END CATCH;
END;
GO

EXEC a22502829.usp_ApagarEstagio @estagio_id = 1;


--7
SELECT 'alunos' AS tabela, COUNT(*) AS registos FROM a22502829.alunos
UNION ALL
SELECT 'estagios', COUNT(*) FROM a22502829.estagios

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC sys.sp_executesql
        N'DELETE FROM a22502829.estagios; DELETE FROM a22502829.alunos;';

    COMMIT TRANSACTION;
    PRINT N'Todos os dados foram apagados.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
        PRINT N'Erro: existem registos dependentes. Nenhum dado foi apagado.';
    ELSE
        PRINT N'Erro: não foi possível apagar os dados. Nenhum dado foi apagado. Motivo: '
            + ERROR_MESSAGE();
END CATCH;

--7.1

SELECT 'alunos' AS tabela, COUNT(*) AS registos FROM a22502829.alunos
UNION ALL
SELECT 'estagios', COUNT(*) FROM a22502829.estagios
GO



--8
SELECT name, type_desc
FROM sys.objects
WHERE schema_id = SCHEMA_ID('a22502829')
ORDER BY type_desc, name;

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC sys.sp_executesql
        N'DROP PROCEDURE IF EXISTS a22502829.usp_ApagarEstagio;
        DROP TABLE IF EXISTS a22502829.alunos, a22502829.estagios;
        DROP SCHEMA IF EXISTS a22502829;';

    COMMIT TRANSACTION;
    PRINT N'As tabelas e o schema a22502829 foram removidos.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 3729
        PRINT N'Erro: o schema a22502829 ainda contém objetos. Nada foi removido.';
    ELSE
        PRINT N'Erro: não foi possível remover o schema. Nada foi removido. Motivo: '
            + ERROR_MESSAGE();
END CATCH;

-- Verificar que o schema e as tabelas já não existem.
SELECT SCHEMA_NAME
FROM INFORMATION_SCHEMA.SCHEMATA
WHERE SCHEMA_NAME = 'a22502829';

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'a22502829';
GO