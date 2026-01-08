-- khởi tạo cơ sở dữ liệu
create database studio_management;
use studio_management;


-- phần 1: tạo cấu trúc bảng và chèn dữ liệu


-- 1. tạo bảng creator
create table creator (
    creator_id varchar(5) primary key,
    creator_name varchar(100) not null,
    creator_email varchar(100) not null unique,
    creator_phone varchar(15) not null unique,
    creator_platform varchar(50) not null
);

-- 2. tạo bảng studio
create table studio (
    studio_id varchar(5) primary key,
    studio_name varchar(100) not null,
    studio_location varchar(100) not null,
    hourly_price decimal(10,2) not null,
    studio_status varchar(20) not null
);

-- 3. tạo bảng livesession 
create table livesession (
    session_id int primary key auto_increment,
    creator_id varchar(5) not null,
    studio_id varchar(5) not null,
    session_date date not null,
    duration_hours int not null,
    foreign key (creator_id) references creator(creator_id),
    foreign key (studio_id) references studio(studio_id)
);

-- 4. tạo bảng payment (thanh toán)
create table payment (
    payment_id int primary key auto_increment,
    session_id int not null,
    payment_method varchar(50) not null,
    payment_amount decimal(10,2) not null,
    payment_date date not null,
    foreign key (session_id) references livesession(session_id)
);

-- 5. chèn dữ liệu mẫu
insert into creator (creator_id, creator_name, creator_email, creator_phone, creator_platform) values
('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok'),
('CR02', 'Tran Thi B', 'b@live.com', '0902222222', 'Youtube'),
('CR03', 'Le Minh C', 'c@live.com', '0903333333', 'Facebook'),
('CR04', 'Pham Thi D', 'd@live.com', '0904444444', 'Tiktok'),
('CR05', 'Vu Hoang E', 'e@live.com', '0905555555', 'Shopee live');

insert into studio (studio_id, studio_name, studio_location, hourly_price, studio_status) values
('ST01', 'Studio A', 'Ha Noi', 20.00, 'Available'),
('ST02', 'Studio B', 'HCM', 25.00, 'Available'),
('ST03', 'Studio C', 'Danang', 30.00, 'Booked'),
('ST04', 'Studio D', 'Ha Noi', 22.00, 'Available'),
('ST05', 'Studio E', 'Can Tho', 18.00, 'Maintenance');

insert into livesession (session_id, creator_id, studio_id, session_date, duration_hours) values
(1,'CR01', 'ST01', '2025-05-01', 3),
(2,'CR02', 'ST02', '2025-05-02', 4),
(3,'CR03', 'ST03', '2025-05-03', 2),
(4,'CR01', 'ST04', '2025-05-04', 5),
(5,'CR05', 'ST02', '2025-05-05', 1);

insert into payment (payment_id, session_id, payment_method, payment_amount, payment_date) values
(1,1, 'Cash', 60.00, '2025-05-01'),
(2,2, 'Credit Card', 100.00, '2025-05-02'),
(3,3, 'Bank Transfer', 60.00, '2025-05-03'),
(4,4, 'Credit Card', 110.00, '2025-05-04'),
(5,5, 'Cash', 25.00, '2025-05-05');

-- 6. cập nhật & xóa dữ liệu
-- cập nhật nền tảng cho creator cr03
update creator set creator_platform = 'Youtube' where creator_id = 'CR03';

-- cập nhật studio st05 hoạt động trở lại và giảm giá 10%
update studio 
set studio_status = 'Available', 
    hourly_price = hourly_price * 0.9 
where studio_id = 'ST05';

-- xóa các thanh toán tiền mặt (cash) trước ngày 2025-05-03
delete from payment 
where payment_method = 'Cash' and payment_date < '2025-05-03';



-- phần 2: truy vấn dữ liệu cơ bản


-- 1. liệt kê studio có trạng thái available và giá > 20
select * from studio where studio_status = 'Available' and hourly_price > 20;

-- 2. lấy thông tin creator có nền tảng tiktok
select creator_name, creator_phone from creator where creator_platform = 'Tiktok';

-- 3. danh sách studio sắp xếp theo giá thuê giảm dần
select studio_id, studio_name, hourly_price from studio order by hourly_price desc;

-- 4. lấy 3 payment đầu tiên có phương thức credit card
select * from payment where payment_method = 'Credit Card' limit 3;

-- 5. lấy danh sách creator, bỏ qua 2 người đầu và lấy 2 người tiếp theo
select creator_id, creator_name from creator limit 2 offset 2;



-- phần 3: truy vấn dữ liệu nâng cao


-- 1. danh sách livestream chi tiết gồm: id, tên creator, tên studio, số giờ, tiền thanh toán
select l.session_id, c.creator_name, s.studio_name, l.duration_hours, p.payment_amount
from livesession l
join creator c on l.creator_id = c.creator_id
join studio s on l.studio_id = s.studio_id
join payment p on l.session_id = p.session_id;

-- 2. liệt kê tất cả studio và số lần được sử dụng (kể cả studio chưa thuê)
select s.studio_id, s.studio_name, count(l.session_id) as usage_count
from studio s
left join livesession l on s.studio_id = l.studio_id
group by s.studio_id, s.studio_name;

-- 3. tính tổng doanh thu theo từng phương thức thanh toán
select payment_method, sum(payment_amount) as total_revenue
from payment
group by payment_method;

-- 4. thống kê số session của mỗi creator (chỉ lấy người có từ 2 session trở lên)
select c.creator_name, count(l.session_id) as session_count
from creator c
join livesession l on c.creator_id = l.creator_id
group by c.creator_id, c.creator_name
having count(l.session_id) >= 2;

-- 5. lấy studio có giá thuê cao hơn mức trung bình của tất cả studio
select * from studio 
where hourly_price > (select avg(hourly_price) from studio);

-- 6. hiển thị creator đã từng livestream tại studio b
select distinct c.creator_name, c.creator_email
from creator c
join livesession l on c.creator_id = l.creator_id
join studio s on l.studio_id = s.studio_id
where s.studio_name = 'Studio B';

-- 7. báo cáo tổng hợp thông tin phiên live và thanh toán
select l.session_id, c.creator_name, s.studio_name, p.payment_method, p.payment_amount
from livesession l
join creator c on l.creator_id = c.creator_id
join studio s on l.studio_id = s.studio_id
join payment p on l.session_id = p.session_id;