-- Aktuelle Mitarbeiterzahl (Headcount) pro Abteilung zur Überwachung der Unternehmensgröße und Kapazitätsplanung.
SELECT 
    department, 
    COUNT(employee_id) AS headcount 
FROM employees 
WHERE status = 'active' 
GROUP BY department 
ORDER BY headcount DESC;

-- Gesamte Lohnkosten (Total Payroll) pro Abteilung für das Budget-Controlling.
SELECT 
    e.department, 
    SUM(s.base_salary + COALESCE(s.bonus, 0)) AS total_payroll 
FROM salaries s 
JOIN employees e ON s.employee_id = e.employee_id 
WHERE e.status = 'active' 
GROUP BY e.department;

-- Durchschnittsgehalt pro Abteilung und Positionsebene zur Überprüfung der internen Gehaltsstruktur.
SELECT 
    department, 
    job_level, 
    AVG(base_salary) AS avg_salary 
FROM employees 
WHERE status = 'active' 
GROUP BY department, job_level;

-- Gender Pay Gap Analyse: Gegenüberstellung der Durchschnittsgehälter zwischen Geschlechtern auf gleicher Positionsebene.
SELECT 
    job_level, 
    gender, 
    AVG(base_salary) AS avg_salary 
FROM employees 
WHERE status = 'active' 
GROUP BY job_level, gender;

-- Fluktuationsrate (Turnover Rate): Anteil der im aktuellen Jahr ausgetretenen Mitarbeiter im Verhältnis zur Gesamtbelegschaft.
SELECT 
    department, 
    SUM(CASE WHEN status = 'terminated' AND strftime('%Y', termination_date) = strftime('%Y', 'now') THEN 1 ELSE 0 END) * 100.0 / COUNT(employee_id) AS turnover_rate_percent 
FROM employees 
GROUP BY department;

-- Durchschnittliche Betriebszugehörigkeit (Tenure) in Jahren zur Messung der Mitarbeiterbindung (Retention).
SELECT 
    department, 
    AVG(julianday(COALESCE(termination_date, date('now'))) - julianday(hire_date)) / 365.25 AS avg_tenure_years 
FROM employees 
GROUP BY department;

-- Time-to-Fill in Tagen: Durchschnittliche Dauer von der Stellenausschreibung bis zur finalen Vertragsunterschrift im Recruiting.
SELECT 
    department, 
    AVG(julianday(offer_accepted_date) - julianday(job_posted_date)) AS avg_time_to_fill_days 
FROM job_requisitions 
WHERE status = 'filled' 
GROUP BY department;

-- Offer Acceptance Rate: Prozentsatz der Kandidaten, die ein vorliegendes Vertragsangebot auch tatsächlich annehmen.
SELECT 
    department, 
    SUM(CASE WHEN offer_status = 'accepted' THEN 1 ELSE 0 END) * 100.0 / COUNT(offer_id) AS acceptance_rate_percent 
FROM job_offers 
GROUP BY department;

-- Krankenstand (Absence Rate): Durchschnittliche Anzahl der Krankheitstage pro Mitarbeiter aufgeschlüsselt nach Abteilung.
SELECT 
    e.department, 
    SUM(a.absence_days) / COUNT(DISTINCT e.employee_id) AS avg_sick_days_per_employee 
FROM absences a 
JOIN employees e ON a.employee_id = e.employee_id 
WHERE a.absence_type = 'sickness' AND strftime('%Y', a.start_date) = strftime('%Y', 'now')
GROUP BY e.department;

-- Überstundenanalyse: Kumulierte Überstunden pro Mitarbeiter zur Vermeidung von Burnout und Einhaltung von Arbeitszeitgesetzen.
SELECT 
    employee_id, 
    SUM(worked_hours - standard_hours) AS total_overtime 
FROM timesheets 
WHERE worked_hours > standard_hours 
GROUP BY employee_id 
ORDER BY total_overtime DESC;

-- Resturlaubsanspruch (PTO Balance): Identifikation von Mitarbeitern mit hohem Resturlaub zum Jahresende für finanzielle Rückstellungen.
SELECT 
    employee_id, 
    (total_vacation_days - used_vacation_days) AS remaining_vacation_days 
