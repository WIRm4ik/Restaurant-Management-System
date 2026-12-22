CREATE TABLE Roles (
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(200) NOT NULL,
    Phone NVARCHAR(30),
    Email NVARCHAR(200) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    RoleID INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsActive BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
);

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(500)
);

CREATE TABLE Dishes (
    DishID INT IDENTITY(1,1) PRIMARY KEY,
    DishName NVARCHAR(150) NOT NULL UNIQUE,
    Description NVARCHAR(500),
    Price DECIMAL(10,2) NOT NULL,
    CategoryID INT NOT NULL,
    IsAvailable BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE RestaurantTables (
    TableID INT IDENTITY(1,1) PRIMARY KEY,
    TableNumber INT NOT NULL UNIQUE,
    Seats INT NOT NULL,
    TableStatus NVARCHAR(30) NOT NULL DEFAULT N'Свободен'
);

CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    TableID INT NOT NULL,
    ReservationDate DATETIME2 NOT NULL,
    GuestCount INT NOT NULL,
    ReservationStatus NVARCHAR(30) NOT NULL DEFAULT N'Ожидает подтверждения',
    Note NVARCHAR(500),
    FOREIGN KEY (CustomerID) REFERENCES Users(UserID),
    FOREIGN KEY (TableID) REFERENCES RestaurantTables(TableID)
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1001,1) PRIMARY KEY,
    TableID INT NOT NULL,
    WaiterID INT NOT NULL,
    CustomerID INT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    OrderStatus NVARCHAR(30) NOT NULL DEFAULT N'Новый',
    FOREIGN KEY (TableID) REFERENCES RestaurantTables(TableID),
    FOREIGN KEY (WaiterID) REFERENCES Users(UserID),
    FOREIGN KEY (CustomerID) REFERENCES Users(UserID)
);

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    DishID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (DishID) REFERENCES Dishes(DishID)
);

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentDate DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PaymentStatus NVARCHAR(30) NOT NULL DEFAULT N'Оплачен',
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

INSERT INTO Roles (RoleName) VALUES
(N'Администратор'),
(N'Официант'),
(N'Клиент'),(N'Менеджер');

CREATE TABLE RawOrders (
    OrderNumber INT,
    CreatedAt DATETIME2,
    CustomerName NVARCHAR(200),
    CustomerEmail NVARCHAR(200),
    CustomerPhone NVARCHAR(30),
    WaiterName NVARCHAR(200),
    WaiterEmail NVARCHAR(200),
    TableNumber INT,
    DishName NVARCHAR(150),
    CategoryName NVARCHAR(100),
    Price DECIMAL(10,2),
    Quantity INT,
    PaymentMethod NVARCHAR(30),
    PaymentStatus NVARCHAR(30)
);

INSERT INTO RawOrders VALUES
(1001,'2026-12-10T12:15:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Маргарита',N'Пицца',650,1,N'Карта',N'Оплачен'),
(1001,'2026-12-10T12:15:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Кола',N'Напитки',150,2,N'Карта',N'Оплачен'),
(1002,'2026-12-10T13:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Цезарь',N'Салаты',420,1,N'Наличные',N'Оплачен'),
(1002,'2026-12-10T13:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Лимонад',N'Напитки',180,2,N'Наличные',N'Оплачен'),
(1003,'2026-12-10T14:20:00',N'Алексей Сидоров',N'alex@mail.com',N'+7-900-333-33-33',N'Пётр Петров',N'petr@restaurant.com',3,N'Бургер',N'Основные блюда',520,2,N'Онлайн',N'Оплачен'),
(1003,'2026-12-10T14:20:00',N'Алексей Сидоров',N'alex@mail.com',N'+7-900-333-33-33',N'Пётр Петров',N'petr@restaurant.com',3,N'Картофель фри',N'Закуски',220,1,N'Онлайн',N'Оплачен'),
(1004,'2026-12-10T15:10:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Паста Карбонара',N'Основные блюда',490,1,N'Карта',N'Ожидает оплаты'),
(1004,'2026-12-10T15:10:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Вода',N'Напитки',100,1,N'Карта',N'Ожидает оплаты'),
(1005,'2026-12-10T17:30:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Пепперони',N'Пицца',720,1,N'Карта',N'Оплачен'),
(1005,'2026-12-10T17:30:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Кола',N'Напитки',150,1,N'Карта',N'Оплачен'),
(1006,'2026-12-10T18:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Чизкейк',N'Десерты',300,2,N'Наличные',N'Оплачен'),
(1006,'2026-12-10T18:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Кофе',N'Напитки',190,2,N'Наличные',N'Оплачен'),
(1007,'2026-12-10T19:40:00',N'Дмитрий Волков',N'dmitry@mail.com',N'+7-900-555-55-55',N'Пётр Петров',N'petr@restaurant.com',5,N'Бургер',N'Основные блюда',520,1,N'Онлайн',N'Возврат'),
(1007,'2026-12-10T19:40:00',N'Дмитрий Волков',N'dmitry@mail.com',N'+7-900-555-55-55',N'Пётр Петров',N'petr@restaurant.com',5,N'Картофель фри',N'Закуски',220,1,N'Онлайн',N'Возврат'),
(1008,'2026-12-10T20:25:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Цезарь',N'Салаты',420,1,N'Карта',N'Оплачен'),
(1008,'2026-12-10T20:25:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Лимонад',N'Напитки',180,1,N'Карта',N'Оплачен');

INSERT INTO Users (FullName, Phone, Email, PasswordHash, RoleID)
SELECT DISTINCT CustomerName, CustomerPhone, CustomerEmail, N'$2b$10$XLVni0aQqdFZZH7GU53X2etrG.nYnw/MY1yx30FVk5s/8tSvzRmGS', RoleID
FROM RawOrders
CROSS JOIN Roles
WHERE RoleName = N'Клиент';

