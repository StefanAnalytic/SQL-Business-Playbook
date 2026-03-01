# SQL Business Playbook 📊🏢

Eine kuratierte Sammlung der **100 essenziellsten SQL-Abfragen** für das Controlling und Reporting in den zentralen Kernbereichen eines Unternehmens. Entwickelt als sofort einsatzbereite Vorlage für Dashboards, Ad-hoc-Analysen und Business Intelligence.

## 🗂 Inhalt

Das Repository enthält 5 SQL-Dateien mit jeweils 20 praxisnahen Queries für die jeweilige Fachabteilung:

* 🛒 **[1.0.Einkauf.sql](1.0.Einkauf.sql)**
    Spend-Analyse, Lieferanten-Performance (OTIF), Purchase Price Variance (PPV), Maverick Buying, Single-Source-Risiken.
* ⚙️ **[1.1.Produktion.sql](1.1.Produktion.sql)**
    Maschinenauslastung, Ausschussquoten (Scrap Rate), Durchlaufzeiten (Cycle Time), Engpass-Analysen, First Pass Yield.
* 📈 **[1.2.Verkauf.sql](1.2.Verkauf.sql)**
    Pipeline-Value, Win-Rates, Customer Lifetime Value (CLV), Churn-Risiko, Bruttomargen, Cross-Selling.
* 👥 **[1.3.Personal.sql](1.3.Personal.sql)**
    Fluktuationsrate, Headcount, Time-to-Fill, Gender Pay Gap, Überstundenanalyse, Cost-per-Hire.
* 🚚 **[1.4.Logistik.sql](1.4.Logistik.sql)**
    On-Time Delivery (OTD), Frachtkosten pro Sendung, Retourenquoten, Lagerdurchlaufzeiten, Perfect Order Rate.

## 🚀 Nutzung

Alle Queries sind in sauberem Standard-SQL geschrieben und mit einem kurzen erklärenden Kommentar versehen. Die verwendeten Tabellen- und Spaltennamen (wie `sales_orders`, `employees`, `purchase_orders`) spiegeln typische ERP-, CRM- und HRIS-Datenmodelle wider.

**So geht's:**
1. Gewünschte Abfrage kopieren.
2. Tabellen- und Spaltennamen an das eigene Datenbankschema anpassen.
3. Ausführen.