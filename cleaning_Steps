# Data Cleaning & Feature Engineering: E-Commerce Electronics Dataset (SQL)

## 📌 Project Overview
This project focuses on transforming a messy, unstructured e-commerce data scrap of electronics products into a clean, relational dataset ready for analytical reporting and Power BI dashboards. 

Using advanced **T-SQL** techniques, I successfully handled missing data, parsed highly complex string patterns, and engineered new features to drive business insights.

## 🛠️ Tech Stack & Tools
- **Database Engine:** Microsoft SQL Server (SSMS)
- **Language:** T-SQL
- **Concepts Used:** Common Table Expressions (CTEs), Window Functions (`AVG() OVER`), String Manipulation (`SUBSTRING`, `CHARINDEX`, `REVERSE`), Data Type Casting, Conditonal Logic (`CASE WHEN`).

---

## 🧼 The Challenges & How I Solved Them

### 1. Price Formatting & Range Handling
- **The Problem:** The `price` column contained dollar signs, commas, missing values, and frustrating price ranges formatted as text (e.g., `"$299 through-$349"`).
- **The Solution:** I built a conditional parsing logic using a `CASE WHEN` statement combined with `SUBSTRING`. For price ranges, I extracted both numbers, calculated their mathematical average, and cast the final result to a clean `DECIMAL(10,2)` format.

### 2. Smart Imputation for Missing Prices
- **The Problem:** Several entries had missing (`NULL`) price values.
- **The Solution:** Instead of dropping rows or filling them with static zeroes (which destroys analytical integrity), I used **Window Functions** (`AVG() OVER(PARTITION BY Sub_Category)`) to dynamically calculate the average price of each specific sub-category and automatically impute the missing gaps.

### 3. String Parsing for Ratings and Reviews
- **The Problem:** Customer feedback was trapped inside single paragraphs of text like `"Rated 4.8 out of 5 stars based on 1,234 reviews"`.
- **The Solution:** - Extracted the numeric **Rating Score** by tracking fixed positions relative to the words `"Rated"` and `"out of"`.
  - Isolated the **Review Count** by dynamically calculating the string length between `"based on "` and `" reviews"`, stripping out thousands-separator commas, and converting it to an `INT`.

### 4. Advanced Feature Engineering (Brand & Pack Count)
- **The Problem:** Business managers need to analyze metrics by brand popularity and unit bundles, but this metadata was clumped up inside the product titles.
- **The Solution:** - **Brand Extraction:** Isolated the very first word of the title string to create a standardized `brand_name` column.
  - **Pack/Item Count:** Extracted bulk quantity metrics (e.g., `40-count`, `3-pack`) from the trailing end of strings. To achieve this cleanly without positional errors, I creatively used `REVERSE(title)` to locate the last space of the text dynamically from right-to-left. Non-bulk items default to `1`.

### 5. Categorizing Messy Promotional Discounts
- **The Problem:** The `discount` column was filled with irregular informational notes, marketing tags, and inconsistent cash reductions.
- **The Solution:** Developed classification trees using boolean wildcards (`LIKE '%$%OFF%'`) to evaluate the row and output three clean analytical targets: `has_discount` (Flag), `discount_amount` (Decimal), and `discount_type` (Categorical bins like 'Cash Discount', 'Free Shipping Promotion').

---

## 📈 Final Cleaned Schema
The final engineered production pipeline consolidates all scripts into a highly scannable dataset containing:
- `title` (Standardized Name)
- `Sub_Category` (Grouping)
- `price` (Cleaned & Imputed Currency)
- `brand_name` (Extracted Manufacturer)
- `pack_count` (Extracted Unit Volume)
- `has_discount` (Boolean Indicator)
- `discount_amount` (Standardized Reductions)
- `discount_type` (Categorized Promotions)
- `rating_score` (Numeric Value out of 5.0)
- `review_count` (Numeric Volume of Feedback)

---

## 🚀 How to Run the Script
1. Clone this repository.
2. Open the `cleaned_electronics_data.sql` script in SQL Server Management Studio (SSMS).
3. Execute the script against your raw database setup.
