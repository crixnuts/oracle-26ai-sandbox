-- 03_json_duality_views.sql
-- JSON Relational Duality: relational tables, read/written as JSON documents.
-- Same data, two views: normalized rows OR one JSON document per order.

DROP VIEW  IF EXISTS order_dv;
DROP TABLE IF EXISTS order_items PURGE;
DROP TABLE IF EXISTS orders PURGE;

CREATE TABLE orders (
  order_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer  VARCHAR2(100) NOT NULL
);

CREATE TABLE order_items (
  item_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id  NUMBER NOT NULL REFERENCES orders (order_id),
  product   VARCHAR2(100) NOT NULL,
  qty       NUMBER NOT NULL
);

-- GraphQL-style definition: _id maps to the primary key.
CREATE OR REPLACE JSON RELATIONAL DUALITY VIEW order_dv AS
  orders @insert @update @delete
  {
    _id      : order_id,
    customer,
    items    : order_items @insert @update @delete
    {
      itemId : item_id,
      product,
      qty
    }
  };

-- Insert a whole document; Oracle splits it into rows in both tables.
INSERT INTO order_dv VALUES ('{
  "customer": "Ada",
  "items": [ {"product": "Keyboard", "qty": 1},
             {"product": "Cable",    "qty": 3} ]
}');
COMMIT;

-- Read it back as JSON...
SELECT json_serialize(data PRETTY) FROM order_dv;

-- ...and as plain relational rows.
SELECT o.customer, i.product, i.qty
FROM   orders o JOIN order_items i USING (order_id);

-- Update through the document view; the relational rows change too.
UPDATE order_dv v
SET    data = json_transform(data, SET '$.customer' = 'Ada Lovelace')
WHERE  v.data.customer = 'Ada';
COMMIT;

SELECT customer FROM orders;
