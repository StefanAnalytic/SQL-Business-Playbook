-- Gesamtes Versandvolumen pro Versanddienstleister (Carrier) zur Analyse der Frachtverteilung.
SELECT 
    carrier_name, 
    COUNT(tracking_number) AS total_shipments 
FROM shipments 
GROUP BY carrier_name 
ORDER BY total_shipments DESC;

-- On-Time Delivery Rate (OTD): Prozentualer Anteil der Sendungen, die pünktlich beim Kunden zugestellt wurden.
SELECT 
    carrier_name, 
    SUM(CASE WHEN actual_delivery_date <= estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(tracking_number) AS on_time_delivery_percent 
FROM shipments 
WHERE status = 'delivered' 
GROUP BY carrier_name;

-- Durchschnittliche Transitzeit (Transit Time) in Tagen vom Warenausgang bis zur endgültigen Zustellung.
SELECT 
    carrier_name, 
    AVG(julianday(actual_delivery_date) - julianday(shipped_date)) AS avg_transit_days 
FROM shipments 
WHERE status = 'delivered' 
GROUP BY carrier_name;

-- Durchschnittliche Frachtkosten (Freight Cost per Order) pro zugestellter Sendung zur Margenberechnung.
SELECT 
    shipping_method, 
    AVG(freight_cost) AS avg_cost_per_shipment 
FROM shipments 
GROUP BY shipping_method 
ORDER BY avg_cost_per_shipment DESC;

-- Lager-Durchlaufzeit (Pick & Pack Time): Dauer von der Auftragserstellung bis zur Übergabe an den Spediteur.
SELECT 
    warehouse_id, 
    AVG(julianday(shipped_date) - julianday(order_created_date)) AS avg_processing_days 
FROM fulfillment_orders 
WHERE status = 'shipped' 
GROUP BY warehouse_id;

-- Abweichung der Versandkosten (Shipping Cost Variance): Tatsächliche Spediteursrechnung vs. im System geschätzte Kosten.
SELECT 
    carrier_name, 
    SUM(actual_freight_cost - estimated_freight_cost) AS total_cost_variance 
FROM shipments 
WHERE invoice_status = 'reconciled' 
GROUP BY carrier_name;

-- Erfolgsquote bei Erstzustellung (First Attempt Delivery Rate): Sendungen, die beim ersten Versuch erfolgreich übergeben wurden.
SELECT 
    carrier_name, 
    SUM(CASE WHEN delivery_attempts = 1 AND status = 'delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(tracking_number) AS first_attempt_success_rate 
FROM shipments 
GROUP BY carrier_name;

-- Retourenquote (Reverse Logistics Rate): Anteil der Sendungen, die vom Kunden an das Lager zurückgeschickt wurden.
SELECT 
    product_category, 
    SUM(CASE WHEN is_return = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(tracking_number) AS return_rate_percent 
FROM shipments 
GROUP BY product_category;

-- Lieferrückstand (Backorder Rate): Anzahl der Aufträge, die aufgrund von fehlendem Bestand im Lager nicht versendet werden können.
SELECT 
    product_id, 
    COUNT(order_id) AS backordered_orders 
FROM fulfillment_orders 
WHERE status = 'backordered' 
GROUP BY product_id 
ORDER BY backordered_orders DESC;

-- Frachtausgaben nach Transportmittel (Mode of Transport: Air, Ocean, Road, Rail) zur Steuerung des Logistikbudgets.
SELECT 
    transport_mode, 
    SUM(freight_cost) AS total_freight_spend 
FROM shipments 
GROUP BY transport_mode 
ORDER BY total_freight_spend DESC;

-- Schadensquote (Damaged Goods Rate): Prozentualer Anteil der Sendungen, die mit Transportschäden gemeldet wurden.
SELECT 
    carrier_name, 
    SUM(CASE WHEN condition_upon_delivery = 'damaged' THEN 1 ELSE 0 END) * 100.0 / COUNT(tracking_number) AS damage_rate_percent 
FROM shipments 
WHERE status = 'delivered' 
GROUP BY carrier_name;

-- Logistikkosten pro Entfernungseinheit (Cost per Kilometer/Mile) für die Effizienzmessung von LKW-Flotten.
SELECT 
    fleet_vehicle_id, 
    SUM(fuel_cost + maintenance_cost) / SUM(distance_driven) AS cost_per_km 
FROM fleet_logs 
GROUP BY fleet_vehicle_id;

-- Versandbereiter Überhang (Pending Shipments Backlog): Bereits verpackte Aufträge, die auf die Abholung warten.
SELECT 
    warehouse_zone, 
    COUNT(tracking_number) AS ready_to_ship_count 
FROM shipments 
WHERE status = 'packed_waiting_pickup' 
GROUP BY warehouse_zone;

-- CO2-Fußabdruck (Carbon Footprint) der Logistik: Geschätzte Emissionen pro Transportroute oder Spediteur.
SELECT 
    carrier_name, 
    SUM(distance_km * co2_emission_factor) AS estimated_co2_kg 
FROM shipments 
GROUP BY carrier_name 
ORDER BY estimated_co2_kg DESC;

-- Zollabwicklungszeit (Customs Hold Time): Durchschnittliche Liegezeit in Tagen beim Zoll für internationale Sendungen.
SELECT 
    destination_country, 
    AVG(julianday(customs_cleared_date) - julianday(customs_arrived_date)) AS avg_customs_days 
FROM international_shipments 
WHERE customs_cleared_date IS NOT NULL 
GROUP BY destination_country;

-- Zonen-Verteilung (Shipping Zone Distribution): Volumenanalyse nach Entfernungszonen zur Frachtkostenoptimierung (Zone Skipping).
SELECT 
    shipping_zone, 
    COUNT(tracking_number) AS shipment_volume, 
    AVG(freight_cost) AS avg_cost_per_zone 
FROM shipments 
GROUP BY shipping_zone 
ORDER BY shipping_zone ASC;

-- Perfect Order Rate (POR): Aufträge, die pünktlich, vollständig, unbeschädigt und mit korrekten Dokumenten geliefert wurden.
SELECT 
    warehouse_id, 
    SUM(CASE WHEN is_on_time = 1 AND is_in_full = 1 AND is_undamaged = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id) AS perfect_order_percent 
FROM fulfillment_orders 
GROUP BY warehouse_id;

-- Lagerplatzauslastung (Warehouse Capacity Utilization): Aktuell belegtes Volumen im Verhältnis zur maximalen Kapazität pro Lagerbereich.
SELECT 
    zone_id, 
    SUM(current_volume_m3) * 100.0 / MAX(max_capacity_m3) AS capacity_utilization_percent 
FROM warehouse_locations 
GROUP BY zone_id;

-- Identifikation von Express-Versand-Missbrauch: Sendungen, die als Express deklariert, aber nicht zeitkritisch waren.
SELECT 
    department, 
    COUNT(tracking_number) AS unnecessary_express_shipments 
FROM shipments 
WHERE shipping_priority = 'express' AND (julianday(required_delivery_date) - julianday(shipped_date)) > 5 
GROUP BY department;

-- Lieferantentreue bei Zeitfenstern (Dock Door Appointment Compliance): LKWs, die pünktlich zu ihrem Entlade-Slot am Tor erschienen sind.
SELECT 
    carrier_name, 
    SUM(CASE WHEN actual_arrival_time <= scheduled_appointment_time THEN 1 ELSE 0 END) * 100.0 / COUNT(appointment_id) AS dock_punctuality_percent 
FROM warehouse_appointments 
GROUP BY carrier_name;