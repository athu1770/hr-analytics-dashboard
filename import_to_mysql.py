import pandas as pd
import mysql.connector

conn = mysql.connector.connect(
    host='localhost',
    user='root',
    password='YOUR_PASSWORD',   # ← change this to your MySQL root password
    database='hr_analytics'
)

df = pd.read_csv('HR_Employee_Data.csv')

cursor = conn.cursor()
for _, row in df.iterrows():
    cursor.execute("""
        INSERT IGNORE INTO employees VALUES
        (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, tuple(row))

conn.commit()
print(f"Inserted {len(df)} rows successfully.")
conn.close()