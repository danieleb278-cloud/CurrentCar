<p align="center">
  <img src="docs/CurrentCar_Logo.gif" alt="CurrentCar — Find the EV that fits your life" width="520">
</p>

# CurrentCar

## Find the EV That Fits Your Life.

**Driven by Data | Group 5**

Rutgers University · Master of Business and Science
Data and Data Warehousing · Fall 2026

CurrentCar is a data-driven electric vehicle shopping application demonstrating how consumer research, business requirements, and relational database design can support a consumer-facing website. This class-project prototype lets a shopper browse sample EV models, compare specifications, and filter sample vehicle listings by budget and range.

> **Prototype notice:** CurrentCar is a local demonstration application, not a publicly hosted service. All vehicle, seller, and customer records in the supplied SQL seed data are fictional sample data. The app does not connect to live vehicle inventory.

## The consumer problem

Choosing an electric vehicle means weighing price, driving range, trim, battery capacity, and charging compatibility across many models. CurrentCar brings selected comparison details together and provides a basic budget-and-range search to illustrate how structured data can help a shopper narrow options.

## Project objectives

- Translate consumer shopping needs into business and data requirements.
- Model EV specifications, vehicle listings, shoppers, and preferences in a relational database.
- Demonstrate SQL-backed browsing and filtering in a working Flask application.
- Keep the sample experience clear about its data limitations.

## Implemented in the working prototype

- Browse the sample model catalog and filter by manufacturer.
- View a model’s trims, drivetrain, combined range, and current MSRP.
- Compare battery capacity, maximum AC/DC charging rates, and connector types.
- View exterior colors recorded for a model in the sample vehicle inventory.
- Search available sample listings by maximum asking price and minimum range; results are ordered by asking price.

The prototype does **not** implement customer accounts, saved searches/listings, seller management, new/used vehicle detail pages, or live inventory integrations. Those concepts are represented in the database design but are not exposed as application features.

## Technology

| Area | Technology |
| --- | --- |
| Application | Python 3.13, Flask |
| Database | MySQL Server 8.4.7, SQL |
| Database driver | `mysql-connector-python` |
| User interface | HTML, CSS, Jinja templates |

These are the versions used to test the supplied setup instructions. The dependency ranges are listed in [requirements.txt](requirements.txt).

## Database architecture

[`database.sql`](database.sql) creates the integrated schema `currentcar_demo`, its constraints, and fictional sample rows. The complete proposed design covers four related data areas:

| Data area | Tables | Purpose |
| --- | --- | --- |
| EV catalog and specifications | `MANUFACTURER`, `VEHICLE_MODEL`, `TRIM`, `BATTERY`, `CONNECTOR`, `TRIM_CONNECTOR`, `PRICE` | Organize manufacturers, models, trims, battery/charging specifications, connectors, and time-effective MSRP. |
| Vehicles, sellers, and listings | `VEHICLE`, `VEHICLE_NEW`, `VEHICLE_USED`, `SELLER`, `SELLER_INDIVIDUAL`, `SELLER_DEALERSHIP`, `VEHICLE_LISTING` | Represent vehicle instances, seller types, condition-specific attributes, and listing availability/prices. |
| Customer profiles and preferences | `CUSTOMER`, `SEARCH_PREFERENCE` | Represent shopper profiles and their vehicle, price, commute, charging, and body-style preferences. |
| Saved listings | `SAVED_LISTING` | Relate customers to listings they have saved. |

Core relationships connect a manufacturer to its models, a model to trims, and a trim to a battery and compatible connectors. Vehicle records reference trims; listings reference vehicles and sellers. Customer preferences and saved listings reference customers, with saved listings also referencing a listing.

### Complete design vs. implemented prototype

The schema is broader than the UI. The running pages query the manufacturer/model/trim, price, battery/connector, vehicle-color, and available-listing data. The customer, search-preference, saved-listing, seller-detail, and condition-specific vehicle tables document the integrated database design; the current Flask app does not provide screens or workflows for those areas.

The [editable integrated ERD](docs/CurrentCar_Integrated_ERD.drawio) is included in `docs/`. Its table and field labels contain a few spelling and naming differences from the executable schema; use [`database.sql`](database.sql) as the source of truth for the implemented schema.

<p align="center">
  <img src="docs/CurrentCar_Integrated_ERD.png" alt="Integrated CurrentCar ERD showing the four connected database areas" width="100%">
</p>

## Application screenshots

The screenshots below show the supplied prototype using its sample data.

| Catalog | Models by brand |
| --- | --- |
| ![CurrentCar model catalog showing three sample EV models](screenshots/01-model-catalog.png) | ![CurrentCar catalog filtered to Aster Motors](screenshots/02-models-by-brand.png) |

| Model pricing and charging | Exterior colors |
| --- | --- |
| ![Aster One trim prices, ranges, battery and charging specifications](screenshots/03-model-pricing-and-charging.png) | ![Aster One sample exterior colors and charging specifications](screenshots/04-exterior-colors.png) |

| Budget and range search |
| --- |
| ![Sample listings matching a $40,000 budget and 250-mile minimum range](screenshots/05-budget-and-range-search.png) |

## Short demo

[Watch the 27-second application demo](docs/CurrentCar_Demo.mp4). It shows the sample listing search and model details; it is a local prototype, not a live marketplace.

## Quick Start (Windows)

### Prerequisites