INSERT INTO Users (FullName, Email, PasswordHash, RoleID)
SELECT DISTINCT WaiterName, WaiterEmail, N'$2b$10$6ma4zaBYph4zPOkOYpyvc.m7bL6ZXWqGBgOZqWmkOvtRlwXnqWj/.', RoleID
FROM RawOrders
CROSS JOIN Roles
WHERE RoleName = N'Официант';

INSERT INTO Categories (CategoryName)
SELECT DISTINCT CategoryName
FROM RawOrders;

INSERT INTO Dishes (DishName, Price, CategoryID)
SELECT DISTINCT r.DishName, r.Price, c.CategoryID
FROM RawOrders r
JOIN Categories c ON c.CategoryName = r.CategoryName;

INSERT INTO RestaurantTables (TableNumber, Seats)
VALUES (1,2),(2,4),(3,4),(4,6),(5,4);

SET IDENTITY_INSERT Orders ON;

INSERT INTO Orders (OrderID, TableID, WaiterID, CustomerID, CreatedAt, OrderStatus)
SELECT DISTINCT r.OrderNumber,t.TableID,w.UserID,c.UserID,r.CreatedAt,
 CASE r.PaymentStatus WHEN N'Оплачен' THEN N'Оплачен' WHEN N'Возврат' THEN N'Отменён' ELSE N'Новый' END
FROM RawOrders r
JOIN RestaurantTables t ON t.TableNumber=r.TableNumber
JOIN Users w ON w.Email=r.WaiterEmail
JOIN Users c ON c.Email=r.CustomerEmail;

SET IDENTITY_INSERT Orders OFF;

INSERT INTO OrderItems (OrderID,DishID,Quantity,UnitPrice)
SELECT o.OrderID,d.DishID,r.Quantity,r.Price FROM RawOrders r
JOIN Orders o ON o.OrderID=r.OrderNumber
JOIN Dishes d ON d.DishName=r.DishName;

INSERT INTO Payments (OrderID, Amount, PaymentMethod, PaymentStatus,PaymentDate)
SELECT OrderNumber,SUM(Price*Quantity),PaymentMethod,PaymentStatus,CreatedAt FROM RawOrders
GROUP BY OrderNumber,PaymentMethod,PaymentStatus,CreatedAt;

DROP TABLE RawOrders;

INSERT INTO Users (FullName,Email,PasswordHash,RoleID)
SELECT N'Антон Орлов',N'admin@restaurant.com',N'$2b$10$duFK31AqLI/yap05Pe9frOW.CKnj8Khef069Fi25Guscp/C3sFsBW',RoleID FROM Roles WHERE RoleName=N'Администратор';
INSERT INTO Users (FullName,Email,PasswordHash,RoleID)
SELECT N'Алина Белова',N'manager@restaurant.com',N'$2b$10$KGJauz3FT0xmFzM/s.NHpOnCmOu289uSzeIDODFNXWRQLHCVTjlPm',RoleID FROM Roles WHERE RoleName=N'Менеджер';

UPDATE RestaurantTables SET TableStatus=N'Занят' WHERE TableNumber=4;
INSERT INTO Reservations
(CustomerID, TableID, ReservationDate, GuestCount, ReservationStatus, Note)
SELECT u.UserID, t.TableID, v.ReservationDate,
       v.GuestCount, v.ReservationStatus, v.Note
FROM (VALUES
    (N'ivan@mail.com',3,CAST('2026-12-11T19:00:00' AS DATETIME2),2,N'Подтверждена',N'Столик у окна'),
    (N'maria@mail.com',5,CAST('2026-12-12T18:30:00' AS DATETIME2),4,N'Ожидает подтверждения',N'День рождения'),
    (N'elena@mail.com',2,CAST('2026-12-13T20:00:00' AS DATETIME2),3,N'Отменена',N'Изменились планы')
) v(CustomerEmail,TableNumber,ReservationDate,GuestCount,ReservationStatus,Note)
JOIN Users u ON u.Email = v.CustomerEmail
JOIN RestaurantTables t ON t.TableNumber = v.TableNumber;
UPDATE Dishes SET Description=N'Моцарелла, томаты и свежий базилик' WHERE DishName=N'Маргарита';
UPDATE Dishes SET Description=N'Пикантная салями, моцарелла и томатный соус' WHERE DishName=N'Пепперони';
UPDATE Dishes SET Description=N'Говядина, чеддер, овощи и фирменный соус' WHERE DishName=N'Бургер';
UPDATE Dishes SET Description=N'Спагетти с беконом, сыром и чёрным перцем' WHERE DishName=N'Паста Карбонара';
UPDATE Dishes SET Description=N'Салат, курица, пармезан и хрустящие гренки' WHERE DishName=N'Цезарь';
UPDATE Dishes SET Description=N'Капучино на двойном эспрессо' WHERE DishName=N'Кофе';
UPDATE Dishes SET Description=N'Домашний лимонад со льдом и цитрусами' WHERE DishName=N'Лимонад';
UPDATE Dishes SET Description=N'Охлаждённая кола, 330 мл' WHERE DishName=N'Кола';
UPDATE Dishes SET Description=N'Питьевая вода без газа, 500 мл' WHERE DishName=N'Вода';
UPDATE Dishes SET Description=N'Золотистый картофель с морской солью' WHERE DishName=N'Картофель фри';
UPDATE Dishes SET Description=N'Сливочный сыр на песочной основе' WHERE DishName=N'Чизкейк';
