CREATE DATABASE concurso_meritos;
USE concurso_meritos;

DROP TABLE IF EXISTS hechos_departamento;

CREATE TABLE hechos_departamento (
	id_csv INT,
    cm TEXT,
    departamento VARCHAR(255),
    etapa VARCHAR(10),
    genero VARCHAR(20),
    rango_edad VARCHAR(10), 
    cantidad INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS hechos_nivel;

CREATE TABLE hechos_nivel (
    id_csv INT,
    cm TEXT,
    nivel VARCHAR(50),
    etapa VARCHAR(10),
    genero VARCHAR(20),
    rango_edad VARCHAR(10),
    cantidad INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

LOAD DATA LOCAL INFILE 'C:/Users/johvi/OneDrive/Documentos/Workspace/Data/Analisis_Vacantes_Competitividad_SIMO/data_clean/BD_CNSC_SIMO_departamento_limpio.csv'
INTO TABLE hechos_departamento
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(id_csv, cm, departamento, etapa, genero, rango_edad, cantidad);

LOAD DATA LOCAL INFILE 'C:/Users/johvi/OneDrive/Documentos/Workspace/Data/Analisis_Vacantes_Competitividad_SIMO/data_clean/BD_CNSC_SIMO_nivel_limpio.csv'
INTO TABLE hechos_nivel
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(id_csv, cm, nivel, etapa, genero, rango_edad, cantidad);

-- Dimension etapa
CREATE TABLE dim_etapa(
	id_etapa INT AUTO_INCREMENT PRIMARY KEY,
    etapa VARCHAR(50),
    descripcion VARCHAR(100)
);
    
INSERT INTO dim_etapa (etapa, descripcion) VALUES
('ins', 'Inscritos'),
('vrm', 'Verificación requisitos mínimos'),
('prb', 'Pruebas'),
('van', 'Valoración antecedentes');


-- Dimension genero
CREATE TABLE dim_genero (
	id_genero INT AUTO_INCREMENT PRIMARY KEY,
    genero VARCHAR(20)
);

INSERT INTO dim_genero (genero) VALUES
('h'),('m'),('n');

-- Dimension edad
CREATE TABLE dim_edad (
    id_edad INT AUTO_INCREMENT PRIMARY KEY,
    rango VARCHAR(10),
    descripcion VARCHAR(50)
);

INSERT INTO dim_edad (rango, descripcion) VALUES
('r1','18-24'),
('r2','25-34'),
('r3','35-44'),
('r4','45-54'),
('r5','55-64'),
('r6', '65+'),
('r7', 'No_reporta');

-- Dimension nivel
CREATE TABLE dim_nivel (
    id_nivel INT AUTO_INCREMENT PRIMARY KEY,
    nivel VARCHAR(100)
);

-- Dimension departamento
CREATE TABLE dim_departamento (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    departamento VARCHAR(100),
    pais VARCHAR(10) DEFAULT 'COLOMBIA'
);

INSERT INTO dim_departamento (departamento)
SELECT DISTINCT departamento
FROM hechos_departamento;

INSERT INTO dim_nivel (nivel)
SELECT DISTINCT nivel
FROM hechos_nivel;

-- Hechos departamento modelo
CREATE TABLE hechos_dep_modelo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cm VARCHAR(50),
    id_departamento INT,
    id_etapa INT,
    id_genero INT,
    id_edad INT,
    cantidad INT,
    FOREIGN KEY (id_departamento) REFERENCES dim_departamento(id_departamento),
    FOREIGN KEY (id_etapa) REFERENCES dim_etapa(id_etapa),
    FOREIGN KEY (id_genero) REFERENCES dim_genero(id_genero),
    FOREIGN KEY (id_edad) REFERENCES dim_edad(id_edad)
);

-- Hechos nivel modelo
CREATE TABLE hechos_nivel_modelo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cm VARCHAR(50),
    id_nivel INT,
    id_etapa INT,
    id_genero INT,
    id_edad INT,
    cantidad INT,
    FOREIGN KEY (id_nivel) REFERENCES dim_nivel(id_nivel),
    FOREIGN KEY (id_etapa) REFERENCES dim_etapa(id_etapa),
    FOREIGN KEY (id_genero) REFERENCES dim_genero(id_genero),
    FOREIGN KEY (id_edad) REFERENCES dim_edad(id_edad)
);

-- Insertar datos transformados en modelos
-- Departamento
INSERT INTO hechos_dep_modelo (
    cm, id_departamento, id_etapa, id_genero, id_edad, cantidad
)
SELECT 
    h.cm,
    d.id_departamento,
    e.id_etapa,
    g.id_genero,
    ed.id_edad,
    h.cantidad
FROM hechos_departamento h
JOIN dim_departamento d ON h.departamento = d.departamento
JOIN dim_etapa e ON h.etapa = e.etapa
JOIN dim_genero g ON h.genero = g.genero
JOIN dim_edad ed ON h.rango_edad = ed.rango;
-- Error Code 1406: Data too long 'cm' at row 1

-- Nivel
INSERT INTO hechos_nivel_modelo (
    cm, id_nivel, id_etapa, id_genero, id_edad, cantidad
)
SELECT 
    hn.cm,
    n.id_nivel,
    e.id_etapa,
    g.id_genero,
    ed.id_edad,
    hn.cantidad
FROM hechos_nivel hn
JOIN dim_nivel n ON hn.nivel = n.nivel
JOIN dim_etapa e ON hn.etapa = e.etapa
JOIN dim_genero g ON hn.genero = g.genero
JOIN dim_edad ed ON hn.rango_edad = ed.rango;