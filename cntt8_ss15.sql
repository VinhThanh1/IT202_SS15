CREATE DATABASE IF NOT EXISTS rikkeifood_db;
USE rikkeifood_db;


-- 2. Xóa bảng cũ nếu tồn tại (Xóa theo thứ tự ngược lại của khóa ngoại để tránh lỗi ràng buộc)
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS foods;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS users;


-- =========================================================================
-- THỰC THỂ 1: USERS (Người dùng)
-- =========================================================================
CREATE TABLE users (
                      user_id INT AUTO_INCREMENT,
                      full_name VARCHAR(100) NOT NULL,
                      email VARCHAR(100) NOT NULL,
                      phone VARCHAR(15) NOT NULL,
                      wallet_balance DECIMAL(10, 2) DEFAULT 0.00,
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,


                      CONSTRAINT pk_users PRIMARY KEY (user_id),
                      CONSTRAINT uq_user_email UNIQUE (email),
                      CONSTRAINT chk_user_wallet CHECK (wallet_balance >= 0)
);

-- =========================================================================
-- THỰC THỂ 2: RESTAURANTS (Cửa hàng / Nhà hàng)
-- =========================================================================
CREATE TABLE restaurants (
                            restaurant_id INT AUTO_INCREMENT,
                            restaurant_name VARCHAR(150) NOT NULL,
                            address VARCHAR(255) NOT NULL,
                            rating DECIMAL(2, 1) DEFAULT 5.0,
                            is_active TINYINT(1) DEFAULT 1,


                            CONSTRAINT pk_restaurants PRIMARY KEY (restaurant_id),
                            CONSTRAINT chk_restaurant_rating CHECK (rating >= 0.0 AND rating <= 5.0)
);


-- =========================================================================
-- THỰC THỂ 3: FOODS (Món ăn)
-- =========================================================================
CREATE TABLE foods (
                      food_id INT AUTO_INCREMENT,
                      restaurant_id INT NOT NULL,
                      food_name VARCHAR(150) NOT NULL,
                      price DECIMAL(10, 2) NOT NULL,
                      stock_quantity INT DEFAULT 99,
                      is_available TINYINT(1) DEFAULT 1,


                      CONSTRAINT pk_foods PRIMARY KEY (food_id),
   -- Nếu nhà hàng bị xóa, xóa luôn các món ăn của nhà hàng đó (ON DELETE CASCADE)
                      CONSTRAINT fk_foods_restaurants FOREIGN KEY (restaurant_id)
                          REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
                      CONSTRAINT chk_food_price CHECK (price > 0),
                      CONSTRAINT chk_food_stock CHECK (stock_quantity >= 0)
);


