DROP DATABASE IF EXISTS auth_db;
CREATE DATABASE auth_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_unicode_ci;
USE auth_db;
CREATE TABLE perfis (
id_perfil TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
nome VARCHAR(30) NOT NULL,
descricao VARCHAR(150) NULL,
CONSTRAINT pk_perfis PRIMARY KEY (id_perfil),
CONSTRAINT uq_perfis_nome UNIQUE (nome)
) ENGINE = InnoDB;
CREATE TABLE usuarios (
id_usuario INT UNSIGNED NOT NULL AUTO_INCREMENT,
id_perfil TINYINT UNSIGNED NOT NULL,
nome VARCHAR(100) NOT NULL,
email VARCHAR(150) NOT NULL,
senha_hash VARCHAR(255) NOT NULL,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
tentativas_falhas TINYINT UNSIGNED NOT NULL DEFAULT 0,
bloqueado_ate DATETIME NULL,
ultimo_login DATETIME NULL,
criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
atualizado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
ON UPDATE CURRENT_TIMESTAMP,
CONSTRAINT pk_usuarios PRIMARY KEY (id_usuario),
CONSTRAINT uq_usuarios_email UNIQUE (email),
CONSTRAINT fk_usuarios_perfis FOREIGN KEY (id_perfil)
REFERENCES perfis (id_perfil)
ON UPDATE CASCADE
ON DELETE RESTRICT,
CONSTRAINT ck_usuarios_tentativas CHECK (tentativas_falhas <= 10)
) ENGINE = InnoDB;
CREATE TABLE historico_login (
id_historico BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
id_usuario INT UNSIGNED NULL,
email_digitado VARCHAR(150) NOT NULL,
sucesso BOOLEAN NOT NULL,
ip_origem VARCHAR(45) NOT NULL,
user_agent VARCHAR(255) NULL,
data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
CONSTRAINT pk_historico_login PRIMARY KEY (id_historico),
CONSTRAINT fk_historico_usuarios FOREIGN KEY (id_usuario)
REFERENCES usuarios (id_usuario)
ON DELETE SET NULL
) ENGINE = InnoDB;
CREATE INDEX idx_historico_usuario_data
ON historico_login (id_usuario, data_hora);
CREATE TABLE tokens_recuperacao (
id_token INT UNSIGNED NOT NULL AUTO_INCREMENT,
id_usuario INT UNSIGNED NOT NULL,
token_hash CHAR(64) NOT NULL,
expira_em DATETIME NOT NULL,
usado BOOLEAN NOT NULL DEFAULT FALSE,
criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
CONSTRAINT pk_tokens PRIMARY KEY (id_token),
CONSTRAINT uq_tokens_hash UNIQUE (token_hash),
CONSTRAINT fk_tokens_usuarios FOREIGN KEY (id_usuario)
REFERENCES usuarios (id_usuario)
ON DELETE CASCADE
) ENGINE = InnoDB;
ALTER TABLE usuarios
ADD COLUMN telefone VARCHAR(20) NULL AFTER email;
-- SauloProductions
-- Erros esperados: 1062, 1452, 3819,1451
-- Testes 
SHOW TABLES;
DESCRIBE usuarios;
SHOW CREATE TABLE usuarios;
INSERT INTO perfis (nome, descricao) VALUES
('admin', 'Acesso total'),
('usuario', 'Acesso comum');
INSERT INTO usuarios (id_perfil, nome, email, senha_hash) VALUES
(1, 'Ana Souza', 'ana@escola.com',
'$2y$10$e0MYzXyjpJS7Pd0RVvHwHeFX4Fh3v0Ztk1v5mU5u3qYp1K1QkG6aC');
INSERT INTO usuarios (id_perfil, nome, email, senha_hash)
VALUES (1, 'Ana Variante', 'ana@escola.com', 'hash_teste');
-- Erro 1062 - (UNIQUE)
INSERT INTO usuarios (id_perfil, nome, email, senha_hash)
VALUES (99, 'Carlinhos', 'carlinhos@escola.com', 'senha_hash');
-- Erro 1452 (FOREIGN KEY)
SELECT id_usuario, nome, senha_hash, ativo, bloqueado_ate
FROM usuarios
WHERE email = 'ana@escola.com';
UPDATE usuarios
SET tentativas_falhas = 15
WHERE email = 'ana@escola.com';
-- Erro 3819 (CHECK)
DELETE FROM perfis
WHERE nome = 'admin';
-- Erro 1451 (RESTRICT)
