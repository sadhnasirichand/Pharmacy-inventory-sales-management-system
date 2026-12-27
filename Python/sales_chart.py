import matplotlib.pyplot as plt
from db import mydb

cursor = mydb.cursor()

# Get total sales of each category
cursor.execute("""
    SELECT m.category, SUM(s.total_amount)
    FROM Sales s
    INNER JOIN Medicines m ON s.medicine_id = m.medicine_id
    GROUP BY m.category
""")

categories = []
sales = []

for row in cursor.fetchall():
    categories.append(row[0])
    sales.append(float(row[1]))


plt.bar(categories, sales)
plt.title("Medicine Sales by Category")
plt.xlabel("Category")
plt.ylabel("Total Sales (Rs.)")
plt.show()

mydb.close()