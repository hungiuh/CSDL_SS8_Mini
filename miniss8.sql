CREATE DATABASE IF NOT EXISTS QuanLyBanHang;
USE QuanLyBanHang;

-- ========================
-- TẠO BẢNG
-- ========================

CREATE TABLE Customer (
CustomerID INT AUTO_INCREMENT PRIMARY KEY,
FullName VARCHAR(100) NOT NULL,
Gender TINYINT NOT NULL COMMENT '1: Nam, 0: Nu',
BirthDate DATE NOT NULL,
Email VARCHAR(100) NOT NULL UNIQUE,
Phone VARCHAR(15) UNIQUE,
CustomerType VARCHAR(20) DEFAULT 'Thuong'
);

CREATE TABLE Category (
CategoryID INT AUTO_INCREMENT PRIMARY KEY,
CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
ProductID INT AUTO_INCREMENT PRIMARY KEY,
ProductName VARCHAR(100) NOT NULL,
Price DECIMAL(12,2) NOT NULL,
Stock INT NOT NULL DEFAULT 0,
CategoryID INT NOT NULL,
FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE Orders (
OrderID INT AUTO_INCREMENT PRIMARY KEY,
CustomerID INT NOT NULL,
OrderDate DATE NOT NULL,
Status VARCHAR(30),
FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Order_Detail (
OrderID INT,
ProductID INT,
Quantity INT,
UnitPrice DECIMAL(12,2),
PRIMARY KEY (OrderID, ProductID),
FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- ========================
-- PHẦN II - INSERT DATA
-- ========================

INSERT INTO Customer VALUES
(1,'Nguyen Van An',1,'2002-05-10','[an@gmail.com](mailto:an@gmail.com)','0901','VIP'),
(2,'Tran Thi Bich',0,'2001-08-21','[bich@gmail.com](mailto:bich@gmail.com)','0902','Thuong'),
(3,'Le Hoang Minh',1,'2004-01-15','[minh@gmail.com](mailto:minh@gmail.com)','0903','VIP'),
(4,'Pham Thu Ha',0,'2000-12-09','[ha@gmail.com](mailto:ha@gmail.com)','0904','Thuong'),
(5,'Do Quang Huy',1,'2003-03-30','[huy@gmail.com](mailto:huy@gmail.com)','0905','Thuong');

INSERT INTO Category VALUES
(1,'Dien tu'),
(2,'Gia dung'),
(3,'Thoi trang'),
(4,'Sach'),
(5,'My pham');

INSERT INTO Product VALUES
(1,'Tivi Samsung',12000000,10,1),
(2,'Tai nghe Sony',1500000,30,1),
(3,'Noi chien khong dau',2500000,15,2),
(4,'Ao so mi',450000,50,3),
(5,'Sach SQL',180000,100,4),
(6,'Laptop Dell',22000000,8,1);

INSERT INTO Orders VALUES
(1,1,'2025-09-01','Da giao'),
(2,2,'2025-09-02','Da giao'),
(3,3,'2025-09-03','Dang xu ly'),
(4,1,'2025-09-05','Da giao'),
(5,4,'2025-09-06','Da huy');

INSERT INTO Order_Detail VALUES
(1,1,1,12000000),
(1,2,2,1500000),
(2,3,1,2500000),
(3,6,1,22000000),
(4,5,3,180000),
(5,4,1,450000);

update Product
set Price = 20000000
where ProductID = 1;

update Customer
set Email = 'newan@gmail.com'
where CustomerID = 1;

delete from Order_Detail
where OrderID = 1;

select FullName, Email, 
	case 
		when Gender = 1 then 'Nam'
        when Gender = 0 then 'Nu'
	end as 'Giới tính'
from Customer;

select*from Customer
order by year(now()) - year(BirthDate)
limit 3;

select o.OrderID, c.FullName
from Orders o
join Customer c
on o.CustomerID = c.CustomerID;

select c.CategoryName as 'Danh mục', count(p.ProductID) as 'Số lượng SP'
from Category c
join Product p
on c.CategoryID = p.CategoryID
group by c.CategoryID
having count(p.ProductID) >= 1;

select ProductName, Price
from Product
where Price > (
	select avg(Price) from Product);
    
select *
from Customer 
where CustomerID not in (
	select OrderID from Orders);
    
-- Tìm tổng doanh thu theo từng đơn hàng
select c.CategoryName, sum(od.Quantity*od.UnitPrice) as 'doanh_thu'
from Category c
join Product p
on c.CategoryID = p.CategoryID
join Order_Detail od
on p.ProductID = od.ProductID
group by CategoryName
having doanh_thu >(
	select avg(tong_thu)*1.2
	from (
		select p.CategoryID, sum(od.Quantity*od.UnitPrice) as 'tong_thu'
		from Order_Detail od
		join Product p
		on od.ProductID = p.ProductID
		group by CategoryID
	) as temp
);

select p.ProductName, p.Price
from Category c
join Product p
on c.CategoryID = p.CategoryID
where p.Price = (
	select max(p2.Price)
    from Product p2
    where p2.CategoryID = p.CategoryID
); 

select FullName 
from Customer
where CustomerType = 'VIP'
and CustomerID in (
	select CustomerID
    from Orders 
    where OrderID in (
		select OrderID
        from Order_Detail
        where ProductID in ( 
			select ProductID
            from Product
            where CategoryID in (
				select CategoryID
                from Category
                where CategoryName = 'Dien tu'
			)
		)
    )
);