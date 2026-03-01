-- Gesamtes Einkaufsvolumen (Spend) pro Lieferant zur Identifikation von A-Lieferanten (ABC-Analyse).
SELECT 
    supplier_id, 
    supplier_name, 
    SUM(total_amount) AS total_spend 
FROM purchase_orders 
GROUP BY supplier_id, supplier_name 
ORDER BY total_spend DESC;

-- Gesamtanzahl der Bestellungen (PO-Volumen) pro Lieferant zur Bewertung der Transaktionslast und Bündelungspotenziale.
SELECT 
    supplier_id, 
    COUNT(DISTINCT po_number) AS total_pos 
FROM purchase_orders 
GROUP BY supplier_id 
ORDER BY total_pos DESC;

-- Berechnung der durchschnittlichen Lieferzeit (Lead Time in Tagen) vom Bestelldatum bis zum tatsächlichen Wareneingang.
SELECT 
    po.supplier_id, 
    AVG(julianday(gr.receipt_date) - julianday(po.po_date)) AS avg_lead_time_days 
FROM purchase_orders po 
JOIN goods_receipts gr ON po.po_number = gr.po_number 
GROUP BY po.supplier_id;

-- On-Time Delivery Rate (OTIF): Prozentualer Anteil der pünktlichen Lieferungen pro Lieferant zur Performance-Messung.
SELECT 
    po.supplier_id, 
    SUM(CASE WHEN gr.receipt_date <= po.expected_date THEN 1 ELSE 0 END) * 100.0 / COUNT(po.po_number) AS on_time_percent 
FROM purchase_orders po 
JOIN goods_receipts gr ON po.po_number = gr.po_number 
GROUP BY po.supplier_id;

-- Ausgaben nach Warengruppen (Spend by Material Group) für das strategische Category Management.
SELECT 
    material_group, 
    SUM(net_amount) AS category_spend 
FROM po_lines 
GROUP BY material_group 
ORDER BY category_spend DESC;

-- Purchase Price Variance (PPV): Abweichung des tatsächlichen Einkaufspreises vom definierten Standardpreis der Buchhaltung.
SELECT 
    material_id, 
    SUM((actual_price - standard_price) * received_qty) AS ppv_total 
FROM goods_receipts 
GROUP BY material_id;

-- Maverick Buying Rate: Ausgaben ohne hinterlegte Bestellnummer oder Rahmenvertrag, gruppiert nach Kostenstelle.
SELECT 
    cost_center, 
    SUM(invoice_amount) AS maverick_spend 
FROM invoices 
WHERE po_number IS NULL AND contract_id IS NULL 
GROUP BY cost_center;

-- Defektrate (Quality Rejections) beim Wareneingang zur qualitativen Lieferantenbewertung.
SELECT 
    supplier_id, 
    SUM(rejected_qty) * 100.0 / SUM(received_qty) AS defect_rate_percent 
FROM goods_receipts 
GROUP BY supplier_id;

-- Vertragsnutzungsgrad (Contract Compliance): Welcher Anteil des Volumens wird über verhandelte Rahmenverträge abgewickelt.
SELECT 
    supplier_id, 
    SUM(CASE WHEN contract_id IS NOT NULL THEN net_amount ELSE 0 END) * 100.0 / SUM(net_amount) AS contract_compliance_rate 
FROM po_lines 
GROUP BY supplier_id;

-- Identifikation von Single-Source-Risiken: Materialien, die in den letzten 12 Monaten nur von exakt einem Lieferanten bezogen wurden.
SELECT 
    material_id, 
    COUNT(DISTINCT supplier_id) AS supplier_count 
FROM po_lines 
WHERE order_date >= date('now', '-1 year') 
GROUP BY material_id 
HAVING supplier_count = 1;

-- Analyse der vereinbarten Zahlungsziele (Payment Terms) zur Optimierung des Working Capitals.
SELECT 
    payment_terms_days, 
    SUM(invoice_amount) AS total_volume 
FROM invoices 
GROUP BY payment_terms_days 
ORDER BY payment_terms_days ASC;

-- Gemessene Einsparungen (Cost Savings): Differenz zwischen dem historischen Baseline-Preis und dem neu verhandelten Preis.
SELECT 
    department, 
    SUM((baseline_price - negotiated_price) * order_qty) AS total_savings 
FROM po_lines 
GROUP BY department;

-- Die Top 10 Materialien nach Einkaufsvolumen zur Priorisierung in der nächsten Ausschreibung.
SELECT 
    material_id, 
    material_desc, 
    SUM(net_amount) AS total_spend 
FROM po_lines 
GROUP BY material_id, material_desc 
ORDER BY total_spend DESC 
LIMIT 10;

-- Offene Obligos (Open Commitments): Wert der Bestellungen, die bereits platziert, aber noch nicht geliefert oder berechnet wurden.
SELECT 
    cost_center, 
    SUM(open_amount) AS open_commitment 
FROM purchase_orders 
WHERE status = 'open' 
GROUP BY cost_center;

-- Historische Preisentwicklung (Price Trend) für ein spezifisches, kritisches Material über die Zeit.
SELECT 
    strftime('%Y-%m', order_date) AS order_month, 
    AVG(unit_price) AS avg_price 
FROM po_lines 
WHERE material_id = 'MAT-9988' 
GROUP BY order_month 
ORDER BY order_month ASC;

-- Lieferantenabhängigkeit: Anteil eines einzelnen Lieferanten am gesamten globalen Einkaufsvolumen des Unternehmens.
SELECT 
    supplier_id, 
    SUM(total_amount) * 100.0 / (SELECT SUM(total_amount) FROM purchase_orders) AS spend_dependency_percent 
FROM purchase_orders 
GROUP BY supplier_id;

-- Ausgabenverteilung pro Kostenstelle / Fachabteilung zur Budgetkontrolle.
SELECT 
    cost_center, 
    SUM(total_amount) AS allocated_spend 
FROM purchase_orders 
GROUP BY cost_center 
ORDER BY allocated_spend DESC;

-- Anteil der Fracht- und Nebenkosten am reinen Materialwert zur Berechnung der echten Landed Costs.
SELECT 
    material_group, 
    SUM(freight_cost) * 100.0 / SUM(material_cost) AS freight_cost_ratio 
FROM po_lines 
GROUP BY material_group;

-- Prozessdurchlaufzeit (Cycle Time): Dauer in Tagen von der initialen Bestellanforderung (Bedarfsmeldung) bis zur finalen PO-Freigabe.
SELECT 
    department, 
    AVG(julianday(po_approved_date) - julianday(pr_creation_date)) AS pr_to_po_days 
FROM purchase_requisitions 
GROUP BY department;

-- Überprüfung von Mengenstaffeln: Kontrolle, ob bei hohem Bestellvolumen auch der vereinbarte Rabatt (Tier Pricing) angewendet wurde.
SELECT 
    po_number, 
    material_id, 
    order_qty, 
    unit_price, 
    contract_price 
FROM po_lines 
WHERE order_qty > 1000 AND unit_price > contract_price;