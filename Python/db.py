import mysql.connector

mydb = mysql.connector.connect(
    host="localhost",
    user="root",
    password="Waheguru2501",
    database="pharmacy_inventory",
    autocommit=True  # needed for saving sales in main.py
)

if mydb.is_connected():
    print("Database connected successfully!")