-- =========================================================================
-- THỰC THỂ 4: ORDERS (Đơn hàng)
-- =========================================================================
CREATE TABLE orders (
                       order_id INT AUTO_INCREMENT,
                       user_id INT NOT NULL,
                       restaurant_id INT NOT NULL,
                       total_amount DECIMAL(10, 2) NOT NULL,
                       order_status ENUM('PENDING', 'PREPARING', 'SHIPPING', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
						order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       CONSTRAINT pk_orders PRIMARY KEY (order_id),
   -- Khóa ngoại liên kết tới người dùng mua hàng
                       CONSTRAINT fk_orders_users FOREIGN KEY (user_id)
                           REFERENCES users(user_id),
   -- Khóa ngoại liên kết tới nhà hàng. Nếu nhà hàng bị xóa, giữ lại đơn hàng để đối soát (ON DELETE RESTRICT)
                       CONSTRAINT fk_orders_restaurants FOREIGN KEY (restaurant_id)
                           REFERENCES restaurants(restaurant_id) ON DELETE RESTRICT,
                       CONSTRAINT chk_order_amount CHECK (total_amount >= 0)
);

INSERT INTO users (full_name, email, phone, wallet_balance) VALUES
                                                               ('Nguyen Van A', 'vana@gmail.com', '0912345678', 500000.00),
                                                               ('Tran Thi B', 'thib@gmail.com', '0923456789', 120000.00),
                                                               ('Le Van C', 'vanc@gmail.com', '0934567890', 0.00),
                                                               ('Pham Minh D', 'minhd@gmail.com', '0945678901', 250000.00),
                                                               ('Hoang Thi E', 'thie@gmail.com', '0956789012', 1050000.00),
                                                               ('Vu Hoang F', 'hoangf@gmail.com', '0967890123', 50000.00),
                                                               ('Do Thi G', 'thig@gmail.com', '0978901234', 320000.00),
                                                               ('Bui Van H', 'vanh@gmail.com', '0989012345', 75000.00),
                                                               ('Dang Thi I', 'thii@gmail.com', '0990123456', 0.00),
                                                               ('Ngo Van K', 'vank@gmail.com', '0901234567', 1500000.00);

-- Chèn dữ liệu cho bảng RESTAURANTS (10 nhà hàng)
INSERT INTO restaurants (restaurant_name, address, rating, is_active) VALUES
                                                                         ('Bun Cha Obama', '24 Le Van Huu, Hai Ba Trung, Ha Noi', 4.8, 1),
																		('Phở Thìn Bờ Hồ', '61 Dinh Tien Hoang, Hoan Kiem, Ha Noi', 4.5, 1),
                                                                         ('Com Tam Cali', '123 Nguyen Hue, Quan 1, TP HCM', 4.2, 1),
                                                                         ('Pizza Hut Cầu Giấy', '222 Xuan Thuy, Cau Giay, Ha Noi', 4.0, 1),
                                                                         ('Gà Rán KFC Kim Mã', '102 Kim Ma, Ba Dinh, Ha Noi', 4.1, 1),
                                                                         ('Bánh Mì Huỳnh Hoa', '26 Le Thi Rieng, Quan 1, TP HCM', 4.9, 1),
                                                                         ('Trà Sữa DingTea', '88 Tran Dai Nghia, Hai Ba Trung, Ha Noi', 3.9, 1),
                                                                         ('Sushi Kei', 'Tầng 3 Aeon Mall Long Bien, Ha Noi', 4.4, 1),
                                                                         ('Lẩu Phan', '7 Đào Duy Anh, Dong Da, Ha Noi', 4.3, 1),
                                                                         ('Cơm Niêu Sài Gòn', '59 Ho Xuan Huong, Quan 3, TP HCM', 4.6, 1);


-- Chèn dữ liệu cho bảng FOODS (10 món ăn phân bổ ở các nhà hàng)
INSERT INTO foods (restaurant_id, food_name, price, stock_quantity, is_available) VALUES
                                                                                     (1, 'Bún Chả Đặc Biệt', 60000.00, 50, 1),
                                                                                     (1, 'Nem Cua Bể', 20000.00, 100, 1),
                                                                                     (2, 'Phở Bò Tái Lăn', 55000.00, 30, 1),
                                                                                     (3, 'Cơm Tấm Sườn Bì Chả', 65000.00, 40, 1),
                                                                                     (4, 'Pizza Hải Sản Cỡ Vừa', 189000.00, 15, 1),
                                                                                     (5, 'Combo Gà Rán 2 Miếng', 89000.00, 60, 1),
                                                                                     (6, 'Bánh Mì Thập Cẩm', 58000.00, 120, 1),
                                                                                     (7, 'Trà Sữa Trân Châu Ô Long', 45000.00, 200, 1),
                                                                                     (9, 'Buffet Lẩu Bò 199k', 199000.00, 80, 1),
                                                                                     (10, 'Cơm Niêu Đập', 75000.00, 25, 1);

--  Chèn dữ liệu cho bảng ORDERS (10 đơn hàng giả lập các tình huống)
INSERT INTO orders (user_id, restaurant_id, total_amount, order_status) VALUES
                                                                           (1, 1, 140000.00, 'COMPLETED'), -- User 1 mua ở nhà hàng 1 (2 bún chả + 1 nem)
                                                                           (1, 4, 189000.00, 'SHIPPING'),  -- User 1 mua tiếp đơn thứ hai ở nhà hàng 4
                                                                           (2, 2, 55000.00, 'COMPLETED'),  -- User 2 mua phở
                                                                           (4, 3, 65000.00, 'PREPARING'),  -- User 4 đơn đang chuẩn bị
                                                                           (5, 6, 116000.00, 'COMPLETED'), -- User 5 mua 2 bánh mì Huỳnh Hoa
                                                                           (5, 9, 398000.00, 'COMPLETED'), -- User 5 đi ăn lẩu với bạn
                                                                           (7, 7, 45000.00, 'PENDING'),    -- User 7 đang chờ duyệt trà sữa
                                                                           (8, 5, 89000.00, 'CANCELLED'),  -- User 8 hủy đơn gà rán
                                                                           (10, 10, 150000.00, 'COMPLETED'),-- User 10 mua 2 phần cơm niêu
                                                                           (10, 1, 60000.00, 'PENDING');   -- User 10 đặt thêm bún chả

select * from foods where is_available = 1;

select * from restaurants 
where rating >= 4.5
order by rating desc;

select * from users
where wallet_balance > 200000
order by wallet_balance desc;

select * from orders
where order_status = 'PENDING'
order by order_date desc
limit 5;

select count(restaurant_id) as total
from restaurants
where is_active = 1;

/* phần 4: bài tập truy vấn nâng cao & logic nghiệp vụ */
/* mục a: truy vấn nâng cao (join, group by, subquery) */
/* bài 1: thống kê doanh thu theo từng nhà hàng */

select 
    r.restaurant_id,
    r.restaurant_name,
    count(o.order_id) as total_orders,
    sum(o.total_amount) as total_revenue
from restaurants r
join orders o 
    on r.restaurant_id = o.restaurant_id
where o.order_status = 'COMPLETED'
group by r.restaurant_id, r.restaurant_name
order by total_revenue desc;


/* bài 2: tìm khách hàng vip chi tiêu nhiều nhất */

select 
    u.user_id,
    u.full_name,
    u.email,
    sum(o.total_amount) as total_spent
from users u
join orders o
    on u.user_id = o.user_id
group by u.user_id, u.full_name, u.email
order by total_spent desc
limit 3;


/* bài 3: tìm các món ăn có giá cao hơn mức giá trung bình */

select *
from foods
where price > (
    select avg(price)
    from foods
);


/* bài 4: tìm nhà hàng chưa có đơn hàng nào */

select 
    r.restaurant_id,
    r.restaurant_name,
    r.address
from restaurants r
left join orders o
    on r.restaurant_id = o.restaurant_id
where o.order_id is null;


/* mục b: thủ tục lưu trữ (stored procedure) */

/* bài 5: procedure lấy danh sách món ăn của một nhà hàng */

delimiter $$

create procedure get_foods_by_restaurant(
    in p_restaurant_id int
)
begin
    select 
        food_id,
        food_name,
        price,
        stock_quantity,
        is_available
    from foods
    where restaurant_id = p_restaurant_id;
end $$

delimiter ;

/* gọi procedure */
call get_foods_by_restaurant(1);


/* bài 6: procedure nạp tiền vào ví điện tử */

delimiter $$

create procedure deposit_wallet(
    in p_user_id int,
    inout p_amount decimal(10,2)
)
begin
    declare v_current_balance decimal(10,2);

    select wallet_balance
    into v_current_balance
    from users
    where user_id = p_user_id;

    update users
    set wallet_balance = wallet_balance + p_amount
    where user_id = p_user_id;

    set p_amount = v_current_balance + p_amount;
end $$

delimiter ;

/* gọi procedure */
set @new_balance = 100000;

call deposit_wallet(1, @new_balance);

select @new_balance as updated_balance;


/* mục c: kích hoạt (trigger) */

/* bài 7: tự động khóa món ăn khi tồn kho bằng 0 */

delimiter $$

create trigger trg_auto_unavailable_food
before update on foods
for each row
begin
    if new.stock_quantity = 0 then
        set new.is_available = 0;
    end if;
end $$

delimiter ;

/* test */
update foods
set stock_quantity = 0
where food_id = 1;


/* bài 8: ngăn tạo đơn hàng khi ví không đủ tiền */

delimiter $$

create trigger trg_check_wallet_before_order
before insert on orders
for each row
begin
    declare v_wallet decimal(10,2);

    select wallet_balance
    into v_wallet
    from users
    where user_id = new.user_id;

    if v_wallet < new.total_amount then
        signal sqlstate '45000'
        set message_text = 'so du vi khong du de tao don hang';
    end if;
end $$

delimiter ;

/* test */
insert into orders(user_id, restaurant_id, total_amount)
values (3, 1, 100000);


/* mục d: giao dịch và toàn vẹn dữ liệu (transaction) */

/* bài 9: xử lý thanh toán đơn hàng tự động */

delimiter $$

create procedure process_order_payment(
    in p_order_id int
)
begin
    declare v_user_id int;
    declare v_total_amount decimal(10,2);
    declare v_wallet decimal(10,2);

    declare exit handler for sqlexception
    begin
        rollback;
    end;

    start transaction;

    select 
        user_id,
        total_amount
    into 
        v_user_id,
        v_total_amount
    from orders
    where order_id = p_order_id;

    select wallet_balance
    into v_wallet
    from users
    where user_id = v_user_id;

    if v_wallet < v_total_amount then
        signal sqlstate '45000'
        set message_text = 'so du khong du de thanh toan';
    end if;

    update users
    set wallet_balance = wallet_balance - v_total_amount
    where user_id = v_user_id;

    update orders
    set order_status = 'COMPLETED'
    where order_id = p_order_id;

    commit;
end $$

delimiter ;

/* test */
call process_order_payment(10);