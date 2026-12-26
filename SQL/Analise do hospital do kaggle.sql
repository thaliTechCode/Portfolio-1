USE meu_banco_de_dados;


SELECT *
FROM patients;
-- checkingn who has pending status and how much, since when. 
SELECT p.first_name, p.last_name,b.payment_method, b.payment_status, b.bill_date,b.amount, p.email,p.contact_number,p.address,p.insurance_number, p.insurance_provider
FROM billing as b LEFT JOIN patients as p
on b.patient_id = p.patient_id
WHERE payment_status = "Pending"
ORDER BY b.bill_date ASC;


-- checa se tem duplicatas nas cobranças.
WITH cobrancas_numeradas AS (SELECT p.patient_id,b.bill_id,b.bill_date,b.amount,b.payment_status,b.payment_method,
ROW_NUMBER() OVER(PARTITION BY p.patient_id, b.bill_date, b.amount ORDER BY b.bill_id ASC) AS rn
    FROM billing AS b
    LEFT JOIN patients AS p
        ON b.patient_id = p.patient_id)
        
SELECT *
FROM cobrancas_numeradas
WHERE rn > 1;


-- checar quais convenios tem mais contas pagas e quais estão no aguardo do pagamento, e quais falham mais

SELECT 
    p.insurance_provider,
    COUNT(b.bill_id) AS qtd_cobrancas,
    FORMAT(SUM(CASE WHEN b.payment_status = 'Paid' THEN b.amount ELSE 0 END),2) AS total_pago,
    FORMAT(SUM(CASE WHEN b.payment_status IN ('Pending', 'Failed') THEN b.amount ELSE 0 END),2) AS total_nao_pago
FROM billing AS b
INNER JOIN patients AS p
    ON b.patient_id = p.patient_id
WHERE b.payment_method = 'Insurance'
GROUP BY p.insurance_provider
ORDER BY total_pago DESC;

-- gera um relatório financeiro consolidado por origem de pagamento 

SELECT CASE WHEN b.payment_method = 'Insurance'
	THEN COALESCE(NULLIF(p.insurance_provider, ''), 'Convênio não informado')
	ELSE b.payment_method END AS origem_pagamento,
    COUNT(b.bill_id) AS qtd_cobrancas, FORMAT(SUM(CASE WHEN b.payment_status = 'Paid' THEN b.amount ELSE 0 END), 2) AS total_pago,
    FORMAT(SUM(CASE WHEN b.payment_status IN ('Pending', 'Failed') THEN b.amount ELSE 0 END), 2) AS total_nao_pago
FROM billing AS b INNER JOIN patients AS p
    ON b.patient_id = p.patient_id
GROUP BY CASE WHEN b.payment_method = 'Insurance'
	THEN COALESCE(NULLIF(p.insurance_provider, ''), 'Convênio não informado')
	ELSE b.payment_method
    END
ORDER BY SUM(CASE WHEN b.payment_status = 'Paid' THEN b.amount ELSE 0 END) DESC;

-- qual tratamento eles fazem
WITH top_10_pacientes AS (SELECT p.patient_id, p.first_name, p.last_name, ROUND(SUM(b.amount), 2) AS total_gasto,
	DENSE_RANK() OVER (ORDER BY SUM(b.amount) DESC) AS ranking
    FROM billing AS b INNER JOIN patients AS p
	ON b.patient_id = p.patient_id
    WHERE b.payment_status = 'Paid'
    GROUP BY p.patient_id, p.first_name, p.last_name
    ORDER BY total_gasto DESC
    LIMIT 10)
    
SELECT tp.ranking,tp.patient_id, CONCAT(tp.first_name, ' ', tp.last_name) AS paciente,t.treatment_type, COUNT(t.treatment_id) AS qtd_vezes,
    ROUND(SUM(b.amount), 2) AS gasto_no_tratamento, tp.total_gasto AS total_geral_paciente
FROM top_10_pacientes AS tp INNER JOIN billing AS b
    ON tp.patient_id = b.patient_id INNER JOIN treatments AS t
    ON b.treatment_id = t.treatment_id
WHERE b.payment_status = 'Paid'
GROUP BY tp.ranking, tp.patient_id, tp.first_name, tp.last_name, tp.total_gasto, t.treatment_type
ORDER BY  tp.ranking, gasto_no_tratamento DESC;

-- qual médico é responsavel por quem

select appointment_date
from appointments
order by appointment_date desc;

WITH top_10_pacientes AS (SELECT p.patient_id, p.first_name, p.last_name, ROUND(SUM(b.amount), 2) AS total_gasto,
		DENSE_RANK() OVER (ORDER BY SUM(b.amount) DESC) AS ranking
    FROM billing AS b INNER JOIN patients AS p
        ON b.patient_id = p.patient_id
    WHERE b.payment_status = 'Paid'
    GROUP BY p.patient_id, p.first_name, p.last_name
    ORDER BY total_gasto DESC
    LIMIT 10)
