WITH CleanedPriceStage1 AS (
    SELECT 
        *,
        CAST(
            CASE
                WHEN price LIKE '%through%' THEN (
                   TRY_CAST(REPLACE(REPLACE(SUBSTRING(REPLACE(price, 'through-', 'through'), 1, CHARINDEX('through', REPLACE(price, 'through-', 'through')) - 1), '$', ''), ',', '') AS DECIMAL(10,2)) +
                   TRY_CAST(REPLACE(REPLACE(SUBSTRING(REPLACE(price, 'through-', 'through'), CHARINDEX('through', REPLACE(price, 'through-', 'through')) + 7, LEN(price)), '$', ''), ',', '') AS DECIMAL(10,2))
                ) / 2 
                ELSE
                   TRY_CAST(REPLACE(REPLACE(price, '$', ''), ',', '') AS DECIMAL(10,2))
            END AS DECIMAL(10,2)
        ) AS basic_cleaned_price
    FROM [dbo].[ElectronicsData]
),
PriceWithAverages AS (
    SELECT 
        *,
        AVG(basic_cleaned_price) OVER(PARTITION BY Sub_Category) AS sub_cat_avg_price
    FROM CleanedPriceStage1
)
SELECT 
    -- 1. Original Columns
    title,
    Sub_Category,
    
    
    -- 2. Cleaned Price (Imputed with Sub-Category Average if NULL)
    CAST(
        ROUND(
            ISNULL(basic_cleaned_price, sub_cat_avg_price), 
            2
        ) AS DECIMAL(10,2)
    ) AS cleaned_price,

    -- 3. Brand Extraction
    CASE 
        WHEN CHARINDEX(' ', title) > 0 
        THEN SUBSTRING(title, 1, CHARINDEX(' ', title) - 1)
        ELSE title
    END AS brand_name,

    -- 4. Pack Count Extraction
    CAST(
        CASE 
            WHEN (title LIKE '%-[0-9]%count' OR title LIKE '% [0-9]%count') 
                 AND CHARINDEX('count', LOWER(title)) > (LEN(title) - CHARINDEX(' ', REVERSE(title)) + 2) THEN
                TRY_CAST(
                    SUBSTRING(
                        title,
                        LEN(title) - CHARINDEX(' ', REVERSE(title)) + 2,
                        CHARINDEX('count', LOWER(title)) - (LEN(title) - CHARINDEX(' ', REVERSE(title)) + 2) - 1
                    ) AS INT
                )
            WHEN (title LIKE '%-[0-9]%pack' OR title LIKE '% [0-9]%pack') 
                 AND CHARINDEX('pack', LOWER(title)) > (LEN(title) - CHARINDEX(' ', REVERSE(title)) + 2) THEN
                TRY_CAST(
                    SUBSTRING(
                        title,
                        LEN(title) - CHARINDEX(' ', REVERSE(title)) + 2,
                        CHARINDEX('pack', LOWER(title)) - (LEN(title) - CHARINDEX(' ', REVERSE(title)) + 2) - 1
                    ) AS INT
                )
            ELSE 1 
        END AS INT
    ) AS pack_count,

    -- 5. Discount Analytics Columns
    CASE 
        WHEN discount IS NULL THEN 0
        WHEN discount = 'No Discount' THEN 0
        WHEN discount LIKE 'Price valid through %' AND discount NOT LIKE '%OFF%' THEN 0
        WHEN discount LIKE 'Special Event%' AND discount NOT LIKE '%OFF%' THEN 0
        WHEN discount LIKE 'Free Shipping%' THEN 0
        ELSE 1
    END AS has_discount,

    CAST(
        CASE 
            WHEN discount LIKE '%$%OFF%' THEN 
                TRY_CAST(
                    REPLACE(
                        SUBSTRING(
                            discount, 
                            CHARINDEX('$', discount, CHARINDEX('OFF', discount) - 15) + 1, 
                            CHARINDEX('OFF', discount) - (CHARINDEX('$', discount, CHARINDEX('OFF', discount) - 15) + 1)
                        ),
                        ',', ''
                    ) AS DECIMAL(10,2)
                )
            WHEN discount LIKE '%$%OFF' THEN
                TRY_CAST(REPLACE(SUBSTRING(discount, CHARINDEX('$', discount) + 1, CHARINDEX('OFF', discount) - CHARINDEX('$', discount) - 1), ',', '') AS DECIMAL(10,2))
            ELSE 0.00 
        END AS DECIMAL(10,2)
    ) AS discount_amount,

    CASE 
        WHEN discount IS NULL THEN 'No Discount'
        WHEN discount = 'No Discount' THEN 'No Discount'
        WHEN discount LIKE '%After % OFF%' OR discount LIKE '%After % OFF' THEN 'Cash Discount'
        WHEN discount LIKE '%Free Shipping%' THEN 'Free Shipping Promotion'
        WHEN discount LIKE 'Price valid through%' THEN 'Date-Bound Regular Price'
        WHEN discount LIKE 'Special Event%' THEN 'Special Event Pricing'
        ELSE 'Other'
    END AS discount_type,

    -- 6. Rating Analytics Columns
    ISNULL(
        CAST(
            CASE 
                WHEN rating IS NULL OR rating = 'No Reviews' THEN NULL
                WHEN rating LIKE 'Rated % out of 5%' THEN 
                    TRY_CAST(
                        SUBSTRING(
                            rating, 
                            7, 
                            CHARINDEX(' out of', rating) - 7
                        ) AS DECIMAL(3,1)
                    )
                ELSE NULL 
            END AS DECIMAL(3,1)
        ), 
        0.0
    ) AS rating_score,

    CAST(
        CASE 
            WHEN rating IS NULL OR rating = 'No Reviews' THEN 0
            WHEN rating LIKE '%based on % reviews%' THEN 
                TRY_CAST(
                    REPLACE(
                        SUBSTRING(
                            rating, 
                            CHARINDEX('based on ', rating) + 9, 
                            CHARINDEX(' reviews', rating) - (CHARINDEX('based on ', rating) + 9)
                        ),
                        ',', ''
                    ) AS INT
                )
            ELSE 0 
        END AS INT
    ) AS review_count

FROM PriceWithAverages;
