# 🏥 Análise de Dados Hospitalares: Financeiro, Operação e Inadimplência

Projeto de análise de dados de ponta a ponta desenvolvido com uma base de dados fictícia de gestão hospitalar (obtida no **Kaggle**). O objetivo é transformar registros operacionais e financeiros em insights acionáveis sobre faturamento, produtividade médica, absenteísmo e inadimplência.

---

## 🎯 Objetivo de Negócio

Responder às principais perguntas de gestão de um hospital:
- Qual é o faturamento pago vs. o valor em aberto (inadimplência)?
- Quais tipos de tratamento geram maior retorno financeiro?
- Quais dias da semana concentram as maiores taxas de absenteísmo?
- Quais convênios e médicos apresentam maior volume de valores não pagos?
- Quem são os pacientes que mais gastam (Top 10) e quais tratamentos eles realizam?

---

## 🛠️ Ferramentas e Tecnologias

- **Banco de Dados & SQL:** MySQL (CTEs, Window Functions com `DENSE_RANK()`, `INNER JOIN`, `GROUP BY`, criação de índices compostos para otimização com `EXPLAIN`).
- **Visualização de Dados:** Power BI Desktop (DAX, cartões de KPI, tooltips personalizados, filtros *Top N* e eixo secundário).
- **Modelagem:** 5 tabelas relacionais (`patients`, `appointments`, `treatments`, `doctors` e `billing`).

---

## 📊 Dashboard Interativo (Power BI)

### 1. Visão Geral (Financeiro & Operação)
Apresenta os principais KPIs do hospital: **$173.42 Mil** em retorno financeiro no ano, **$377.82 Mil** em valores a cobrar, **ticket médio pago de $867.12**, **200 consultas** e **51.50%** de taxa geral de absenteísmo[cite: 8].

![Visão Geral]("images/VisãoGeral.png")

### 2. Pacientes & Inadimplência
Aprofunda o perfil dos **Top 10 pacientes que mais gastam** (e os tratamentos que realizam), além de mapear os **48 pacientes inadimplentes** e os médicos com maior concentração de pendências[cite: 5, 6].

![Pacientes & Inadimplência]("images/Pacientes&Inadimplencia.png")

---

## 💡 Principais Insights

- **Retorno por Tratamento:** *X-Ray* e *MRI* lideram a geração de receita entre os procedimentos realizados[cite: 8].
- **Absenteísmo:** O hospital apresenta uma taxa geral de **51.50%** de faltas/cancelamentos, com destaque de volume às terças e quartas-feiras e pico percentual no domingo[cite: 7, 8].
- **Inadimplência:** Os valores em aberto (**$377.82 Mil**) superam o valor efetivamente pago no período, indicando necessidade de ação na cobrança de convênios e acompanhamento dos pacientes com maior saldo pendente[cite: 8].
- **Convênios:** O *MedCare Plus* concentra tanto o maior volume pago quanto o maior saldo não pago[cite: 8].

---

## 📂 Estrutura do Repositório

- `/sql` — Scripts com as consultas analíticas, criação de índices e análises de performance (`EXPLAIN`).
- `/power-bi` — Arquivo `.pbix` do dashboard finalizado.
- `/images` — Capturas de tela das páginas do relatório.

---

## 🚀 Próximos Passos

- Adicionar análise temporal mês a mês (sazonalidade de consultas e receitas).
- Implementar metas financeiras e operacionais nos cartões de KPI.
