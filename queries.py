"""SQL for the CurrentCar pages. The connector fills in the %s placeholders."""

BRANDS = """
SELECT m.Manufacturer_ID, m.Manufacturer_Name
FROM MANUFACTURER AS m
ORDER BY m.Manufacturer_Name
"""

# All brands uses a blank filter. MAX shows the highest range across a model's trims.
MODELS = """
SELECT vm.Model_ID, m.Manufacturer_Name, vm.Model_Name, vm.Model_Year, vm.Body_Type,
       MAX(t.Combined_Range_Estimate) AS Max_Range
FROM MANUFACTURER AS m
JOIN VEHICLE_MODEL AS vm ON vm.Manufacturer_ID = m.Manufacturer_ID
LEFT JOIN `TRIM` AS t ON t.Model_ID = vm.Model_ID
WHERE m.Manufacturer_ID = COALESCE(%s, m.Manufacturer_ID)
GROUP BY vm.Model_ID, m.Manufacturer_Name, vm.Model_Name, vm.Model_Year, vm.Body_Type
ORDER BY m.Manufacturer_Name, vm.Model_Name, vm.Model_Year DESC
"""

MODEL = """
SELECT vm.Model_ID, m.Manufacturer_ID, m.Manufacturer_Name,
       vm.Model_Name, vm.Model_Year, vm.Body_Type
FROM VEHICLE_MODEL AS vm
JOIN MANUFACTURER AS m ON m.Manufacturer_ID = vm.Manufacturer_ID
WHERE vm.Model_ID = %s
"""

# Pick the newest price that is in effect today for each trim.
MODEL_TRIMS = """
SELECT t.Trim_ID, t.Trim_Name, t.Drivetrain, t.Combined_Range_Estimate,
       (SELECT p.MSRP
        FROM PRICE AS p
        WHERE p.Trim_ID = t.Trim_ID
          AND p.Effective_Start_Date <= CURRENT_DATE()
          AND (p.Effective_End_Date IS NULL OR p.Effective_End_Date >= CURRENT_DATE())
        ORDER BY p.Effective_Start_Date DESC, p.Price_ID DESC
        LIMIT 1) AS MSRP
FROM `TRIM` AS t
WHERE t.Model_ID = %s
ORDER BY MSRP IS NULL, MSRP, t.Trim_ID
"""

EXTERIOR_COLORS = """
SELECT DISTINCT v.Exterior_Color
FROM VEHICLE AS v
JOIN `TRIM` AS t ON t.Trim_ID = v.Trim_ID
WHERE t.Model_ID = %s
  AND v.Exterior_Color IS NOT NULL
  AND TRIM(v.Exterior_Color) <> ''
ORDER BY v.Exterior_Color
"""

# Combine the connector names for a trim into one table cell.
CHARGING = """
SELECT t.Trim_Name, b.Battery_Name, b.Capacity_kWh, b.Max_AC_Charging_kW,
       b.Max_DC_Charging_kW,
       (SELECT GROUP_CONCAT(c.Connector_Name ORDER BY c.Connector_Name SEPARATOR ', ')
        FROM TRIM_CONNECTOR AS tc
        JOIN CONNECTOR AS c ON c.Connector_ID = tc.Connector_ID
        WHERE tc.Trim_ID = t.Trim_ID) AS Connectors
FROM `TRIM` AS t
JOIN BATTERY AS b ON b.Battery_ID = t.Battery_ID
WHERE t.Model_ID = %s
ORDER BY t.Trim_ID
"""

# COALESCE uses the row's own price or range when a search field is blank.
LISTINGS = """
SELECT m.Manufacturer_Name, vm.Model_ID, vm.Model_Name, vm.Model_Year,
       t.Trim_Name, l.Asking_Price, t.Combined_Range_Estimate,
       v.Vehicle_Condition, l.Listing_Location
FROM VEHICLE_LISTING AS l
JOIN VEHICLE AS v ON v.VIN = l.VIN
JOIN `TRIM` AS t ON t.Trim_ID = v.Trim_ID
JOIN VEHICLE_MODEL AS vm ON vm.Model_ID = t.Model_ID
JOIN MANUFACTURER AS m ON m.Manufacturer_ID = vm.Manufacturer_ID
WHERE l.Listing_Status = 'Available'
  AND l.Asking_Price <= COALESCE(%s, l.Asking_Price)
  AND t.Combined_Range_Estimate >= COALESCE(%s, t.Combined_Range_Estimate)
ORDER BY l.Asking_Price, l.Listing_ID
"""
