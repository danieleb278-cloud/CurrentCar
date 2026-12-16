import os
import re
from decimal import Decimal

import mysql.connector
from flask import Flask, abort, g, render_template, request

import queries


app = Flask(__name__)
app.config.update(
    DATABASE_HOST=os.environ.get("CURRENTCAR_DB_HOST", "127.0.0.1"),
    DATABASE_PORT=int(os.environ.get("CURRENTCAR_DB_PORT", "3306")),
    DATABASE_NAME=os.environ.get("CURRENTCAR_DB_NAME", "currentcar_demo"),
    DATABASE_USER=os.environ.get("CURRENTCAR_DB_USER", "currentcar_reader"),
    DATABASE_PASSWORD=os.environ.get("CURRENTCAR_DB_PASSWORD", ""),
)


# Flask's g holds one database connection for the current page request.
def run_query(sql, params=()):
    if "database" not in g:
        g.database = mysql.connector.connect(
            host=app.config["DATABASE_HOST"],
            port=app.config["DATABASE_PORT"],
            database=app.config["DATABASE_NAME"],
            user=app.config["DATABASE_USER"],
            password=app.config["DATABASE_PASSWORD"],
            charset="utf8mb4",
            connection_timeout=4,
        )

    with g.database.cursor(dictionary=True) as cursor:
        cursor.execute(sql, params)
        return cursor.fetchall()


@app.teardown_appcontext
def close_db(_error):
    database = g.pop("database", None)
    if database is not None:
        database.close()


@app.template_filter("quantity")
def quantity(value):
    return format(value, ",.2f").rstrip("0").rstrip(".")


@app.template_filter("dollars")
def dollars(value):
    if value is None:
        return "Unavailable"
    if value % 1 == 0:
        return f"${value:,.0f}"
    return f"${value:,.2f}"


@app.get("/")
@app.get("/brands/<int:brand_id>")
def catalog(brand_id=None):
    brands = run_query(queries.BRANDS)
    active_brand = None
    for brand in brands:
        if brand["Manufacturer_ID"] == brand_id:
            active_brand = brand
            break

    if brand_id is not None and active_brand is None:
        abort(404)

    models = run_query(queries.MODELS, (brand_id,))
    return render_template("catalog.html", brands=brands, active_brand=active_brand, models=models)


@app.get("/models/<int:model_id>")
def model_detail(model_id):
    return show_model(model_id)


@app.get("/models/<int:model_id>/exterior")
def model_exterior(model_id):
    return show_model(model_id, exterior=True)


def show_model(model_id, exterior=False):
    models = run_query(queries.MODEL, (model_id,))
    if not models:
        abort(404)

    trims = []
    colors = []
    if exterior:
        colors = run_query(queries.EXTERIOR_COLORS, (model_id,))
    else:
        trims = run_query(queries.MODEL_TRIMS, (model_id,))

    charging = run_query(queries.CHARGING, (model_id,))
    return render_template(
        "model.html",
        model=models[0],
        trims=trims,
        colors=colors,
        charging=charging,
        exterior=exterior,
    )


def numeric_filter(text, label):
    if not text:
        return None
    # Accept a nonnegative number with up to eight whole digits and two decimal places.
    if not re.fullmatch(r"[0-9]{1,8}(?:\.[0-9]{1,2})?", text):
        raise ValueError(f"Enter a number from 0 to 99,999,999.99 for {label}.")
    return Decimal(text)


@app.get("/listings")
def listings():
    inputs = {
        "max_price": request.args.get("max_price", "").strip(),
        "min_range": request.args.get("min_range", "").strip(),
    }
    try:
        max_price = numeric_filter(inputs["max_price"], "maximum price")
        min_range = numeric_filter(inputs["min_range"], "minimum range")
    except ValueError as error:
        return render_template("listings.html", inputs=inputs, listings=[], error=str(error)), 400

    matches = run_query(queries.LISTINGS, (max_price, min_range))
    return render_template("listings.html", inputs=inputs, listings=matches)


@app.errorhandler(404)
def not_found(_error):
    return render_template(
        "error.html", title="Page unavailable", message="Choose an EV from the model catalog."
    ), 404


@app.errorhandler(mysql.connector.Error)
def database_error(error):
    app.logger.error("MySQL request failed (error code %s)", error.errno)
    return render_template(
        "error.html", title="Database unavailable", message="Check that the CurrentCar MySQL server is running."
    ), 503


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=int(os.environ.get("CURRENTCAR_APP_PORT", "5180")))
