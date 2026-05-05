create database db_btth1_ss10;
use db_btth1_ss10;

create table customers (
	customer_id int primary key auto_increment,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15) not null unique,
    city varchar(100) not null,
    contact_last_name varchar(30) not null
);

insert into customers (customer_name, email, phone, city, contact_last_name)
values
	('Nguyen Van A', 'a@gmail.com', '0123456789', 'nantes', 'Van'),
	('Tran Labrune B', 'b@gmail.com', '0123456769', 'nantes', 'Labrune'),
	('Nguyen Thi C', 'c@gmail.com', '0125456789', 'ha noi', 'Thi'),
	('Luong Van D', 'd@gmail.com', '0123356789', 'hcm', 'Van');
    
    
-- Bước 1: Đo lường hiệu năng ban đầu (Trước khi có Index)
-- Hãy chạy câu lệnh sau trên MySQL Workbench và ghi lại giá trị cost cùng thời gian actual time ở tab Output:
explain analyze
select * 
from customers
where city = 'nantes' and contact_last_name = 'Labrune';
-- '-> Filter: ((customers.contact_last_name = \'Labrune\') and (customers.city = \'nantes\'))  (cost=0.65 rows=1) (actual time=0.0285..0.0318 rows=1 loops=1)\n  
-- -> Table scan on customers  (cost=0.65 rows=4) (actual time=0.0231..0.0275 rows=4 loops=1)\n'
 
 
 -- Bước 2: Tạo chỉ mục đơn (Single Index)
 -- Để tăng tốc độ tìm kiếm theo thành phố, hãy tạo một chỉ mục đơn cho cột city:
 create index idx_city
 on customers (city);
 
 -- Bước 3: Tạo chỉ mục phức hợp (Composite Index)
 -- Dựa trên cú pháp tạo chỉ mục cho 2 cột trong video, bạn hãy tạo một chỉ mục phức hợp có tên là idx_customer_search cho cả hai cột: city và contactLastName.
create index idx_customer_search
on customer (city, contact_last_name);

-- Bước 4: Kiểm tra và So sánh hiệu năng Chạy lại câu lệnh EXPLAIN ANALYZE ở Bước 1.
explain analyze
select * 
from customers
where city = 'nantes' and contact_last_name = 'Labrune'
-- '-> Filter: (customers.contact_last_name = \'Labrune\')  (cost=0.55 rows=0.5) (actual time=0.0574..0.0593 rows=1 loops=1)\n  
--  -> Index lookup on customers using idx_city (city=\'nantes\')  (cost=0.55 rows=2) (actual time=0.0504..0.0543 rows=2 loops=1)\n'

-- so sánh: khi chưa chỉ mục cho cột chúng ta thấy cost=0.65 còn sau khi chỉ mục cho 2 cột thì cost=0.55 
-- >> ta thấy hiệu năng câu lệnh đã được tối ưu 
