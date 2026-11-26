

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

directory = 'moving_violations'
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
    INSERT INTO MovingViolations (
        OBJECTID, LOCATION, XCOORD, YCOORD, ISSUE_DATE, ISSUE_TIME, ISSUING_AGENCY_CODE, 
        ISSUING_AGENCY_NAME, ISSUING_AGENCY_SHORT, VIOLATION_CODE, VIOLATION_PROCESS_DESC, 
        PLATE_STATE, ACCIDENT_INDICATOR, DISPOSITION_CODE, DISPOSITION_TYPE, 
        DISPOSITION_DATE, FINE_AMOUNT, TOTAL_PAID, PENALTY_1, PENALTY_2, PENALTY_3, 
        PENALTY_4, PENALTY_5, RP_MULT_OWNER_NO, BODY_STYLE, LATITUDE, LONGITUDE, 
        MAR_ID, GIS_LAST_MOD_DTTM
    ) 
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, 
            %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
"""
for file_name in unimported_files:
    file_path = os.path.join(directory, file_name)
    df = pd.read_csv(file_path)
    df = df.replace(np.nan, None)
    df['ISSUE_DATE'] = pd.to_datetime(df['ISSUE_DATE'])
    df['DISPOSITION_DATE'] = pd.to_datetime(df['DISPOSITION_DATE'], errors='coerce')
    df['GIS_LAST_MOD_DTTM'] = pd.to_datetime(df['GIS_LAST_MOD_DTTM'], errors='coerce').dt.strftime('%Y-%m-%d %H:%M:%S')
    for index, row in df.iterrows():
        data_tuple = (
        row['OBJECTID'], row['LOCATION'], row['XCOORD'], row['YCOORD'], row['ISSUE_DATE'], 
        row['ISSUE_TIME'], row['ISSUING_AGENCY_CODE'], row['ISSUING_AGENCY_NAME'], 
        row['ISSUING_AGENCY_SHORT'], row['VIOLATION_CODE'], row['VIOLATION_PROCESS_DESC'], 
        row['PLATE_STATE'], row['ACCIDENT_INDICATOR'], row['DISPOSITION_CODE'], 
        row['DISPOSITION_TYPE'], row['DISPOSITION_DATE'], row['FINE_AMOUNT'], row['TOTAL_PAID'], 
        row['PENALTY_1'], row['PENALTY_2'], row['PENALTY_3'], row['PENALTY_4'], 
        row['PENALTY_5'], row['RP_MULT_OWNER_NO'], row['BODY_STYLE'], row['LATITUDE'], 
        row['LONGITUDE'], row['MAR_ID'], row['GIS_LAST_MOD_DTTM']
    )
        cursor.execute(insert_query, data_tuple)
        conn.commit()
    imported_file(file_name)
print("Weather data inserted successfully.")
cursor.close()
conn.close()