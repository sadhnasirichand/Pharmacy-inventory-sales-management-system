# MediCare Pharmacy

**Pharmacy Inventory & Sales Management System** built with MySQL, Python, HTML and CSS.

The project has three parts:

- **Database:** stores suppliers, medicines and sales in MySQL.
- **Python program:** a menu to view and search medicines, make bills and check low stock. A second script draws a sales chart.
- **Website:** four pages where customers can browse medicines and fill in an inquiry form.

## Features

- View all medicines with category, price and stock
- Search by full or partial medicine name
- Make a customer bill, save the sale and reduce the stock
- Warn when a medicine has fewer than 10 units left, and show which supplier to call
- Show total sales by category in a bar chart
- Filter medicines by category on the website, using only CSS

## Technologies

| Part | Used |
| --- | --- |
| Database | MySQL |
| Program | Python 3, mysql-connector-python, Matplotlib |
| Website | HTML5, CSS3, Bootstrap 5 |

## Project Structure

```text
medicare-pharmacy/
├── README.md
├── Project_Report.docx     # Project report
├── database/
│   └── pharmacy.sql        # Tables, sample data and reports
├── python/
│   ├── db.py               # Database connection
│   ├── main.py             # Menu program
│   └── sales_chart.py      # Sales bar chart
└── frontend/
    ├── index.html          # Home page
    ├── medicines.html      # Medicine catalogue
    ├── inquiry.html        # Inquiry form
    ├── thank_you.html      # Page shown after the form
    ├── style.css           # Styles shared by all pages
    ├── index.css, medicines.css, inquiry.css, thank_you.css
    └── images/
```

## How to Run

You need Python 3 and MySQL 8.0.16 or newer.

1. Install the libraries:

   ```bash
   pip install mysql-connector-python matplotlib
   ```

2. Open `database/pharmacy.sql` in MySQL Workbench and run the whole file. This creates the `pharmacy_inventory` database with sample data.

3. In `python/db.py`, replace `your_mysql_password` with your own MySQL password.

4. Run the program:

   ```bash
   python python/main.py
   ```

5. Show the sales chart:

   ```bash
   python python/sales_chart.py
   ```

6. Open `frontend/index.html` in a browser. Bootstrap needs an internet connection.

## Database

| Table | Stores | Linked to |
| --- | --- | --- |
| Suppliers | Company name, phone, city | - |
| Medicines | Name, category, price, stock | Suppliers |
| Sales | Quantity, total amount, date | Medicines |

One supplier can supply many medicines, and one medicine can have many sales.

## Example Bill

```text
===== CUSTOMER BILL =====
Medicine: Paracetamol
Price: Rs. 50.00
Quantity: 2
Total Amount: Rs. 100.00
Thank you for shopping!
```

## Limitations

- The website is not connected to the database. Its prices and stock labels are written in the HTML.
- The inquiry form is a demo, so messages are not sent or saved.
- Each bill covers one medicine.

## Group Members

| Member | ID | Work done |
| --- | --- | --- |
| Suhani | 2612299 | Database connection, medicine catalogue page and thank-you page |
| Sadhna Sirichand | 2612292 | Database tables, sample data and SQL reports |
| Simaal | 2612296 | Inventory program and sales chart |
| Rose Maria | 2612328 | Home and inquiry pages |