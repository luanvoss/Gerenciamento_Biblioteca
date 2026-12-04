DROP DATABASE IF EXISTS gerenciamento_biblioteca;

CREATE DATABASE gerenciamento_biblioteca;

USE gerenciamento_biblioteca;

CREATE TABLE autores (
    Id_Autores INT AUTO_INCREMENT PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL,
    Nacionalidade VARCHAR(100),
    Data_Nascimento DATE
);

INSERT INTO autores (Nome, Nacionalidade, Data_Nascimento)
VALUES
('Machado de Assis', 'Brasileiro', '1839-06-21'),
('J. K. Rowling', 'Britânica', '1965-07-31'),
('J. R. R. Tolkien', 'Britânico', '1892-01-03');

CREATE TABLE livros (
    Id_Livro INT AUTO_INCREMENT PRIMARY KEY,
    Titulo VARCHAR(150) NOT NULL,
    Isbn VARCHAR(20) UNIQUE,
    Ano_Publicacao INT,
    Numero_Paginas INT,
    Sinopse TEXT,
    Id_Autores INT,

    CONSTRAINT fk_livros_autores
        FOREIGN KEY (Id_Autores)
        REFERENCES autores(Id_Autores)
        ON DELETE CASCADE
);

INSERT INTO livros 
(Titulo, Isbn, Ano_Publicacao, Numero_Paginas, Sinopse, Id_Autores)
VALUES
(
    'Dom Casmurro',
    '9788535902778',
    1899,
    256,
    'Romance de Machado de Assis que narra a história de Bentinho e Capitu.',
    1
),

(
    'O Hobbit',
    '9788595084742',
    1937,
    310,
    'A aventura de Bilbo Bolseiro em uma jornada pela Terra-média.',
    3
),

(
    'Harry Potter e a Pedra Filosofal',
    '9788532530783',
    1997,
    264,
    'A história de Harry Potter, um jovem que descobre ser um bruxo e começa seus estudos em Hogwarts.',
    2
);

CREATE TABLE genero (
    Id_Genero INT AUTO_INCREMENT PRIMARY KEY,
    Genero VARCHAR(80) NOT NULL
);

INSERT INTO genero (Genero)
VALUES
('Romance'),
('Fantasia'),
('Ficção');

CREATE TABLE usuarios (
    Id_Usuario INT AUTO_INCREMENT PRIMARY KEY,
    Nome_Completo VARCHAR(150) NOT NULL,
    CPF VARBINARY(32) NOT NULL,
    cpf_iv BINARY(12) NOT NULL,
    cpf_tag BINARY(16) NOT NULL,
    Email VARCHAR(150) NOT NULL,
    Telefone VARCHAR(20) NOT NULL,
    Data_Nascimento DATE,
    senha_hash BINARY(64) NOT NULL,
    senha_salt BINARY(16) NOT NULL
);

INSERT INTO usuarios 
(Nome_Completo, CPF, Email, Telefone, Data_Nascimento)
VALUES
('Carlos Eduardo Silva', '123.456.789-01', 'carlos.silva@email.com', '47999991111', '1995-04-15'),

('Mariana Oliveira Santos', '234.567.890-12', 'mariana.santos@email.com', '47988882222', '1998-09-22'),

('Lucas Henrique Souza', '345.678.901-23', 'lucas.souza@email.com', '47977773333', '1992-12-10');

CREATE TABLE emprestimos (
    Id_Emprestimo INT AUTO_INCREMENT PRIMARY KEY,
    Data_Emprestimo DATE,
    Data_Devolucao DATE,
    Id_Usuario INT,
    Id_Livro INT,
    Status ENUM('ativo', 'atrasado', 'pendente') DEFAULT 'pendente'
);

INSERT INTO emprestimos
(Data_Emprestimo, Data_Devolucao, Id_Usuario, Id_Livro, Status)
VALUES
('2026-09-20', '2026-10-04', 1, 1, 'atrasado'),
('2026-09-22', '2026-10-06', 2, 2, 'atrasado'),
('2026-09-25', '2026-10-09', 3, 3, 'atrasado');

CREATE TABLE autores_has_livros (
    Id_Autores INT,
    Id_Livro INT
);

INSERT INTO autores_has_livros (Id_Autores, Id_Livro)
VALUES
(1, 1),
(2, 2),
(3, 3);

CREATE TABLE livros_has_generos (
    Id_Genero INT,
    Id_Livro INT
);

INSERT INTO livros_has_generos (Id_Genero, Id_Livro)
VALUES
(1, 1),
(2, 2),
(3, 3);

ALTER TABLE usuarios
ADD COLUMN Tipo_Usuario ENUM('admin', 'usuario')
DEFAULT 'usuario';

UPDATE usuarios
SET Tipo_Usuario = 'admin'
WHERE Id_Usuario = (
    SELECT Id_Usuario
    FROM (
        SELECT Id_Usuario
        FROM usuarios
        WHERE Email = 'admin@biblioteca.com'
    ) AS usuario
);


//
{
   "Nome_Completo": "Administrador Biblioteca",
    "CPF": "12345678900",
    "Email": "admin@biblioteca.com",
    "Telefone": "47999999999",
    "Data_Nascimento": "1995-05-15",
    "senha": "Senha123"
}