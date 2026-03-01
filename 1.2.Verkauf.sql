-- Gesamterzeugter Umsatz (Revenue) pro Kunde zur Identifikation der Key Accounts (Top-Kunden).
SELECT 
    customer_id, 
    SUM(net_amount) AS total_revenue 
FROM sales_orders 
GROUP BY customer_id 
ORDER BY total_revenue DESC;

-- Monatliche Umsatzentwicklung (Monthly Sales Trend) zur Überwachung von Wachstum und Saisonalität.
SELECT 
    strftime('%Y-%m', order_date) AS sales_month, 
    SUM(net_amount) AS monthly_revenue 
FROM sales_orders 
GROUP BY sales_month 
ORDER BY sales_month ASC;

-- Durchschnittlicher Bestellwert (Average Order Value - AOV) zur Messung der Warenkorbgröße.
SELECT 
    AVG(net_amount) AS average_order_value 
FROM sales_orders;

-- Vertriebs-Performance: Abgeschlossene Aufträge und generierter Umsatz pro Sales Representative.
SELECT 
    sales_rep_id, 
    COUNT(order_id) AS orders_closed, 
    SUM(net_amount) AS revenue_generated 
FROM sales_orders 
WHERE status = 'closed_won' 
GROUP BY sales_rep_id 
ORDER BY revenue_generated DESC;

-- Aktueller Wert der Sales-Pipeline aggregiert nach Verkaufsphase (Sales Stage) für das Forecasting.
SELECT 
    sales_stage, 
    SUM(expected_value) AS pipeline_value 
FROM opportunities 
WHERE status = 'open' 
GROUP BY sales_stage 
ORDER BY pipeline_value DESC;

-- Win-Rate (Erfolgsquote) pro Vertriebsmitarbeiter im Verhältnis zu allen Verkaufschancen.
SELECT 
    sales_rep_id, 
    SUM(CASE WHEN status = 'won' THEN 1 ELSE 0 END) * 100.0 / COUNT(opportunity_id) AS win_rate_percent 
FROM opportunities 
GROUP BY sales_rep_id;

-- Durchschnittliche Länge des Verkaufszyklus (Sales Cycle Length) in Tagen vom Lead bis zum Abschluss.
SELECT 
    AVG(julianday(close_date) - julianday(creation_date)) AS avg_sales_cycle_days 
FROM opportunities 
WHERE status = 'won';

-- Churn-Risiko: Kunden, die seit über 180 Tagen keine Bestellung mehr getätigt haben.
SELECT 
    customer_id, 
    MAX(order_date) AS last_order_date 
FROM sales_orders 
GROUP BY customer_id 
HAVING last_order_date < date('now', '-180 days');

-- Bruttomarge (Gross Margin) nach Produktkategorie zur Identifikation der profitabelsten Produktlinien.
SELECT 
    p.product_category, 
    SUM(l.quantity * l.unit_price) AS category_revenue, 
    SUM(l.quantity * l.unit_price) - SUM(l.quantity * p.cogs) AS gross_margin 
FROM order_lines l 
JOIN products p ON l.product_id = p.product_id 
GROUP BY p.product_category 
ORDER BY gross_margin DESC;

-- Bestseller-Analyse: Die Top 10 meistverkauften Produkte basierend auf der abgesetzten Menge (Volume).
SELECT 
    product_id, 
    SUM(quantity) AS total_sold 
FROM order_lines 
GROUP BY product_id 
ORDER BY total_sold DESC 
LIMIT 10;

-- Durchschnittlich gewährter Rabatt pro Vertriebsmitarbeiter zur Kontrolle der Preisstabilität (Discounting Discipline).
SELECT 
    sales_rep_id, 
    AVG(discount_percent) AS avg_discount_given 
FROM order_lines 
GROUP BY sales_rep_id 
ORDER BY avg_discount_given DESC;

-- Umsatzverteilung nach geografischen Regionen (Territory Sales) zur Steuerung der Vertriebsgebiete.
SELECT 
    c.region, 
    SUM(s.net_amount) AS regional_revenue 
