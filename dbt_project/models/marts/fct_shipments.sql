with s as (select * from {{ ref('stg_shipments') }})

select
  {{ generate_surrogate_key(["s.shipment_id"]) }} as shipment_sk,
  s.shipment_id,
  s.order_id,
  s.carrier,
  s.tracking_number,
  s.ship_ts,
  s.delivery_ts,
  s.status,
  s.shipping_cost
from s
