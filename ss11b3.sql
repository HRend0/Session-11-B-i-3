create schema ss11b3;
create table ss11b3.products (
product_id serial primary key,
product_name varchar(100),
stock int,
price numeric(10,2)
);
create table ss11b3.orders (
order_id serial primary key,
customer_name varchar(100),
total_amount numeric(10,2),
created_at timestamp default now()
);
create table ss11b3.order_items (
order_item_id serial primary key,
order_id int references ss11b3.orders(order_id),
product_id int references ss11b3.products(product_id),
quantity int,
subtotal numeric(10,2)
);

insert into ss11b3.products (product_name, stock, price)
values ('iphone 15', 10, 20000000),
('tai nghe airpods', 5, 5000000);

do $$
declare
v_order_id int;
v_stock_p1 int;
v_stock_p2 int;
v_total numeric(10,2) := 0;
begin

select stock into v_stock_p1 from ss11b3.products where product_id = 1;
select stock into v_stock_p2 from ss11b3.products where product_id = 2;

if v_stock_p1 < 2 or v_stock_p2 < 1 then
raise exception 'Không đủ hàng trong kho cho đơn hàng này!';
end if;

insert into ss11b3.orders (customer_name, total_amount) 
values ('Nguyen Van A', 0) returning order_id into v_order_id;

insert into ss11b3.order_items (order_id, product_id, quantity, subtotal)
values (v_order_id, 1, 2, 2 * 20000000);
update ss11b3.products set stock = stock - 2 where product_id = 1;
v_total := v_total + (2 * 20000000);

insert into ss11b3.order_items (order_id, product_id, quantity, subtotal)
values (v_order_id, 2, 1, 1 * 5000000);
update ss11b3.products set stock = stock - 1 where product_id = 2;
v_total := v_total + (1 * 5000000);

update ss11b3.orders set total_amount = v_total where order_id = v_order_id;

raise notice 'Đặt hàng thành công! Đơn hàng ID: %', v_order_id;

exception when others then

raise notice 'Lỗi xảy ra: %. Giao dịch đã bị hủy (ROLLBACK).', sqlerrm;
end $$;

update ss11b3.products set stock = 0 where product_id = 1;

select * from ss11b3.products;
select * from ss11b3.orders;
select * from ss11b3.order_items;