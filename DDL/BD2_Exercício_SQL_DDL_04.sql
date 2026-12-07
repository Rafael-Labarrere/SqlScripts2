/*
BD2 - 2o Bim -Atividade de SQL - Exercícios de DDL - Tabelas do Projeto Pedido - Parte 4
Queries implementadas na linguagem SQL aplicadas no SGBDR Oracle, apoiadas no
SqlDeveloper. Utilizar o MER Físico e BD Pedido disponibilizado para treinamento da disciplina
de Banco de Dados.
*/

-- 1) Juntar as tabelas FONE_CLIENTE e FONE_VENDEDOR em uma única tabela,
-- relacionando-a com CLIENTE e VENDEDOR. Criar as regras de integridade básica
-- necessárias para garantir a qualidade dos dados. A nova tabela se chamará FONE,
-- com as colunas CODIGO_CLI, MATRICULA_VEN, NUMERO. Quando a coluna
-- CODIGO_CLI estiver preenchida a MATRICULA_VEN estará vazia e vice-versa.

CREATE TABLE FONE (
    NUMERO VARCHAR2(14) NOT NULL,
    MATRICULA_VEN NUMBER NULL,
    CODIGO_CLI NUMBER NULL,
    
    -- FKS REFERENCIAS
    CONSTRAINT FK_FONE_CLI FOREIGN KEY (CODIGO_CLI) REFERENCES CLIENTE(CODIGO),
    CONSTRAINT FK_FONE_VEN FOREIGN KEY (MATRICULA_VEN) REFERENCES VENDEDOR(MATRICULA), 
    
    -- VERIFICAR SE QUANDO UM FONE ESTIVER PREENCHIDO O OUTRO ESTARÁ VAZIO
    CONSTRAINT CHECK_FONES CHECK ( (CODIGO_CLI IS NOT NULL AND MATRICULA_VEN IS NULL) OR (CODIGO_CLI IS NULL AND MATRICULA_VEN IS NOT NULL) )
);

-- 2) Faça uma query única (consulta com inserção) para a carga dos dados que estão nas
-- tabelas FONE_CLIENTE e FONE_VENDEDOR na tabela criada FONE.

INSERT INTO FONE (CODIGO_CLI, MATRICULA_VEN, NUMERO)
SELECT CODIGO_CLI, NULL, NUMERO
FROM FONE_CLIENTE;

INSERT INTO FONE (CODIGO_CLI, MATRICULA_VEN, NUMERO)
SELECT NULL, MATRICULA_VEN, NUMERO
FROM FONE_VENDEDOR;

-- 3) Após a carga inicial dos dados da tabela FONE, a mesma será mantida por intermédio
-- das inserções, alterações e exclusões realizadas nas tabelas originais,
-- FONE_CLIENTE e FONE_VENDEDOR. Crie os objetos de banco de dados para esta
-- manutenção (sequencias, triggers, function, etc).

CREATE OR REPLACE TRIGGER TRG_FONE_CLIENTE_REPLICA
AFTER INSERT OR UPDATE OR DELETE ON FONE_CLIENTE
FOR EACH ROW BEGIN
    IF INSERTING THEN
        INSERT INTO FONE (NUMERO, MATRICULA_VEN, CODIGO_CLI) VALUES(
            :NEW.NUMERO, NULL, :NEW.CODIGO_CLI
        );
        
    ELSIF UPDATING THEN
        UPDATE FONE SET NUMERO = :NEW.NUMERO, CODIGO_CLI = :NEW.CODIGO_CLI
        WHERE NUMERO = :OLD.NUMERO AND CODIGO_CLI = :OLD.CODIGO_CLI; 
    
    ELSIF DELETING THEN
        DELETE FROM FONE
        WHERE NUMERO = :OLD.NUMERO AND CODIGO_CLI = :OLD.CODIGO_CLI;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_FONE_VENDEDOR_REPLICA
AFTER INSERT OR UPDATE OR DELETE ON FONE_VENDEDOR
FOR EACH ROW BEGIN
    IF INSERTING THEN 
        INSERT INTO FONE (NUMERO, MATRICULA_VEN, CODIGO_CLI) VALUES(
            :NEW.NUMERO, :NEW.MATRICULA_VEN, NULL);
    
    ELSIF UPDATING THEN
        UPDATE FONE SET NUMERO = :NEW.NUMERO, MATRICULA_VEN = :NEW.MATRICULA_VEN
        WHERE NUMERO = :OLD.NUMERO AND MATRICULA_VEN = :OLD.MATRICULA_VEN;
        
    ELSIF DELETING THEN 
        DELETE FROM FONE WHERE 
            NUMERO = :OLD.NUMERO AND MATRICULA_VEN = :OLD.MATRICULA_VEN;
    END IF;
END;
/
    





