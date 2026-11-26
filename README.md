DC Traffic & Weather Analytics
Project Overview
This project builds an end-to-end analytics workflow that integrates Washington, DC moving violation records with daily weather data. Python is used to extract, clean, transform, and load the datasets into a MySQL data warehouse, while SQL is used to analyze traffic violation patterns, fines, agencies, weather conditions, and accident-related tickets.

The project demonstrates how raw data from multiple sources can be transformed into an analysis-ready database for business and operational decision-making.

Business Questions
The analysis explores questions such as:

Which agencies issue the most moving violation tickets?
How does ticket volume change by month?
What is the average number of tickets issued by day of the week?
What times of day have higher ticket activity?
How many tickets are issued during rainy conditions?
How do rainy and non-rainy days compare for accident-related tickets?
What are the monthly fine amounts associated with speeding violations?
How does precipitation vary across months?
Tools & Technologies
Python
Pandas
NumPy
MySQL
SQL
MySQL Connector
ETL
Data Cleaning
Data Modeling
Data Validation
Data Model
The MySQL data warehouse contains two primary tables:

MovingViolations
Contains ticket-level information including issuing agency, violation type, fine amount, payment information, accident indicator, location, and issue date/time.

WeatherData
Contains daily weather information including temperature, precipitation, humidity, wind, visibility, and other weather measurements.

The datasets are connected by date, allowing traffic violations to be analyzed alongside weather conditions.

ETL Pipeline
The Python ETL workflow:

Extracts moving violation and weather data from CSV files.
Cleans missing values and standardizes date fields.
Transforms the data into formats suitable for analysis.
Loads the cleaned data into MySQL.
Tracks previously processed files to support repeatable data loads.
SQL Analysis
SQL queries are used to perform:

Data validation and row-count checks
Monthly and agency-level ticket analysis
Day-of-week analysis
Hourly ticket analysis
Weather and traffic joins
Rain-related ticket analysis
Monthly precipitation analysis
Fine aggregation
Accident-ticket comparisons
Repository Files
Create_tables_JashwanthDW.sql - creates the MySQL database tables
project_queries_JashwanthDW.sql - contains validation and analytical SQL queries
import_moving_violation.py - imports and cleans moving violation data
import_weather_data.py - imports and cleans weather data
MIS664A_Project2_DataModel_ERD_Jashwanth.docx - documents the database model and relationships
Skills Demonstrated
Data Analytics | Business Analytics | SQL | Python | MySQL | ETL | Data Cleaning | Data Integration | Data Modeling | Analytical Problem Solving

Portfolio Relevance
This project demonstrates the ability to transform raw datasets into an analysis-ready relational database and use SQL to answer practical analytical questions. It highlights technical and analytical skills relevant to Data Analyst and Business Analyst roles.