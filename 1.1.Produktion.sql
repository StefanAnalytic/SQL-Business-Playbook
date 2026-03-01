-- Gesamtes Produktionsvolumen pro Produkt zur Messung des historischen Outputs.
SELECT 
    product_id, 
    SUM(produced_qty) AS total_produced 
FROM production_orders 
WHERE status = 'completed' 
GROUP BY product_id 
ORDER BY total_produced DESC;

-- Ausschussquote (Scrap Rate): Prozentualer Anteil der defekten Teile an der Gesamtproduktion.
SELECT 
    product_id, 
    SUM(scrap_qty) * 100.0 / SUM(produced_qty + scrap_qty) AS scrap_rate_percent 
FROM production_orders 
GROUP BY product_id 
ORDER BY scrap_rate_percent DESC;

-- Work in Progress (WIP): Anzahl und Zielmenge der aktuell in der Fertigung befindlichen Aufträge pro Arbeitsplatz.
SELECT 
    work_center_id, 
    COUNT(order_id) AS active_orders, 
    SUM(target_qty) AS wip_quantity 
FROM production_orders 
WHERE status = 'in_progress' 
GROUP BY work_center_id;

-- Analyse der Maschinenstillstandszeiten (Downtime Reasons) zur Identifikation der häufigsten Störgründe.
SELECT 
    reason_code, 
    SUM(downtime_minutes) AS total_downtime 
FROM downtime_logs 
GROUP BY reason_code 
ORDER BY total_downtime DESC;

-- Maschinenauslastung (Utilization): Verhältnis von tatsächlicher Betriebszeit zur gesamten geplanten Verfügbarkeit.
SELECT 
    machine_id, 
    SUM(operating_minutes) * 100.0 / (SUM(operating_minutes) + SUM(downtime_minutes)) AS utilization_percent 
FROM machine_logs 
GROUP BY machine_id;

-- On-Time Completion Rate: Anteil der Produktionsaufträge, die pünktlich oder vor dem geplanten Enddatum fertiggestellt wurden.
SELECT 
    work_center_id, 
    SUM(CASE WHEN actual_end_date <= planned_end_date THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id) AS on_time_percent 
FROM production_orders 
WHERE status = 'completed' 
GROUP BY work_center_id;

-- Durchschnittliche Durchlaufzeit (Cycle Time) in Stunden vom Start bis zur Fertigstellung eines Produktionsauftrags.
SELECT 
    product_id, 
    AVG(julianday(actual_end_date) - julianday(actual_start_date)) * 24 AS avg_cycle_time_hours 
FROM production_orders 
WHERE status = 'completed' 
GROUP BY product_id;

-- Produktionskostenabweichung (Cost Variance): Differenz zwischen den tatsächlichen und den geplanten Fertigungskosten.
SELECT 
    order_id, 
    product_id, 
    actual_cost, 
    planned_cost, 
    (actual_cost - planned_cost) AS cost_variance 
FROM production_orders 
WHERE status = 'completed';

-- Stücklistenbewertung (BOM Cost Rollup): Berechnung der gesamten Materialkosten eines Endprodukts basierend auf seinen Komponenten.
SELECT 
    b.parent_product_id, 
    SUM(b.quantity * m.standard_cost) AS total_bom_cost 
FROM bill_of_materials b 
JOIN materials m ON b.component_id = m.material_id 
GROUP BY b.parent_product_id;

-- First Pass Yield (FPY): Prozentsatz der produzierten Einheiten, die die Qualitätsprüfung im ersten Anlauf ohne Nacharbeit bestehen.
SELECT 
    product_id, 
    SUM(CASE WHEN passed_first_time = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(check_id) AS fpy_percent 
FROM quality_checks 
GROUP BY product_id;

-- Schicht-Performance (Shift Output): Gegenüberstellung der produzierten Mengen nach Arbeitsschichten (Früh, Spät, Nacht).
SELECT 
    shift_id, 
    SUM(produced_qty) AS total_output 
FROM production_logs 
GROUP BY shift_id 
ORDER BY total_output DESC;

-- Durchsatzrate (Throughput): Produzierte Einheiten pro Betriebsstunde zur Messung der Maschineneffizienz.
SELECT 
    machine_id, 
    SUM(produced_qty) / (SUM(operating_minutes) / 60.0) AS units_per_hour 
FROM machine_logs 
GROUP BY machine_id;

-- Engpass-Analyse (Bottleneck Identification): Arbeitsplätze mit der höchsten durchschnittlichen Warte- oder Liegezeit.
SELECT 
    work_center_id, 
    AVG(queue_time_minutes) AS avg_wait_time 
FROM production_routings 
GROUP BY work_center_id 
ORDER BY avg_wait_time DESC;

-- Ausschusskosten (Scrap Cost): Finanzieller Verlust durch defekt produzierte Einheiten, multipliziert mit den Standardkosten.
SELECT 
    p.product_id, 
    SUM(p.scrap_qty * m.standard_cost) AS total_scrap_cost 
FROM production_orders p 
JOIN materials m ON p.product_id = m.material_id 
GROUP BY p.product_id 
ORDER BY total_scrap_cost DESC;

-- Mitarbeitereffizienz (Operator Efficiency): Produzierte Stückzahl pro geleisteter Arbeitsstunde des Werkers.
SELECT 
    operator_id, 
    SUM(produced_qty) / SUM(worked_hours) AS units_per_labor_hour 
FROM operator_logs 
GROUP BY operator_id 
ORDER BY units_per_labor_hour DESC;

-- Produktionsrückstand (Backlog): Summe der noch zu produzierenden Zielmengen aus freigegebenen und geplanten Aufträgen.
SELECT 
    product_id, 
    SUM(target_qty) AS backlog_qty 
FROM production_orders 
WHERE status IN ('planned', 'released') 
GROUP BY product_id;

-- Vorausschauende Instandhaltung (Maintenance Alert): Maschinen, deren nächste planmäßige Wartung in den nächsten 7 Tagen fällig ist.
SELECT 
    machine_id, 
    last_maintenance_date, 
    next_maintenance_date 
FROM machines 
WHERE next_maintenance_date <= date('now', '+7 days');

-- Materialengpässe (Material Shortages): Geplante Produktionsaufträge, für die der Lagerbestand der Rohmaterialien nicht ausreicht.
SELECT 
    r.order_id, 
    r.material_id, 
    r.required_qty, 
    i.stock_qty 
FROM material_requirements r 
JOIN inventory i ON r.material_id = i.material_id 
WHERE r.required_qty > i.stock_qty AND r.status = 'open';

-- Energieeffizienz (Energy Consumption): Durchschnittlich verbrauchte Kilowattstunden pro fertiggestellter Einheit.
SELECT 
    machine_id, 
    SUM(energy_kwh) / SUM(produced_qty) AS kwh_per_unit 
FROM production_logs 
GROUP BY machine_id;

-- Überstundenanalyse (Overtime Tracking): Kumulierte Überstunden pro Werker zur Überwachung der Personalauslastung.
SELECT 
    operator_id, 
    SUM(CASE WHEN worked_hours > 8 THEN worked_hours - 8 ELSE 0 END) AS total_overtime 
FROM operator_logs 
GROUP BY operator_id 
ORDER BY total_overtime DESC;