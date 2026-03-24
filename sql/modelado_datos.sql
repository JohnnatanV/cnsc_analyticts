CREATE INDEX idx_departamento ON hechos_departamento(departamento);
CREATE INDEX idx_etapa_dpt ON hechos_departamento(etapa);

CREATE INDEX idx_nivel ON hechos_nivel(nivel);
CREATE INDEX idx_etapa_nvl ON hechos_nivel(etapa);

-- Total personas por departamento y nivel
SELECT
d.cm,
d.departamento,
n.nivel,
d.total_dep total_departamento,
n.total_niv total_nivel
FROM (
	-- Sumamos primero por nivel y convocatoria
    SELECT cm, nivel, SUM(cantidad) AS total_niv
    FROM hechos_nivel
    GROUP BY cm, nivel
) n
JOIN (
	-- Sumamos primero por departamento y convocatoria
	SELECT cm, departamento, SUM(cantidad) AS total_dep
    FROM hechos_departamento
    GROUP BY cm, departamento
) d 
ON d.cm = n.cm;

-- Inscritos por departamento
SELECT
departamento,
SUM(cantidad) inscritos
FROM hechos_departamento
WHERE etapa = 'ins'
GROUP BY departamento
ORDER BY inscritos DESC;

-- Inscritos por nivel separado por genero
SELECT
nivel,
genero,
SUM(cantidad) inscritos
FROM hechos_nivel
WHERE etapa = 'ins'
GROUP BY nivel, genero
ORDER BY inscritos DESC;

-- SELECT * FROM hechos_departamento;
-- SELECT * FROM hechos_nivel;

-- Analisis geografico (departamentos)
SELECT
d.departamento,
sum(h.cantidad) total
FROM hechos_dep_modelo h
JOIN dim_departamento d ON h.id_departamento = d.id_departamento
JOIN dim_etapa e ON h.id_etapa = e.id_etapa
WHERE e.etapa = 'ins'
GROUP BY d.departamento;

-- Analisis por nivel
SELECT
n.nivel,
sum(h.cantidad) total
from hechos_nivel_modelo h
JOIN dim_nivel n on h.id_nivel = n.id_nivel
GROUP BY n.nivel;