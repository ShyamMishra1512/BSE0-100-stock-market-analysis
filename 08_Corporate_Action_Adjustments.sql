-- 08_Corporate_Action_Adjustments.sql
-- Corporate-action-adjusted price returns
-- Based on retaining all shares received from demergers.

WITH CorporateActions AS (

    SELECT
        'Tata Motors' AS Company,
        834.10 AS Starting_Price,
        265.20 AS Original_Entity_End_Price,
        396.25 AS Distributed_Entity_End_Price,
        1.0 AS Entitlement_Ratio

    UNION ALL

    SELECT
        'ITC',
        488.50,
        265.60,
        167.25,
        0.1
)

SELECT
    Company,
    Starting_Price,
    Original_Entity_End_Price,
    Distributed_Entity_End_Price,
    Entitlement_Ratio,

    ROUND(
        Original_Entity_End_Price
        + (Distributed_Entity_End_Price * Entitlement_Ratio),
        2
    ) AS Combined_End_Value,

    ROUND(
        (Original_Entity_End_Price - Starting_Price)
        * 100.0 / Starting_Price,
        2
    ) AS Raw_Return_Percent,

    ROUND(
        (
            Original_Entity_End_Price
            + (Distributed_Entity_End_Price * Entitlement_Ratio)
            - Starting_Price
        ) * 100.0 / Starting_Price,
        2
    ) AS Adjusted_Return_Percent

FROM CorporateActions;