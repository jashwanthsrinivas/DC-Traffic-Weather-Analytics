


import mysql.connector
import pandas as pd
import numpy as np
import os

conn = mysql.connector.connect(
    host='localhost',
    user='root',   
    password=os.getenv('MYSQL_PASSWORD'),
    database='pdb'
)
cursor = conn.cursor()

directory = 'weather_data'
imported_csv = 'imported_csv.txt'

def read_directory():
    if os.path.exists(imported_csv):
        with open(imported_csv, 'r') as f:
            return set(f.read().splitlines())
    else:
        return set()
def imported_file(file_name):
    with open(imported_csv, 'a') as f:
        f.write(file_name + '\n')
processed_files = read_directory()
csv_files = [f for f in os.listdir(directory) if f.endswith('.csv')]
unimported_files = [f for f in csv_files if f not in processed_files]
insert_query = """
    INSERT INTO WeatherData (
        name, datetime, tempmax, tempmin, temp, feelslikemax, feelslikemin, feelslike, dew, humidity, 
        precip, precipprob, precipcover, preciptype, snow, snowdepth, windgust, windspeed, winddir, 
        sealevelpressure, cloudcover, visibility, solarradiation, solarenergy, uvindex, severerisk, 
        sunrise, sunset, moonphase, conditions, description, icon, stations
    ) 
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, 
            %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s,%s,%s)
"""
for file_name in unimported_files:
    file_path = os.path.join(directory, file_name)
    df = pd.read_csv(file_path)
    df['datetime'] = pd.to_datetime(df['datetime'])
    df['sunrise'] = pd.to_datetime(df['sunrise'])
    df['sunset'] = pd.to_datetime(df['sunset'])
    df = df.replace(np.nan, None)
    for index, row in df.iterrows():
        data_tuple = (
            row['name'], row['datetime'], row['tempmax'], row['tempmin'], row['temp'], 
            row['feelslikemax'], row['feelslikemin'], row['feelslike'], row['dew'], row['humidity'],
            row['precip'], row['precipprob'], row['precipcover'], row['preciptype'], row['snow'], 
            row['snowdepth'], row['windgust'], row['windspeed'], row['winddir'], row['sealevelpressure'],
            row['cloudcover'], row['visibility'], row['solarradiation'], row['solarenergy'], 
            row['uvindex'], row['severerisk'], row['sunrise'], row['sunset'], row['moonphase'], 
            row['conditions'], row['description'], row['icon'], row['stations']
        )
        cursor.execute(insert_query, data_tuple)
    conn.commit()
    imported_file(file_name)
print("Weather data inserted successfully.")
cursor.close()
conn.close()