SELECT tp.ranking,tp.patient_id,CONCAT(tp.first_name, ' ', tp.last_name) AS paciente,t.treatment_type,CONCAT(d.first_name, ' ', d.last_name) AS medico,
    d.specialization AS especialidade,COUNT(t.treatment_id) AS qtd_vezes,ROUND(SUM(b.amount), 2) AS gasto_no_tratamento,tp.total_gasto AS total_geral_paciente
FROM top_10_pacientes AS tp INNER JOIN billing AS b
    ON tp.patient_id = b.patient_id INNER JOIN treatments AS t
    ON b.treatment_id = t.treatment_id INNER JOIN appointments AS a
    ON t.appointment_id = a.appointment_id INNER JOIN doctors AS d
    ON a.doctor_id = d.doctor_id
WHERE b.payment_status = 'Paid'
GROUP BY tp.ranking,tp.patient_id,tp.first_name,tp.last_name,tp.total_gasto,t.treatment_type,d.first_name,d.last_name,d.specialization
ORDER BY tp.ranking, gasto_no_tratamento DESC;

-- checar quais sao os top 10 clientes gastam mais e qual o valor medio de receita

WITH receita_por_paciente AS (SELECT p.patient_id, p.first_name, p.last_name, ROUND(SUM(b.amount), 2) AS total_gasto,ROUND(AVG(b.amount), 2) AS ticket_medio
                                 FROM billing AS b
                                 INNER JOIN patients AS p
                                 ON b.patient_id = p.patient_id
                                 WHERE b.payment_status = 'Paid' 
                                 GROUP BY p.patient_id, p.first_name, p.last_name)

SELECT *, DENSE_RANK() OVER (ORDER BY total_gasto DESC) AS ranking
FROM receita_por_paciente
FROM receita_por_paciente
LIMIT 10;



WITH inadimplencia_por_paciente AS (SELECT p.patient_id, p.first_name, p.last_name, ROUND(SUM(b.amount), 2) AS total_em_aberto,
ROUND(AVG(b.amount), 2) AS ticket_medio_pendente,COUNT(b.bill_id) AS qtd_cobrancas,GROUP_CONCAT(DISTINCT t.treatment_type ORDER BY t.treatment_type SEPARATOR ', ') AS tratamentos,
	GROUP_CONCAT(DISTINCT b.payment_status ORDER BY b.payment_status SEPARATOR ', ') AS status_pagamento
    FROM billing AS bINNER JOIN patients AS p
        ON b.patient_id = p.patient_idINNER JOIN treatments AS t
        ON b.treatment_id = t.treatment_id
    WHERE b.payment_status IN ('Failed', 'Pending')
    GROUP BY p.patient_id, p.first_name, p.last_name)
SELECT *, DENSE_RANK() OVER (ORDER BY total_em_aberto DESC) AS ranking
FROM inadimplencia_por_paciente;

-- Qual foi o faturamento total mês a mês e qual a variação percentual em relação ao mês anterior?

WITH faturamento_mensal AS (SELECT DATE_FORMAT(bill_date, '%Y-%m') AS ano_mes, SUM(amount) AS total_mes
                            FROM billing
                            WHERE payment_status = 'Paid' 
                            GROUP BY DATE_FORMAT(bill_date, '%Y-%m'))

SELECT ano_mes, FORMAT(total_mes, 2, 'pt_BR') AS faturamento_atual, FORMAT(LAG(total_mes) OVER (ORDER BY ano_mes), 2, 'pt_BR') AS faturamento_mes_anterior, 
ROUND(((total_mes - LAG(total_mes) OVER (ORDER BY ano_mes))  / LAG(total_mes) OVER (ORDER BY ano_mes)) * 100, 2) AS variacao_percentual
FROM faturamento_mensal
ORDER BY ano_mes;

-- qual medico tem mais pacientes que nao pagam

SELECT d.doctor_id,d.first_name,d.last_name,d.specialization,COUNT(DISTINCT b.patient_id) AS pacientes_inadimplentes,COUNT(b.bill_id) AS total_cobrancas_nao_pagas,
    ROUND(SUM(b.amount), 2) AS valor_total_em_aberto
FROM billing AS b INNER JOIN treatments AS t
	ON b.treatment_id = t.treatment_id INNER JOIN appointments AS a
    ON t.appointment_id = a.appointment_id INNER JOIN doctors AS d
    ON a.doctor_id = d.doctor_id
WHERE 
    b.payment_status IN ('Failed', 'Not-Paid') -- confira a grafia exata abaixo
GROUP BY d.doctor_id,d.first_name,d.last_name,d.specialization
ORDER BY pacientes_inadimplentes DESC,valor_total_em_aberto DESC;

-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Produtividade Médica: Quais são os médicos e especialidades com o maior número de consultas realizadas e qual o valor médio gerado por atendimento de cada especialidade?

SELECT d.first_name, d.last_name,d.specialization,COUNT(a.appointment_id) AS total_consultas
FROM appointments AS a
INNER JOIN doctors AS d
    ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization
ORDER BY total_consultas DESC;


SELECT d.specialization,COUNT(b.bill_id) AS total_atendimentos,ROUND(AVG(b.amount), 2) AS valor_medio_atendimento
FROM billing AS b
INNER JOIN treatments AS t
    ON b.treatment_id = t.treatment_id
