# Milestone 3 design worksheet (complete in your own words)

## Kimball method
1. Business process: identify the operational event and users of the model.
2. Grain: compare one recorded order line against order-level and unit-level alternatives. Explain why (order_id,item_id) is not unique and why tips are separate.
3. Dimensions: customer, restaurant (two roles), menu item, driver, date; decide how to represent status and payment. List verified attributes and rationale.
4. Facts: classify quantity, gross ordered value, unit price, discount, tip and counts. Currency and discount semantics are unconfirmed; retain NULLs.

## ERD and DDL
Draw a central order-line fact and separate order fact sharing dimensions. Label keys, cardinalities, order ID as DD, and date-effective customer keys. Match DDL to actual marts. Source row IDs in the loader are stable for this exact input ordering only.

## SCD
Choose tracked attributes and justify them. Design a controlled change example using a copy of the source, not fabricated historical data. The initial snapshot does not reconstruct past geography. Explain how pre-snapshot facts are assigned a baseline profile and how later events use dated versions. Avoid silently rewriting old fact keys.

## dbt implementation
Complete staging for the other four sources, then intermediate header consistency checks, duplicate flags, dimension models and facts. Add a snapshot, test valid intervals and one current version per natural key. Add at least eight meaningful annotated tests including a singular SQL test. Validate against earlier benchmarks.

## Analytical queries
Write three queries against completed marts: rank city frequency; cumulative monthly delivered gross value with and without quantity 99; compare cuisine monthly values using LAG. Use a complete calendar where necessary. For each: actual result, validation, business interpretation, recommendation and limitation.

## Q&A and evolution
Refer to Milestone 1 page 19 Observation 1, Observation 2, Observation 3, Prediction; and Milestone 2 Design Lens Reflection and Evolution Note 1. Compare postal_areas flattening and direct fact dimension links; discuss costs as well as benefits. Explain lifetime value as an aggregate at customer/time grain rather than an additive transaction attribute. Write your own reflections.
