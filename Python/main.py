from db import mydb

cursor = mydb.cursor(buffered=True)

def print_medicines(medicines):
    for name, category, price, stock in medicines:
        print(name, "|", category, "| Rs.", price, "| Stock:", stock)

def print_warning(name, stock):
    if stock == 0:
        print("WARNING:", name, "is OUT OF STOCK!")
    elif stock < 10:
        print("WARNING:", name, "is running low. Only", stock, "left!")


def view_medicines():
    cursor.execute("SELECT medicine_name, category, price, stock_quantity FROM Medicines")
    print_medicines(cursor.fetchall())


def search_medicine():
    search = input("Enter medicine name: ").strip()

    cursor.execute(
        "SELECT medicine_name, category, price, stock_quantity FROM Medicines WHERE medicine_name LIKE %s",
        ("%" + search + "%",)
    )
    results = cursor.fetchall()

    if results:
        print_medicines(results)
    else:
        print("Medicine not found!")


def calculate_bill():
    search = input("Enter medicine name: ").strip()

    cursor.execute(
        "SELECT medicine_id, medicine_name, price, stock_quantity FROM Medicines WHERE medicine_name = %s",
        (search,)
    )
    medicine = cursor.fetchone()

    if not medicine:
        print("Medicine not found!")
        return

    medicine_id, name, price, stock = medicine
    print("Price: Rs.", price, "| Stock:", stock)

    quantity = input("Enter quantity: ").strip()

    if not quantity.isdigit() or int(quantity) == 0:
        print("Please enter a valid quantity.")
        return

    quantity = int(quantity)

    if quantity > stock:
        print("Not enough stock available!")
        return

    total = price * quantity
    save_sale(medicine_id, quantity, total)

    print("\n===== CUSTOMER BILL =====")
    print("Medicine:", name)
    print("Price: Rs.", price)
    print("Quantity:", quantity)
    print("Total Amount: Rs.", total)
    print("Thank you for shopping!")

    print_warning(name, stock - quantity)


# Save the sale and reduce the stock
def save_sale(medicine_id, quantity, total):
    cursor.execute(
        "INSERT INTO Sales (medicine_id, quantity_sold, total_amount) VALUES (%s, %s, %s)",
        (medicine_id, quantity, total)
    )
    cursor.execute(
        "UPDATE Medicines SET stock_quantity = stock_quantity - %s WHERE medicine_id = %s",
        (quantity, medicine_id)
    )
    mydb.commit()



def low_stock():
    cursor.execute("""
        SELECT m.medicine_name, m.stock_quantity, s.supplier_name, s.phone
        FROM Medicines m
        INNER JOIN Suppliers s ON m.supplier_id = s.supplier_id
        WHERE m.stock_quantity < 10
    """)
    medicines = cursor.fetchall()

    if not medicines:
        print("All medicines have enough stock.")

    for name, stock, supplier, phone in medicines:
        print_warning(name, stock)
        print("Order from:", supplier, "-", phone)



print("Welcome to MediCare Pharmacy!")

while True:
    print("\n===== MEDICARE PHARMACY =====")
    print("1. View Medicines")
    print("2. Search Medicine")
    print("3. Calculate Bill")
    print("4. Low Stock Warning")
    print("5. Exit")

    choice = input("Enter your choice: ").strip()

    if choice == "1":
        view_medicines()
    elif choice == "2":
        search_medicine()
    elif choice == "3":
        calculate_bill()
    elif choice == "4":
        low_stock()
    elif choice == "5":
        print("Thank you for visiting MediCare Pharmacy!")
        break
    else:
        print("Invalid choice. Please try again.")

cursor.close()
mydb.close()