FROM vacation_balances 
WHERE year = strftime('%Y', 'now') 
ORDER BY remaining_vacation_days DESC;

-- Durchschnittliche Leistungsbewertung (Performance Review Score) der direkten Mitarbeiter pro Führungskraft.
SELECT 
    manager_id, 
    AVG(performance_score) AS avg_team_score 
FROM performance_reviews 
GROUP BY manager_id 
ORDER BY avg_team_score DESC;

-- Führungsspanne (Span of Control): Anzahl der direkt unterstellten Mitarbeiter (Direct Reports) pro Führungskraft.
SELECT 
    manager_id, 
    COUNT(employee_id) AS direct_reports 
FROM employees 
WHERE status = 'active' AND manager_id IS NOT NULL 
GROUP BY manager_id 
ORDER BY direct_reports DESC;

-- Interne Beförderungs- bzw. Mobilitätsrate: Anteil der offenen Stellen, die durch interne Positionswechsel besetzt wurden.
SELECT 
    department, 
    SUM(CASE WHEN hire_type = 'internal' THEN 1 ELSE 0 END) * 100.0 / COUNT(hire_id) AS internal_mobility_rate 
FROM hires 
WHERE strftime('%Y', hire_date) = strftime('%Y', 'now')
GROUP BY department;

-- Schulungsquote (Training Compliance): Anteil der Mitarbeiter, die ihre verpflichtenden Compliance-Trainings fristgerecht abgeschlossen haben.
SELECT 
    e.department, 
    SUM(CASE WHEN t.status = 'completed' THEN 1 ELSE 0 END) * 100.0 / COUNT(t.enrollment_id) AS compliance_rate_percent 
FROM training_enrollments t 
JOIN employees e ON t.employee_id = e.employee_id 
WHERE t.training_category = 'compliance' 
GROUP BY e.department;

-- Diversitätsquote (Diversity Ratio): Anteil weiblicher Führungskräfte an der Gesamtzahl der Management- und C-Level-Positionen.
SELECT 
    SUM(CASE WHEN gender = 'Female' THEN 1 ELSE 0 END) * 100.0 / COUNT(employee_id) AS female_leadership_percent 
FROM employees 
WHERE job_level IN ('Director', 'VP', 'C-Level') AND status = 'active';

-- Vollzeitäquivalente (FTE) vs. Headcount zur korrekten Personalplanung unter Berücksichtigung von Teilzeitmodellen.
SELECT 
    department, 
    COUNT(employee_id) AS headcount, 
    SUM(fte_value) AS total_fte 
FROM employees 
WHERE status = 'active' 
GROUP BY department;

-- Altersstruktur / Rentenrisiko: Mitarbeiter, die das 60. Lebensjahr erreicht haben und in absehbarer Zeit in Rente gehen könnten.
SELECT 
    employee_id, 
    job_role, 
    (strftime('%Y', 'now') - strftime('%Y', birth_date)) AS age 
FROM employees 
WHERE (strftime('%Y', 'now') - strftime('%Y', birth_date)) >= 60 AND status = 'active';

-- Cost-per-Hire: Durchschnittliche Rekrutierungskosten (Agenturgebühren, Ads, Boni) pro erfolgreich besetzter Stelle.
SELECT 
    department, 
    SUM(recruitment_cost) / COUNT(hire_id) AS avg_cost_per_hire 
FROM hires 
GROUP BY department;

-- Jubiläen und Retention: Mitarbeiter, die im nächsten Monat ein wichtiges Firmenjubiläum (5, 10, 15 Jahre) feiern.
SELECT 
    employee_id, 
    hire_date, 
    (strftime('%Y', 'now') - strftime('%Y', hire_date)) AS years_of_service 
FROM employees 
WHERE strftime('%m', hire_date) = strftime('%m', date('now', '+1 month')) 
AND status = 'active' 
AND (strftime('%Y', 'now') - strftime('%Y', hire_date)) IN (5, 10, 15, 20, 25);