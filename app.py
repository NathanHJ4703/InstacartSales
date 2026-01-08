# app.py
from flask import Flask, render_template
from db import query

app = Flask(__name__)

@app.route("/")
def index():
    sql_bar = """
        SELECT category, total_sales
        FROM sales_by_category
        ORDER BY total_sales DESC;
    """

    sql_line = """
    	SELECT order_date, SUM(amount) AS total_sales 
    	FROM sales
    	GROUP BY order_date
    	ORDER BY order_date;
    """

    data_bar = query(sql_bar)
    data_line = query(sql_line)
    return render_template("dashboard.html", data_bar=data_bar, data_line=data_line)

if __name__ == "__main__":
    app.run(debug=True)