- Windows with PowerShell.
- Python 3.13 (the supplied app was tested with Python 3.13).
- MySQL Server 8.4.7, running locally.
- MySQL Workbench, or another MySQL client able to run the supplied SQL.

### 1. Create and seed the database

Extract the ZIP and open the extracted repository folder (for example, **CurrentCar-main** for the GitHub `main` branch archive). In MySQL Workbench, connect to your local MySQL server with an administrator account. Open [`database.sql`](database.sql) and run the whole file. It creates a database called `currentcar_demo` and loads its sample rows. Run this against a fresh database; the script is not designed to be rerun over an existing `currentcar_demo` schema.

### 2. Create the read-only application account

Open a new query tab in Workbench and run the following statements. Choose your own password and keep it available for the application startup prompt:

```sql
CREATE USER 'currentcar_reader'@'localhost' IDENTIFIED BY 'replace-with-your-password';
GRANT SELECT ON currentcar_demo.* TO 'currentcar_reader'@'localhost';
```

The Flask app only needs `SELECT` access for its current read-only pages. Replace the example password before executing; do not commit a real password.

### 3. Install dependencies and start Flask

Open PowerShell in the folder that contains [`app.py`](app.py). Create the virtual environment, install the requirements, securely enter the database password, and launch the app:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
$password = Read-Host 'CurrentCar database password' -AsSecureString
$env:CURRENTCAR_DB_PASSWORD = [pscredential]::new('currentcar_reader', $password).GetNetworkCredential().Password
.\.venv\Scripts\python.exe app.py
```

Open [http://127.0.0.1:5180/](http://127.0.0.1:5180/) in your browser and leave PowerShell open while using the app. To start it again from a new terminal, run the last three commands above. The password environment variable lasts only for that PowerShell session.

### Local settings

The app reads these environment variables and defaults. Set an override in PowerShell before starting Flask if your local MySQL setup differs.

| Environment variable | Default |
| --- | --- |
| `CURRENTCAR_DB_HOST` | `127.0.0.1` |
| `CURRENTCAR_DB_PORT` | `3306` |
| `CURRENTCAR_DB_NAME` | `currentcar_demo` |
| `CURRENTCAR_DB_USER` | `currentcar_reader` |
| `CURRENTCAR_DB_PASSWORD` | The password entered at startup |
| `CURRENTCAR_APP_PORT` | `5180` |

The app reads environment variables directly; it does not load a `.env` file.

### Try the sample searches

Start with **Aster Motors → Aster One** in the model catalog. Its two sample trims should show MSRPs of **$32,900** and **$39,900**. Open **Exterior colors** to see colors recorded in the sample inventory.

Then go to **Search listings** and enter **40000** for maximum price and **250** for minimum range. The sample data should return two listings: Aster One at **$24,500**, followed by Beacon Crossover at **$32,900**. These are sample asking prices, not live offers.

## Troubleshooting

- **`ModuleNotFoundError` when starting Flask:** Confirm the virtual environment is active through the explicit `.\.venv\Scripts\python.exe` path and rerun the `pip install -r requirements.txt` command.
- **Database unavailable page:** Make sure the MySQL service is running, `currentcar_demo` was created by running the SQL script, and the host/port environment variables match your server.
- **Access denied:** Check the `currentcar_reader` username, host, and password. Recreate or grant the user `SELECT` on `currentcar_demo.*` using a MySQL administrator account.
- **Port already in use:** Set a different `CURRENTCAR_APP_PORT` value in the same PowerShell window before starting the app, then open that port in your browser.
- **Database already exists:** The seed script targets a fresh `currentcar_demo` database. Back up any data before changing or removing an existing database; do not run destructive SQL against data you need.

## Team

**Driven by Data | Group 5** — Rutgers University, Master of Business and Science, Data and Data Warehousing, Fall 2026.

| Contributor | Individual contribution |
| --- | --- |
| Danielle Bosworth | Organized and formatted the final report, bringing the individual submissions together with consistent formatting and continuity. |
| Emily Avila | Set up and tested the database application on macOS, checked catalog/filter/detail behavior and SQL results, and contributed application screenshots and explanations. |
| David Broderick | Built the Flask application using the group’s MySQL database and contributed the application source, sample database, setup instructions, and screenshots. |
| Jessica Clark | Summarized the work from the earlier project parts in the final report. |

These summaries reflect the team’s documented contributions in the [Final Project Report](docs/CurrentCar_Final_Project_Report.docx).

## Future development opportunities

- Implement customer preferences and saved-listing workflows from the proposed schema.
- Add seller and new/used vehicle detail views.
- Add additional shopper filters and vehicle comparisons.
- Reconcile the ERD labels with the executable schema and document design decisions in a final project report.
- Consider a live data source only with appropriate licensing, privacy, and data-quality controls.

## Supplemental project materials

See the [supplemental documentation index](docs/README.md) for the [Application Setup Guide](docs/CurrentCar_Setup_Guide.pdf), [Final Project Report](docs/CurrentCar_Final_Project_Report.docx), [integrated ERD](docs/CurrentCar_Integrated_ERD.drawio) and its [PNG preview](docs/CurrentCar_Integrated_ERD.png), and [application demo](docs/CurrentCar_Demo.mp4). The Final Presentation is not yet available and can be added when finished. Do not include private survey respondent information.

## License

No open-source license is included. Add one only after the group has approved the licensing terms.