INNER JOIN appointments AS a
    ON t.appointment_id = a.appointment_id
INNER JOIN doctors AS d
    ON a.doctor_id = d.doctor_id
GROUP BY d.specialization
ORDER BY valor_medio_atendimento DESC;

-- Taxa de Absenteísmo (No-Show): Qual o percentual de consultas canceladas ou em que o paciente faltou por dia da semana ou especialidade?
SELECT DAYNAME(appointment_date) AS dia_semana,COUNT(*) AS total_consultas,SUM(CASE WHEN status IN ('Cancelled', 'No-Show') THEN 1 ELSE 0 END) AS total_absenteismo,
CONCAT(ROUND(SUM(CASE WHEN status IN ('Cancelled', 'No-Show') THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2), '%') AS pct_absenteismo
FROM appointments
GROUP BY DAYOFWEEK(appointment_date), DAYNAME(appointment_date)
ORDER BY DAYOFWEEK(appointment_date);

-- Tratamentos Mais Frequentes e Lucrativos: Quais são os 5 tipos de tratamento (treatment_type) mais realizados e qual deles traz o maior retorno financeiro?

SELECT t.treatment_type,COUNT(t.treatment_id) AS total_realizados,ROUND(SUM(b.amount), 2) AS retorno_financeiro_total,ROUND(AVG(b.amount), 2) AS ticket_medio
FROM treatments AS t 
LEFT JOIN billing AS b
    ON t.treatment_id = b.treatment_id
GROUP BY t.treatment_type
ORDER BY total_realizados DESC, retorno_financeiro_total DESC
LIMIT 5;

-- caso queira separa pagamentos feitos de nao feitos
SELECT t.treatment_type,COUNT(t.treatment_id) AS total_realizados,ROUND(SUM(CASE WHEN b.payment_status = 'Paid' THEN b.amount ELSE 0 END), 2) AS retorno_pago,
	ROUND(SUM(CASE WHEN b.payment_status IN ('Pending', 'Failed') THEN b.amount ELSE 0 END), 2) AS retorno_nao_pago,ROUND(AVG(CASE WHEN b.payment_status = 'Paid' THEN b.amount END), 2) AS ticket_medio_pago
FROM treatments AS t
LEFT JOIN billing AS b
    ON t.treatment_id = b.treatment_id
GROUP BYt.treatment_type
ORDER BYtotal_realizados DESC, retorno_pago DESC
LIMIT 5;

-- Perguntas de Qualidade e Integridade de Dados (Foco em Banco de Dados) --------------------------------------------------------------------------------------------------------------------------------------------------
-- Registros Órfãos: Existem cobranças na tabela billing cujo patient_id não existe na tabela patients (ou tratamentos sem consulta vinculada)?

SELECT (SELECT COUNT(*) 
		FROM billing b 
		LEFT JOIN patients p ON b.patient_id = p.patient_id 
		WHERE p.patient_id IS NULL) AS cobrancas_sem_paciente,

		(SELECT COUNT(*) 
		FROM treatments t 
		LEFT JOIN appointments a ON t.appointment_id = a.appointment_id 
		WHERE a.appointment_id IS NULL) AS tratamentos_sem_consulta;

 -- Inconsistência Temporal: Existem cobranças (bill_date) emitidas com data anterior à data de cadastro do paciente (registration_date) ou antes da data da consulta?

 SELECT b.bill_id,b.patient_id,p.registration_date,a.appointment_date,b.bill_date,b.amount,
    CASE WHEN b.bill_date < p.registration_date AND b.bill_date < a.appointment_date 
            THEN 'Anterior ao cadastro E à consulta'
        WHEN b.bill_date < p.registration_date 
            THEN 'Anterior ao cadastro do paciente'
        WHEN b.bill_date < a.appointment_date 
            THEN 'Anterior à data da consulta'
    END AS tipo_inconsistencia
FROM billing AS b
LEFT JOIN patients AS p
    ON b.patient_id = p.patient_id
LEFT JOIN treatments AS t
    ON b.treatment_id = t.treatment_id
LEFT JOIN appointments AS a
    ON t.appointment_id = a.appointment_id
WHERE b.bill_date < p.registration_date OR b.bill_date < a.appointment_date
ORDER BY b.bill_date;

-- Dados Sensíveis Incompletos: Quantos pacientes ativos possuem cobranças pendentes, mas estão sem email ou contact_number cadastrado para cobrança?

SELECT COUNT(DISTINCT p.patient_id) AS pacientes_sem_contato
FROM patients AS p
INNER JOIN billing AS b
    ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Pending'
    AND (p.email IS NULL OR TRIM(p.email) = '' OR p.contact_number IS NULL OR TRIM(p.contact_number) = '');

-- Se a diretoria roda todos os dias o filtro WHERE payment_status = 'Pending' AND bill_date >= '2026-01-01', como criar um índice composto para acelerar essa busca e provar o ganho usando EXPLAIN?

EXPLAIN
SELECT * 
FROM billing
WHERE payment_status = 'Pending' 
  AND bill_date >= '2026-01-01';