-- Table: dim_customer
CREATE TABLE dim_customer(customer_key VARCHAR, customer_id INTEGER, first_name VARCHAR, last_name VARCHAR, zip VARCHAR, city VARCHAR, state VARCHAR, loyalty_tier VARCHAR, signup_date DATE, effective_date TIMESTAMP, expiration_date TIMESTAMP, is_current BOOLEAN);

-- Table: dim_restaurant
CREATE TABLE dim_restaurant(restaurant_key VARCHAR, restaurant_id INTEGER, restaurant_name VARCHAR, cuisine VARCHAR, zip VARCHAR, city VARCHAR, state VARCHAR, commission_rate DECIMAL(5,4), is_active INTEGER);

-- Table: dim_driver
CREATE TABLE dim_driver(driver_key VARCHAR, driver_id INTEGER, driver_name VARCHAR, vehicle_type VARCHAR, region VARCHAR, hire_date DATE, status VARCHAR);

-- Table: dim_menu_item
CREATE TABLE dim_menu_item(menu_item_key VARCHAR, item_id INTEGER, item_name VARCHAR, item_category VARCHAR, base_price DECIMAL(10,2), catalog_restaurant_id INTEGER, catalog_restaurant_name VARCHAR, catalog_cuisine VARCHAR);

-- Table: dim_date
CREATE TABLE dim_date(date_key INTEGER, full_date DATE, year_number BIGINT, quarter_number BIGINT, month_number BIGINT, month_name VARCHAR, day_number BIGINT, day_name VARCHAR, is_weekend BOOLEAN);

-- Table: fct_orders
CREATE TABLE fct_orders(order_key VARCHAR, order_id INTEGER, order_datetime TIMESTAMP, customer_key VARCHAR, restaurant_key VARCHAR, driver_key VARCHAR, date_key INTEGER, payment_method VARCHAR, order_status VARCHAR, tip DECIMAL(10,2), order_line_count BIGINT, gross_ordered_value DECIMAL(38,2), unusual_quantity_count BIGINT, order_count INTEGER, is_baseline_customer_attribution BOOLEAN);

-- Table: fct_order_lines
CREATE TABLE fct_order_lines(order_line_key VARCHAR, source_row_id BIGINT, order_id INTEGER, line_number BIGINT, customer_key VARCHAR, restaurant_key VARCHAR, catalog_restaurant_key VARCHAR, menu_item_key VARCHAR, driver_key VARCHAR, date_key INTEGER, order_status VARCHAR, payment_method VARCHAR, quantity INTEGER, unit_price DECIMAL(10,2), gross_ordered_value DECIMAL(12,2), discount DECIMAL(10,2), line_count INTEGER, source_customer_city VARCHAR, is_unusual_quantity BOOLEAN, is_restaurant_mismatch BOOLEAN, is_customer_city_mismatch BOOLEAN, is_before_customer_signup BOOLEAN, is_before_driver_hire BOOLEAN, is_discount_missing BOOLEAN, is_duplicate_record BOOLEAN, is_baseline_customer_attribution BOOLEAN);
