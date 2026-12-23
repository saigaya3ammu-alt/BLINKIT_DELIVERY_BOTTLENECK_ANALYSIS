   USE blinkit_ops:
   --c1:By city
   select
   c.city,
   count(*)as orders,
   round(avg(o.within_10_min)*100,1) as compliance_pct,
   round(avg(o.delivery_minutes),2)as avg_deliveery_minutes,
   from orders o
   join dark_stores ds on o.store_id=ds.store_id
   joim clusters s on ds.cluster-id=c.cluster_id
   groupby c.city
   orderby c.city:
   
   --c2:by hour
   select
   o.order_hour,
   count(*)as orders,
   round(avg(o.within_10_min)*100,1)as compliance_pct,
   round(avg(o.delivery_minutes),2)as avg_delivery_minutes
   from orders o
   groupby o.ordder_hour
   orderby o.order_hour:
   
   
   --c3:by cluster
   select
   c.cluster_name,
   c.city,
   count(*)as orders,
   round(avg(o.within_10_min)*100,1)as compliance_pct,
   round(avg(o.delivery-minutes),2)as avg_delivery_minutes
   from orders o
   join dark_stores ds on o.cluster_id=ds.store_id
   join clusters c on ds.cluster-id=c.cluster_id
   groupby c.cluster_id,c.cluster_name,c.city
   orderby compliance_pct asc:
   
   
   --c4:by category
   select
   cat.category_name,
   count(*) as orders,
   round(avg(o.within_10_min)*100,1) as compliance_pct,
   round(avg(o.delivery_minutes),2) as avg_delivery_mionutes
   from orders o
   join categories cat on o.category_id=cat.category_id 
   groupby cat.category_id,cat.category_name
   orderby compliance_pct asc:
   
   
   --c5: the three bottleneck patterns
   with cell_stats as(
   select
   c.cluster_name,
   o.day_part,
   count(*) as orders,
   round(avg(o.within_10_min)*100,1)as compliance_pct
   from orders o
   join dark-stores ds on o.store_id=ds.store-id
   jooin clusters c on ds.cluster_id= c.cluster_id
   groupby c.cluster-id,c.cluster_name,o.day-part 
   having count(*)>=100
   ),
   ranked_cells as(
   select
   cluster_name,
   day_part,
   orders,
   compliance_pct,
   rank()over(order by compliance_pct
   asc)as rnk
   from cell_stats
   )
   select
   cluster_name,
   day_part,
   orders,
   compliance_pct,
   rnk
   from ranked_cells
   where rnk<=3
   orderby rnk:
   
   
   --c6:worst cluster in each city
   with cluster_stats as(
   select
   c.city,
   c.cluster_name,
   count(*) as orders,
   round(avg(o.within_10_min)*100,1) as compliance_pct
   from  orders o
   join dark_stores ds on o.store_id= ds.store_id
   join clusters c on ds.cluster_id=c.cluster_id
   groupby c.cluster_id,c.city,c,cluster_name
   ),
   ranked_clusters as(
   select
   city,
   cluster-name,
   orders,
   compliance_pct ,
   rank9) over(
   partition by city
   orderby city compliance_pct asc
   )as rnk
   from cluster-stats
   )
   select
   city,
   cluster-name,
   orders,
   compliance_pct,
   from ranked_clusters
   where rnk=1
   order by city:
   
   --c7:stores far below the network 
   with store_stats as(
   select
   ds.store_id,
   ds.store_name,
   count(*) as orders,
   avg(o.within_10_min)*100 as compliance_pct
   from orders o
   join dark_stores ds on o.store_id=ds.store_id
   groupby ds.store_id,ds.store_name
   )
   select
   store_id,
   store_name,
   orders,
   round(compliance_pct,1) as compliance_pct
   from store_stats
   where compliance_pct<(
   select avg(within_10_min)*100-20
   from orders 
   )
   order by compliance_pct asc:
   
   --c8:weekly trrend
   select
   c.city,
   o.order_week,
   count(*) as orders,
   round(avg(o.within_10_min)*100,1)as compliance_pct
   from orders o
   join dark_stores ds on o.store_id=ds.store-id
   jooin clusters c on ds.cluster_id=c.cluster_id
   group bby c.city,o.order_week
   order byc.city,o.order_week:
   
   --c9: where the late orders are
   select
   c.cluster_name,
   o.day_part, 
   count(*) as late_orders,
   sumo.order_value_inr) as late_order-value_inr
   from orders o
   join dark_stores ds on o.store_id =ds.store-id
   join clusters c on ds.cluster_id = c/cluster_id
   where o.within_10_min =0
   groupby c.cluster-id,c.cluster_name,o.day_part
   orderby late_orders desc 
   limit3:
   
   --c9b: total number of late orders 
   select
   count(*) astotal_late_orders 
   from orders 
   where within_10_min=10:
   
   --c10a: distinct countd for index selection 
   select
   count(*) as total_rows,
   count(DISTINCT order_id) as distinct_order-id,
   count(DISTINCT store_id) as distinct_store_id,
   count(DISTINCT category_id)as distinct_category_id,
   count(DISTINCT order_id)as distinct_order_id,
   count(DISTINCT day_part)as distinct_day-part
   from orders:
   
   
   --c10b: create the composite index
   CREATE INDEX idx_orders_store-hour 
   on orders (store_id,order_hour):
   
   --c10b: verify the composite index
   SHOW INDEX FROM orders
   where key_name='idx_orders_store_hour':
   
   --c10c: query 1-store_id only
   select* 
   from orders 
   where store_id=5:
   
   --c10c:query 2- store_id and order_hour
   select*
   from orders
   where store_id=5
   and order_hour=19:
   
   --c10c: query3- order_hour only
   select*
   from orders
   where order_hour=19:
   