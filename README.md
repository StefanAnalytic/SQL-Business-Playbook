<div align="center">

# 📊 SQL Business Playbook

[![SQL](https://img.shields.io/badge/Language-SQL-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://en.wikipedia.org/wiki/SQL)
[![Analytics](https://img.shields.io/badge/Domain-Data_Analytics-0194E2?style=for-the-badge&logo=databricks&logoColor=white)](#)
[![BI](https://img.shields.io/badge/Focus-Business_Intelligence-F7931E?style=for-the-badge&logo=powerbi&logoColor=white)](#)
[![Queries](https://img.shields.io/badge/Templates-100_Queries-8E44AD?style=for-the-badge)](#)

**Eine kuratierte Sammlung der 100 essenziellsten SQL-Abfragen für das Controlling und Reporting in den zentralen Kernbereichen eines Unternehmens.**

*Entwickelt als sofort einsatzbereite Vorlage für Dashboards, Ad-hoc-Analysen und Business Intelligence-Prozesse.*

---
</div>

## 🗂️ Architektur & Themenbereiche

Das Playbook enthält 5 strukturierte SQL-Dateien. Jede Datei liefert exakt **20 praxisnahe, performante Queries**, um sofort geschäftsrelevante KPIs aus klassischen ERP-, CRM- und HRIS-Systemen zu extrahieren:

| Fachbereich & Datei | Analyseschwerpunkte & Berechnete KPIs |
| :--- | :--- |
| 🛒 **[1.0.Einkauf.sql](1.0.Einkauf.sql)** | Spend-Analyse, Lieferanten-Performance (OTIF), Purchase Price Variance (PPV), Maverick Buying, Single-Source-Risiken. |
| ⚙️ **[1.1.Produktion.sql](1.1.Produktion.sql)** | Maschinenauslastung, Ausschussquoten (Scrap Rate), Durchlaufzeiten (Cycle Time), Engpass-Analysen, First Pass Yield. |
| 📈 **[1.2.Verkauf.sql](1.2.Verkauf.sql)** | Pipeline-Value, Win-Rates, Customer Lifetime Value (CLV), Churn-Risiko, Bruttomargen, Cross-Selling. |
| 👥 **[1.3.Personal.sql](1.3.Personal.sql)** | Fluktuationsrate, Headcount, Time-to-Fill, Gender Pay Gap, Überstundenanalyse, Cost-per-Hire. |
| 🚚 **[1.4.Logistik.sql](1.4.Logistik.sql)** | On-Time Delivery (OTD), Frachtkosten pro Sendung, Retourenquoten, Lagerdurchlaufzeiten, Perfect Order Rate. |

---

## 🚀 Nutzung & Integration

<details>
<summary><b>🛠️ So integrierst du die Queries (Hier klicken zum Aufklappen)</b></summary>

Alle Queries sind in sauberem **Standard-SQL** (ANSI) geschrieben und mit einem kurzen, erklärenden Kommentar versehen. Die verwendeten Tabellen- und Spaltennamen (wie `sales_orders`, `employees`, `purchase_orders`) spiegeln Best-Practice Datenmodelle wider.

**Workflow:**
1. **Kopieren:** Gewünschte Abfrage für deinen Use-Case aus der entsprechenden Datei kopieren.
2. **Anpassen:** Tabellen- und Spaltennamen rasch an dein eigenes Datenbank-Schema (z. B. Snowflake, PostgreSQL, SQL Server) anpassen.
3. **Ausführen:** Direkt in dein BI-Tool (Tableau, PowerBI, Metabase) oder deinen SQL-Client einfügen und Insights generieren.
</details>
