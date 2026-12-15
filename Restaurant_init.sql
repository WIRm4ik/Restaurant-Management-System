CREATE DATABASE Restaurant;
GO

USE Restaurant;
GO

CREATE TABLE Roles (
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(200) NOT NULL,
    Email NVARCHAR(200) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    RoleID INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
);
GO

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(500)
);
GO

CREATE TABLE Dishes (
    DishID INT IDENTITY(1,1) PRIMARY KEY,
    DishName NVARCHAR(150) NOT NULL,
    Description NVARCHAR(500),
    Price DECIMAL(10,2) NOT NULL,
    CategoryID INT NOT NULL,
    IsAvailable BIT NOT NULL DEFAULT 1,
    CONSTRAINT CK_Dishes_Price CHECK (Price >= 0),
    CONSTRAINT FK_Dishes_Categories FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO

CREATE TABLE RestaurantTables (
    TableID INT IDENTITY(1,1) PRIMARY KEY,
    TableNumber INT NOT NULL UNIQUE,
    Seats INT NOT NULL,
    TableStatus NVARCHAR(30) NOT NULL DEFAULT N'Свободен',
    CONSTRAINT CK_RestaurantTables_Seats CHECK (Seats > 0),
    CONSTRAINT CK_RestaurantTables_Status CHECK (TableStatus IN (N'Свободен', N'Занят', N'Недоступен'))
);
GO

CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    TableID INT NOT NULL,
    ReservationDate DATETIME2 NOT NULL,
    GuestCount INT NOT NULL,
    ReservationStatus NVARCHAR(30) NOT NULL DEFAULT N'Ожидает подтверждения',
    Comment NVARCHAR(500),
    CONSTRAINT CK_Reservations_GuestCount CHECK (GuestCount > 0),
    CONSTRAINT CK_Reservations_Status CHECK (ReservationStatus IN (N'Ожидает подтверждения', N'Подтверждена', N'Отменена', N'Завершена')),
    CONSTRAINT FK_Reservations_Users FOREIGN KEY (CustomerID) REFERENCES Users(UserID),
    CONSTRAINT FK_Reservations_Tables FOREIGN KEY (TableID) REFERENCES RestaurantTables(TableID)
);
GO

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    TableID INT NOT NULL,
    WaiterID INT NOT NULL,
    CustomerID INT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    OrderStatus NVARCHAR(30) NOT NULL DEFAULT N'Новый',
    CONSTRAINT CK_Orders_Status CHECK (OrderStatus IN (N'Новый', N'Готовится', N'Готов', N'Оплачен', N'Отменён')),
    CONSTRAINT FK_Orders_Tables FOREIGN KEY (TableID) REFERENCES RestaurantTables(TableID),
    CONSTRAINT FK_Orders_Waiter FOREIGN KEY (WaiterID) REFERENCES Users(UserID),
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (CustomerID) REFERENCES Users(UserID)
);
GO

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    DishID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    CONSTRAINT FK_OrderItems_Dishes FOREIGN KEY (DishID) REFERENCES Dishes(DishID)
);
GO

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PaymentStatus NVARCHAR(30) NOT NULL DEFAULT N'Оплачен',
    CONSTRAINT CK_Payments_Amount CHECK (Amount >= 0),
    CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN (N'Наличные', N'Карта', N'Онлайн')),
    CONSTRAINT CK_Payments_Status CHECK (PaymentStatus IN (N'Ожидает оплаты', N'Оплачен', N'Возврат')),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);
GO

INSERT INTO Roles (RoleName) VALUES
(N'Администратор'),
(N'Официант'),
(N'Клиент');
GO