FROM sales_orders s 
JOIN customers c ON s.customer_id = c.customer_id 
GROUP BY c.region 
ORDER BY regional_revenue DESC;

-- Cross-Selling-Potenzial: Kunden, die bereits Produkte aus mehr als einer unterschiedlichen Kategorie gekauft haben.
SELECT 
    s.customer_id, 
    COUNT(DISTINCT p.product_category) AS unique_categories_bought 
FROM order_lines l 
JOIN sales_orders s ON l.order_id = s.order_id 
JOIN products p ON l.product_id = p.product_id 
GROUP BY s.customer_id 
HAVING unique_categories_bought > 1;

-- Lead-Conversion-Rate nach Herkunftsquelle (Lead Source) zur Bewertung der Marketing- und Sales-Kanäle.
SELECT 
    lead_source, 
    COUNT(lead_id) AS total_leads, 
    SUM(CASE WHEN status = 'converted' THEN 1 ELSE 0 END) * 100.0 / COUNT(lead_id) AS conversion_rate 
FROM sales_leads 
GROUP BY lead_source;

-- Retouren- oder Stornoquote pro Produkt zur Erkennung von Qualitätsproblemen oder falschen Kundenerwartungen.
SELECT 
    product_id, 
    SUM(CASE WHEN status = 'returned' THEN quantity ELSE 0 END) * 100.0 / SUM(quantity) AS return_rate_percent 
FROM order_lines 
GROUP BY product_id 
ORDER BY return_rate_percent DESC;

-- Zielerreichung (Quota Attainment): Generierter Umsatz im Verhältnis zur vorgegebenen Verkaufsquote des Verkäufers.
SELECT 
    s.sales_rep_id, 
    SUM(s.net_amount) AS achieved_revenue, 
    t.target_amount, 
    SUM(s.net_amount) * 100.0 / t.target_amount AS quota_attainment_percent 
FROM sales_orders s 
JOIN sales_targets t ON s.sales_rep_id = t.sales_rep_id 
GROUP BY s.sales_rep_id, t.target_amount;

-- Customer Lifetime Value (CLV): Gesamter historischer Umsatzwert pro Kunde.
SELECT 
    customer_id, 
    SUM(net_amount) AS customer_lifetime_value 
FROM sales_orders 
GROUP BY customer_id 
ORDER BY customer_lifetime_value DESC;

-- Offene Forderungen (Accounts Receivable): Wert der überfälligen und noch nicht bezahlten Ausgangsrechnungen pro Kunde.
SELECT 
    customer_id, 
    SUM(invoice_amount) AS outstanding_balance 
FROM sales_invoices 
WHERE payment_status = 'unpaid' AND due_date < date('now') 
GROUP BY customer_id 
ORDER BY outstanding_balance DESC;

-- Umsatz nach Kundensegmenten (z.B. Enterprise, Mid-Market, SMB) zur strategischen Vertriebsausrichtung.
SELECT 
    c.customer_segment, 
    SUM(s.net_amount) AS segment_revenue 
FROM sales_orders s 
JOIN customers c ON s.customer_id = c.customer_id 
GROUP BY c.customer_segment 
ORDER BY segment_revenue DESC;

-- Year-over-Year (YoY) Wachstumsrate zur Bewertung der langfristigen Vertriebsentwicklung.
WITH YearlySales AS (
    SELECT 
        strftime('%Y', order_date) AS sales_year, 
        SUM(net_amount) AS total_revenue 
    FROM sales_orders 
    GROUP BY sales_year
)
SELECT 
    sales_year, 
    total_revenue, 
    LAG(total_revenue) OVER(ORDER BY sales_year) AS prev_year_revenue,
    (total_revenue - LAG(total_revenue) OVER(ORDER BY sales_year)) * 100.0 / LAG(total_revenue) OVER(ORDER BY sales_year) AS yoy_growth_percent
FROM YearlySales;