-- Dropping tables having the most dependencies
DROP TABLE DeliveryOrder;
DROP TABLE PickupOrder;
DROP TABLE PhoneOrder;
DROP TABLE WalkInOrder;
GO

DROP TABLE QOrderMenuItem;
DROP TABLE QIngredientOrder;
DROP TABLE IngredientOrder;
GO

DROP TABLE DriverPayInfo;
DROP TABLE InStorePay;
DROP TABLE DriverPay;
GO

DROP TABLE DriverShiftInfo;
DROP TABLE DriverShift;
DROP TABLE InShopShift;
GO

DROP TABLE StaffPayment;
DROP TABLE PayPeriod;
GO

DROP TABLE QIngredientMenuItem;
DROP TABLE IngredientPrice;
GO

-- Dropping tables which have foreign keys but also being referenced

DROP TABLE DriverInfo;
DROP TABLE Driver;
DROP TABLE ShiftInfo;
GO



DROP TABLE MenuItem;
DROP TABLE Ingredient;
DROP TABLE Supplier;
GO
-- Dropping tables having least dependencies or that are not referenced anymore
DROP TABLE OrderOnly;
GO

DROP TABLE InStore;
GO

DROP TABLE OrderPayRecord;
DROP TABLE Staff;
DROP TABLE Customer;
GO



-- Creating Customer Table
CREATE TABLE Customer (
	customerId CHAR(10) PRIMARY KEY,
	firstName VARCHAR(20) NOT NULL,
	lastName VARCHAR(20) NOT NULL,
	Address VARCHAR(200) NOT NULL,
	phoneNumber VARCHAR(10) NOT NULL,
	isHoax VARCHAR(10) DEFAULT 'unverified',
	CHECK(isHoax IN ('verified', 'unverified')) -- Ensuring isHoax only contains specified values
);
GO

-- Creating Staff Table with relevant staff information
CREATE TABLE Staff (
	StaffId CHAR (10) PRIMARY KEY,
	TaxFileNo CHAR (10) UNIQUE,
	FirstName VARCHAR (50),
	Surname VARCHAR (50),
	Phone CHAR (10),
	Description VARCHAR(50),
	Address VARCHAR(50),
	StaffStatus VARCHAR(10) DEFAULT 'active', -- Status of the staff (active/inactive)
	CHECK(StaffStatus IN ('active', 'inactive')),
	AcName VARCHAR(50), 
	BSB CHAR (50), 
	AcNo CHAR (50) 
);
GO

-- Creating Driver Table with staffId as a foreign key
CREATE TABLE Driver (
	RatePerDelivery FLOAT,
	StaffId CHAR (10) PRIMARY KEY,
	FOREIGN KEY(StaffId) REFERENCES Staff (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);
GO

-- Creating DriverInfo Table to store information specific to drivers
CREATE TABLE DriverInfo (
	DriverLicNo CHAR (10) PRIMARY KEY,
	StaffId CHAR (10),
	FOREIGN KEY(StaffId) REFERENCES Driver (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);
GO

-- Creating InStore Table to store information regarding in-store staff
CREATE TABLE InStore (
	HourlyRate FLOAT,
	StaffId CHAR(10) PRIMARY KEY,
	FOREIGN KEY (StaffId) REFERENCES Staff (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);
GO

-- Creating PayPeriod Table to store payment information per pay period
CREATE TABLE PayPeriod (
	PayPeriodId CHAR (10),
	PayPeriodStartDate DATETIME,
	PayperiodEndDate DATETIME,
	GrossPay FLOAT,
	TaxWithHeld FLOAT,
	TotalAmountPaid FLOAT,
	PaymentDate DATETIME,
	StaffId CHAR (10),
	PRIMARY KEY (PayPeriodId, StaffId),
	FOREIGN KEY(StaffId) REFERENCES Staff (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);
GO


-- Creating StaffPayment Table to record staff payments
CREATE TABLE StaffPayment (
	RecordId CHAR(10) PRIMARY KEY,
	StaffId CHAR(10),
	FOREIGN KEY (StaffId) REFERENCES Staff (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);
GO



-- Creating ShiftInfo Table to store shift information
CREATE TABLE ShiftInfo (
	ShiftNo CHAR (10) PRIMARY KEY,
	StartDateTime DATETIME,
	EndDateTime DATETime	
);
GO

-- Creating DriverShift Table to associate drivers with shifts
CREATE TABLE DriverShift (
	ShiftNo CHAR (10) PRIMARY KEY,
	StaffId CHAR (10),
	FOREIGN KEY(StaffId) REFERENCES Driver (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);
GO

-- Creating DriverShiftInfo Table
CREATE TABLE DriverShiftInfo (
    ShiftNo CHAR(10) PRIMARY KEY,
    NoOfDeliveries CHAR(10),
    others VARCHAR(50),
    FOREIGN KEY(ShiftNo) REFERENCES DriverShift (ShiftNo) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Creating DriverPay Table with relationships to StaffPayment and Staff
CREATE TABLE DriverPay (
    StaffId CHAR(10) PRIMARY KEY,
    PaidDeliveryrate FLOAT,
    DeliveriesPaid CHAR(10),
    RecordId CHAR(10),
    FOREIGN KEY(RecordId) REFERENCES StaffPayment (RecordId) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Creating InShopShift Table and establishing relationships with ShiftInfo and Staff
CREATE TABLE InShopShift (
    NoOfHours FLOAT,
    ShiftNo CHAR(10),
    StaffId CHAR(10),
    others VARCHAR(50),
    FOREIGN KEY(ShiftNo) REFERENCES ShiftInfo (ShiftNo) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(StaffId) REFERENCES Staff (StaffId) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Creating DriverPayInfo Table with foreign keys referencing StaffPayment and Staff
CREATE TABLE DriverPayInfo (
    StaffId CHAR(10) PRIMARY KEY,
    RecordId CHAR(10),
    FOREIGN KEY(RecordId) REFERENCES StaffPayment (RecordId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(StaffId) REFERENCES Staff (StaffId) ON UPDATE NO ACTION
);

GO

-- Creating InStorePay Table, linking records to StaffPayment
CREATE TABLE InStorePay (
    PaidHourlyRate FLOAT,
    HoursPaid FLOAT,
    RecordId CHAR(10),
    StaffId CHAR(10) PRIMARY KEY,
    FOREIGN KEY(RecordId) REFERENCES StaffPayment (RecordId) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Order Payment Record Table
CREATE TABLE OrderPayRecord (
    PaymentApprovalNo VARCHAR(20) PRIMARY KEY,
    TotalAmountDue FLOAT,
    PaymentMethod VARCHAR(20) NOT NULL
);

GO

-- Order Information Table
CREATE TABLE OrderOnly (
    OrderId CHAR(10) PRIMARY KEY,
    OrderDateTime DATETIME2,
    PaymentApprovalNo VARCHAR(20) NOT NULL,
    OrderStatus VARCHAR(10) DEFAULT 'completed',
	CHECK(OrderStatus IN ('completed', 'preparing')),
    CustomerId CHAR(10),
    StaffId CHAR(10),
    FOREIGN KEY(CustomerId) REFERENCES Customer (CustomerId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(StaffId) REFERENCES InStore (StaffId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(PaymentApprovalNo) REFERENCES OrderPayRecord (PaymentApprovalNo) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Menu Item Definitions Table
CREATE TABLE MenuItem(
    ItemCode CHAR(10) PRIMARY KEY,
    Name VARCHAR(20) NOT NULL,
    Size VARCHAR(10) NOT NULL,
    Price FLOAT,
    CurrentSellingPrice FLOAT,
    Description VARCHAR(50)
);

GO

-- Ingredient Details Table
CREATE TABLE Ingredient (
    Ingredientcode CHAR(10) PRIMARY KEY,
    IngredientName VARCHAR(10),
    StockUnit VARCHAR(10),
    Description VARCHAR(10),
    StockLevelAtStockTake FLOAT,
    DateOfLastStock DATETIME,
    SuggestedStockLevel FLOAT,
    RecordLevel FLOAT
);

GO

-- Association Table between Ingredients and Menu Items
CREATE TABLE QIngredientMenuItem (
    Quantity CHAR(10),
    Ingredientcode CHAR(10),
    ItemCode CHAR(10),
    PRIMARY KEY(Quantity, Ingredientcode, ItemCode),
    FOREIGN KEY(ItemCode) REFERENCES MenuItem(ItemCode) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(Ingredientcode) REFERENCES Ingredient (Ingredientcode) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Records the quantity of each Menu Item in an Order
CREATE TABLE QOrderMenuItem (
    OrderId CHAR(10),
    ItemCode CHAR(10),
    Quantity CHAR(10),
    PRIMARY KEY(OrderId, ItemCode, Quantity),
    FOREIGN KEY(OrderId) REFERENCES OrderOnly(OrderId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(ItemCode) REFERENCES MenuItem(ItemCode) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Supplier Information Table
CREATE TABLE Supplier (
    SupplierId CHAR(10) PRIMARY KEY,
    SupplierName VARCHAR(100),
    SupplierPhone CHAR(10),
    SupplierAddress VARCHAR(50),
    SupplierEmail VARCHAR(50)
);

GO



-- Ingredient Pricing Information and Supplier Associations
CREATE TABLE IngredientPrice (
    UnitPrice FLOAT,
    SupplierId CHAR(10),
    Ingredientcode CHAR(10),
    PRIMARY KEY(UnitPrice, SupplierId, Ingredientcode),
    FOREIGN KEY(SupplierId) REFERENCES Supplier(SupplierId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(Ingredientcode) REFERENCES Ingredient(Ingredientcode) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Ingredient Order Information
CREATE TABLE IngredientOrder (
    IngredientOrderNo CHAR(10) PRIMARY KEY,
    DateIssued DATETIME,
    DateSupplied DATETIME,
    Total FLOAT,
    SupplierId CHAR(10),
    Ingredientcode CHAR(10),
    IngredientStatus VARCHAR(10) DEFAULT 'inStock',
    CHECK(IngredientStatus IN ('inStock', 'outOfStock')), 
    Description VARCHAR(50),
    FOREIGN KEY(SupplierId) REFERENCES Supplier(SupplierId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(Ingredientcode) REFERENCES Ingredient(Ingredientcode) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Quantities in each Ingredient Order
CREATE TABLE QIngredientOrder (
    Quantity CHAR(10) PRIMARY KEY,
    IngredientOrderNo CHAR(10),
    Ingredientcode CHAR(10),
    UnitPrice FLOAT,
    FOREIGN KEY(Ingredientcode) REFERENCES Ingredient(Ingredientcode) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(IngredientOrderNo) REFERENCES IngredientOrder(IngredientOrderNo) ON UPDATE NO ACTION
);

GO

-- Details for Walk-in Orders
CREATE TABLE WalkInOrder(
    OrderId CHAR(10) PRIMARY KEY,
    WalkInTime DATETIME2,
    FOREIGN KEY(OrderId) REFERENCES OrderOnly(OrderId) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Details for Phone Orders including the Shift Info
CREATE TABLE PhoneOrder(
    OrderId CHAR(10) PRIMARY KEY,
    timeCallAnswered DATETIME2,
    TimeCallTerminated DATETIME2,
    ShiftNo CHAR(10),
    FOREIGN KEY(OrderId) REFERENCES OrderOnly(OrderId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(ShiftNo) REFERENCES DriverShift(ShiftNo) ON UPDATE NO ACTION
);

GO

-- Information for Pickup Orders linked to Phone Orders
CREATE TABLE PickupOrder(
    OrderId CHAR(10) PRIMARY KEY,
    PickupTime DATETIME2,
    FOREIGN KEY(OrderId) REFERENCES PhoneOrder(OrderId) ON UPDATE CASCADE ON DELETE CASCADE
);

GO

-- Delivery Order Details including related Shift Info
CREATE TABLE DeliveryOrder(
    OrderId CHAR(10) PRIMARY KEY,
    Address VARCHAR(200) NOT NULL,
    DeliveryTime DATETIME2,
    ShiftNo CHAR(10),
    FOREIGN KEY(OrderId) REFERENCES PhoneOrder(OrderId) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY(ShiftNo) REFERENCES DriverShift(ShiftNo) ON UPDATE NO ACTION
);

GO


-- Inserting values into the Customer table
INSERT INTO Customer (customerId, firstName, lastName, Address, phoneNumber, isHoax)
VALUES
('C001', 'John', 'Doe', '123 Main St, City, Country', '1234567890', 'verified'),
('C002', 'Jane', 'Smith', '456 Elm St, City, Country', '0987654321', 'unverified'),
('C003', 'Emily', 'Johnson', '789 Oak St, City, Country', '1122334455', 'verified'),
('C004', 'Michael', 'Brown', '321 Pine St, City, Country', '2233445566', 'unverified'),
('C005', 'Chris', 'Wilson', '654 Maple St, City, Country', '3344556677', 'verified');
GO

-- Inserting values into the Staff table
INSERT INTO Staff (StaffId, TaxFileNo, FirstName, Surname, Phone, Description, Address, AcName, BSB, AcNo)
VALUES
('S001', 'TFN001', 'Alice', 'Williams', '1234567890', 'Driver', '123 Main St', 'Alice Williams', 'BSB001', 'AC001'),
('S002', 'TFN002', 'Bob', 'Taylor', '0987654321', 'Driver', '456 Elm St', 'Bob Taylor', 'BSB002', 'AC002'),
('S003', 'TFN003', 'Charlie', 'Lee', '1122334455', 'Instore', '789 Oak St', 'Charlie Lee', 'BSB003', 'AC003'),
('S004', 'TFN004', 'David', 'Clark', '2233445566', 'Driver', '321 Pine St', 'David Clark', 'BSB004', 'AC004'),
('S005', 'TFN005', 'Ella', 'Lewis', '3344556677', 'Driver', '654 Maple St', 'Ella Lewis', 'BSB005', 'AC005'),
('S006', 'TFN006', 'Fiona', 'Johnson', '1234432110', 'Instore', '770 Pine St', 'Fiona Johnson', 'BSB006', 'AC006'),
('S007', 'TFN007', 'George', 'Martin', '0987123456', 'Instore', '881 Maple St', 'George Martin', 'BSB007', 'AC007'),
('S008', 'TFN008', 'Hannah', 'White', '1122778899', 'Instore', '992 Oak St', 'Hannah White', 'BSB008', 'AC008'),
('S009', 'TFN009', 'Ian', 'Garcia', '2233665544', 'Instore', '330 Elm St', 'Ian Garcia', 'BSB009', 'AC009');

GO

-- Inserting values into the Driver table
INSERT INTO Driver (RatePerDelivery, StaffId)
VALUES
(10.00, 'S001'), -- Alice Williams
(12.00, 'S002'), -- Bob Taylor
(11.00, 'S004'), -- David Clark
(9.50, 'S005');  -- Ella Lewis
GO


-- Inserting values into the DriverInfo table
INSERT INTO DriverInfo (DriverLicNo, StaffId)
VALUES
('DL001', 'S001'),
('DL002', 'S002'),
('DL004', 'S004'),
('DL005', 'S005');

GO

-- Inserting values into the InStore table
INSERT INTO InStore (HourlyRate, StaffId)
VALUES
(15.00, 'S003'), -- Charlie Lee
(14.50, 'S006'), -- Fiona Johnson
(16.00, 'S007'), -- George Martin
(15.50, 'S008'), -- Hannah White
(14.00, 'S009'); -- Ian Garcia
GO

-- Inserting payroll values into the PayPeriod table
INSERT INTO PayPeriod (PayPeriodId, PayPeriodStartDate, PayperiodEndDate, GrossPay, TaxWithHeld, TotalAmountPaid, PaymentDate, StaffId)
VALUES
('PP01', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1500.00, 300.00, 1200.00, '2023-10-16T00:00:00', 'S001'),
('PP02', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1600.00, 320.00, 1280.00, '2023-10-16T00:00:00', 'S002'),
('PP03', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1400.00, 280.00, 1120.00, '2023-10-16T00:00:00', 'S003'),
('PP04', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1550.00, 310.00, 1240.00, '2023-10-16T00:00:00', 'S004'),
('PP05', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1450.00, 290.00, 1160.00, '2023-10-16T00:00:00', 'S005'),
('PP06', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1480.00, 296.00, 1184.00, '2023-10-16T00:00:00', 'S006'),
('PP07', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1520.00, 304.00, 1216.00, '2023-10-16T00:00:00', 'S007'),
('PP08', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1580.00, 316.00, 1264.00, '2023-10-16T00:00:00', 'S008'),
('PP09', '2023-10-01T00:00:00', '2023-10-15T00:00:00', 1490.00, 298.00, 1192.00, '2023-10-16T00:00:00', 'S009');
GO

-- Inserting values into the StaffPayment table
INSERT INTO StaffPayment (RecordId, StaffId)
VALUES
('REC001', 'S001'),
('REC002', 'S002'),
('REC003', 'S003'),
('REC004', 'S004'),
('REC005', 'S005'),
('REC006', 'S006'),
('REC007', 'S007'),
('REC008', 'S008'),
('REC009', 'S009');

GO

-- Inserting shift details into the ShiftInfo table
INSERT INTO ShiftInfo (ShiftNo, StartDateTime, EndDateTime)
VALUES
('SH001', '2023-10-20T09:00:00', '2023-10-20T17:00:00'),
('SH002', '2023-10-21T09:00:00', '2023-10-21T17:00:00'),
('SH003', '2023-10-22T09:00:00', '2023-10-22T17:00:00'),
('SH004', '2023-10-23T09:00:00', '2023-10-23T17:00:00'),
('SH005', '2023-10-24T09:00:00', '2023-10-24T17:00:00'),
('SH006', '2023-10-25T09:00:00', '2023-10-25T17:00:00'),
('SH007', '2023-10-26T09:00:00', '2023-10-26T17:00:00'),
('SH008', '2023-10-27T09:00:00', '2023-10-27T17:00:00'),
('SH009', '2023-10-28T09:00:00', '2023-10-28T17:00:00');

GO

-- Inserting data into the DriverShift table, linking drivers with their respective shifts
INSERT INTO DriverShift (ShiftNo, StaffId)
VALUES
    ('SH001', 'S001'), -- Assigning Staff S001 to Shift SH001
    ('SH002', 'S002'), -- Assigning Staff S002 to Shift SH002
    ('SH003', 'S004'), -- Assigning Staff S004 to Shift SH003
    ('SH004', 'S005'); -- Assigning Staff S005 to Shift SH004
GO


-- Inserting detailed information about each driver's shift into the DriverShiftInfo table
INSERT INTO DriverShiftInfo (ShiftNo, NoOfDeliveries, others)
VALUES
    ('SH001', '5', 'Details for shift SH01'), -- Inserting shift details for SH001
    ('SH002', '8', 'Details for shift SH02'), -- Inserting shift details for SH002
    ('SH003', '6', 'Details for shift SH03'), -- Inserting shift details for SH003
    ('SH004', '7', 'Details for shift SH04'); -- Inserting shift details for SH004
GO


INSERT INTO DriverPay (StaffId, PaidDeliveryrate, DeliveriesPaid, RecordId)
VALUES
('S001', 10.00, '5', 'REC001'),  -- Alice Williams, 5 deliveries paid at rate $10 each
('S002', 12.00, '8', 'REC002'),  -- Bob Taylor, 8 deliveries paid at rate $12 each
('S004', 11.00, '6', 'REC004'),  -- David Clark, 6 deliveries paid at rate $11 each
('S005', 9.50, '7', 'REC005');   -- Ella Lewis, 7 deliveries paid at rate $9.50 each

GO

-- Inserting records into the InShopShift table
INSERT INTO InShopShift (NoOfHours, ShiftNo, StaffId, others)
VALUES
    (8, 'SH005', 'S003', 'Details for shift SH005'), -- Inserting a record for staff S003
    (8, 'SH006', 'S006', 'Details for shift SH006'), -- Inserting a record for staff S006
    (8, 'SH007', 'S007', 'Details for shift SH007'), -- Inserting a record for staff S007
    (8, 'SH008', 'S008', 'Details for shift SH008'), -- Inserting a record for staff S008
    (8, 'SH009', 'S009', 'Details for shift SH009'); -- Inserting a record for staff S009
GO


-- Inserting records into the DriverPayInfo table
INSERT INTO DriverPayInfo (StaffId, RecordId)
VALUES
    ('S001', 'REC001'), -- Associating staff S001 with record REC001 Alice Williams,
    ('S002', 'REC002'), -- Associating staff S002 with record REC002 Bob Taylor,
    ('S004', 'REC004'), -- Associating staff S004 with record REC004 David Clark,
    ('S005', 'REC005'); -- Associating staff S005 with record REC005 Ella Lewis,
GO


-- Inserting values into the InStorePay table
INSERT INTO InStorePay (PaidHourlyRate, HoursPaid, RecordId, StaffId)
VALUES
(15.00, 80, 'REC003', 'S003'), -- Assuming 80 hours worked in the pay period Charlie Lee
(14.50, 80, 'REC006', 'S006'), -- Assuming 80 hours worked in the pay period Fiona Johnson
(16.00, 80, 'REC007', 'S007'), -- Assuming 80 hours worked in the pay period George Martin
(15.50, 80, 'REC008', 'S008'), -- Assuming 80 hours worked in the pay period Hannah White
(15.50, 80, 'REC009', 'S009'); -- Assuming 80 hours worked in the pay period Hannah White
GO

-- Inserting records into the OrderPayRecord table
INSERT INTO OrderPayRecord (PaymentApprovalNo, TotalAmountDue, PaymentMethod)
VALUES
    ('PAY001', 100.00, 'CreditCard'), -- Inserting a payment record with various details
    ('PAY002', 50.00, 'Cash'),       -- Inserting a payment record with various details
    ('PAY003', 150.00, 'PayPal'),    -- Inserting a payment record with various details
    ('PAY004', 200.00, 'CreditCard');-- Inserting a payment record with various details
GO


-- Inserting values into the OrderOnly table
INSERT INTO OrderOnly (OrderId, OrderDateTime, PaymentApprovalNo, OrderStatus, CustomerId, StaffId)
VALUES
('O001', '2023-10-20T10:00:00', 'PAY001', 'completed', 'C001', 'S003'),
('O002', '2023-10-21T12:00:00', 'PAY002', 'preparing', 'C002', 'S006'),
('O003', '2023-10-22T14:00:00', 'PAY003', 'completed', 'C003', 'S007'),
('O004', '2023-10-23T16:00:00', 'PAY004', 'preparing', 'C004', 'S008');
GO

-- Inserting records into the MenuItem table
INSERT INTO MenuItem (ItemCode, Name, Size, Price, CurrentSellingPrice, Description)
VALUES
    ('MI001', 'Margherita', 'Medium', 8.00, 8.00, 'Classic cheese pizza'), -- Adding a Margherita pizza with item code, size, price, current selling price, and description.
    ('MI002', 'Pepperoni', 'Medium', 9.00, 9.00, 'Pepperoni pizza'), -- Adding a Pepperoni pizza with item code, size, price, current selling price, and description.
    ('MI003', 'Vegetarian', 'Medium', 8.50, 8.50, 'Loaded with veggies'), -- Adding a Vegetarian pizza with item code, size, price, current selling price, and description.
    ('MI004', 'BBQ Chicken', 'Medium', 10.00, 10.00, 'Barbecue chicken pizza'); -- Adding a BBQ Chicken pizza with item code, size, price, current selling price, and description.
GO


-- Inserting records into the Ingredient table
INSERT INTO Ingredient (Ingredientcode, IngredientName, StockUnit, Description, StockLevelAtStockTake, DateOfLastStock, SuggestedStockLevel, RecordLevel)
VALUES
    ('I001', 'Tomato', 'Kg', 'Base', 20, '2023-10-20T00:00:00', 30, 10), -- Adding Tomato as an ingredient with its details like code, unit of measurement, description, and stock details.
    ('I002', 'Cheese', 'Kg', 'Topping', 15, '2023-10-20T00:00:00', 25, 5), -- Adding Cheese as an ingredient with similar details.
    ('I003', 'Pepperoni', 'Kg', 'Topping', 10, '2023-10-20T00:00:00', 20, 5), -- Adding Pepperoni with details, used as a topping.
    ('I004', 'Dough', 'Kg', 'Base', 50, '2023-10-20T00:00:00', 60, 10), -- Adding Dough, essential for making the pizza base.
    ('I005', 'Sauce', 'Kg', 'Sauce', 60, '2023-10-20T00:00:00', 100, 10); -- Adding Sauce, essential for flavor.
GO


-- Inserting relationships between Ingredients and Menu Items into the QIngredientMenuItem table
INSERT INTO QIngredientMenuItem (Quantity, Ingredientcode, ItemCode)
VALUES
    ('200g', 'I001', 'MI001'), -- Associating 200g of Tomato (I001) with Margherita (MI001)
    ('150g', 'I002', 'MI001'), -- Associating 150g of Cheese (I002) with Margherita (MI001)
    ('100g', 'I003', 'MI002'), -- Associating 100g of Pepperoni (I003) with Pepperoni Pizza (MI002)
    ('250g', 'I004', 'MI002'); -- Associating 250g of Dough (I004) with Pepperoni Pizza (MI002)
GO


-- Inserting order details into the QOrderMenuItem table
INSERT INTO QOrderMenuItem (OrderId, ItemCode, Quantity)
VALUES
    ('O001', 'MI001', 1), -- Order O001 includes 1 Margherita
    ('O001', 'MI002', 2), -- Order O001 includes 2 Pepperoni pizzas
    ('O002', 'MI003', 1), -- Order O002 includes 1 Vegetarian pizza
    ('O002', 'MI004', 3); -- Order O002 includes 3 BBQ Chicken pizzas
GO


-- Inserting supplier details into the Supplier table
INSERT INTO Supplier (SupplierId, SupplierName, SupplierPhone, SupplierAddress, SupplierEmail)
VALUES
    ('SP001', 'Fresh Ingredients Co.', '1234567890', '1 Produce St, City, Country', 'contact@freshingredients.co'), -- Supplier of fresh ingredients
    ('SP002', 'Quality Meats', '0987654321', '2 Butcher Ln, City, Country', 'info@qualitymeats.com'), -- Supplier specializing in meats
    ('SP003', 'Dairy Delights', '1122334455', '3 Milk Way, City, Country', 'support@dairydelights.com'), -- Supplier specializing in dairy products
    ('SP004', 'Ocean Fresh', '2223334445', '4 Ocean Ave, City, Country', 'contact@oceanfresh.com'), -- Supplier of seafood
    ('SP005', 'Exotic Fruits', '5556667778', '5 Exotic Ln, City, Country', 'info@exoticfruits.com'); -- Supplier specializing in exotic fruits
GO


-- Inserting unit prices of ingredients from various suppliers into the IngredientPrice table
INSERT INTO IngredientPrice (UnitPrice, SupplierId, Ingredientcode)
VALUES
    (5.00, 'SP001', 'I001'), -- The price per unit of ingredient I001 from supplier SP001 is 5.00
    (10.00, 'SP002', 'I002'), -- The price per unit of ingredient I002 from supplier SP002 is 10.00
    (3.00, 'SP003', 'I003'), -- The price per unit of ingredient I003 from supplier SP003 is 3.00
    (8.00, 'SP004', 'I004'), -- The price per unit of ingredient I004 from supplier SP004 is 8.00
    (12.00, 'SP005', 'I005'); -- The price per unit of ingredient I005 from supplier SP005 is 12.00
GO


-- Inserting records of ingredient orders into the IngredientOrder table
INSERT INTO IngredientOrder (IngredientOrderNo, DateIssued, DateSupplied, Total, SupplierId, Ingredientcode, Description)
VALUES
    ('IO001', '2023-10-20T09:00:00', '2023-10-21T09:00:00', 50.00, 'SP001', 'I001', 'Order for Fresh Tomatoes'),
    ('IO002', '2023-10-20T10:00:00', '2023-10-21T10:00:00', 100.00, 'SP002', 'I002', 'Order for Chicken Breasts'),
    ('IO003', '2023-10-20T11:00:00', '2023-10-21T11:00:00', 24.00, 'SP003', 'I003', 'Order for Milk'),
    ('IO004', '2023-10-20T12:00:00', '2023-10-21T12:00:00', 40.00, 'SP004', 'I004', 'Order for Fish'),
    ('IO005', '2023-10-20T13:00:00', '2023-10-21T13:00:00', 60.00, 'SP005', 'I005', 'Order for Exotic Fruits');
GO


INSERT INTO QIngredientOrder (Quantity, IngredientOrderNo, Ingredientcode, UnitPrice)
VALUES
(7, 'IO001', 'I001', 5.00), -- Inserting a record with a quantity of 7, linked to order IO001 and ingredient I001, with a unit price of 5.00
(3, 'IO002', 'I002', 10.00), -- Inserting a record with a quantity of 3, linked to order IO002 and ingredient I002, with a unit price of 10.00
(8, 'IO003', 'I003', 3.00), -- Inserting a record with a quantity of 8, linked to order IO003 and ingredient I003, with a unit price of 3.00
(4, 'IO004', 'I004', 8.00), -- Inserting a record with a quantity of 4, linked to order IO004 and ingredient I004, with a unit price of 8.00
(5, 'IO005', 'I005', 12.00); -- Inserting a record with a quantity of 5, linked to order IO005 and ingredient I005, with a unit price of 12.00
GO


INSERT INTO WalkInOrder(OrderId, WalkInTime)
VALUES 
('O001', '2023-10-20T11:30:00'), -- Inserting a walk-in order with OrderId O001 and WalkInTime at 11:30 on 2023-10-20
('O002', '2023-10-20T12:00:00'), -- Inserting a walk-in order with OrderId O002 and WalkInTime at 12:00 on 2023-10-20
('O003', '2023-10-20T12:30:00'); -- Inserting a walk-in order with OrderId O003 and WalkInTime at 12:30 on 2023-10-20
GO



-- Inserting a record into the PhoneOrder table
INSERT INTO PhoneOrder(OrderId, timeCallAnswered, TimeCallTerminated, ShiftNo)
VALUES 
('O004', '2023-10-20T13:00:00', '2023-10-20T13:05:00', 'SH001'); 
GO


-- Inserting records into the PickupOrder table with OrderId and corresponding PickupTime
INSERT INTO PickupOrder(OrderId, PickupTime)
VALUES 
('O004', '2023-10-20T13:00:00');
GO



-- Inserting a delivery order with details such as OrderId, Address, DeliveryTime, and ShiftNo
INSERT INTO DeliveryOrder(OrderId, Address, DeliveryTime, ShiftNo)
VALUES 
('O004', '789 Pine St, City, Country', '2023-10-20T16:00:00', 'SH001');
GO




-- Q.1 For an instore staff with id number xxx, print his/her first name, last name, and hourly payment rate.

SELECT s.FirstName,      -- Select the FirstName column from the Staff table
       s.Surname,       -- Select the Surname column from the Staff table
       i.HourlyRate     -- Select the HourlyRate column from the InStore table
FROM Staff s            -- Staff table as the main table and assign it an alias 's'
JOIN InStore i          -- Perform an inner join with the InStore table, assign it an alias 'i'
  ON s.StaffId = i.StaffId -- Define the join condition to match rows with the same StaffId
WHERE s.StaffId = 'S003'; -- Filter the results to only include the row where StaffId is 'S003'




--Q.2 List all the shift details of a delivery staff with first name xxx and last name ttt between date yyy and zzz

SELECT ds.ShiftNo,  -- Select the ShiftNo column from the Staff table
	si.StartDateTime,  -- Select the StartDateTime column from the Staff table
	si.EndDateTime	-- Select the EndDateTime column from the Staff table
FROM Staff s -- Staff table as the main table and assign it an alias 's'
JOIN Driver d ON s.StaffId = d.StaffId -- Joining the Driver table where the StaffId matches.
JOIN DriverShift ds ON d.StaffId = ds.StaffId -- Joining the DriverShift table where the StaffId matches.
JOIN ShiftInfo si ON ds.ShiftNo = si.ShiftNo -- Joining the ShiftInfo table where the ShiftNo matches.
WHERE s.FirstName = 'Alice' AND s.Surname = 'Williams'  -- Filtering the results to only include records for Alice Williams.
AND si.StartDateTime >= '2023-10-20T09:00:00' AND si.EndDateTime <= '2023-10-28T17:00:00'; -- Filtering to include only shifts that fall within the specified date and time range.


--Q.3 List all the order details of the orders that are made by a walk-in customer with first name xxx and last name ttt between date yyy and zzz.

SELECT o.OrderId, 
	o.OrderDateTime
FROM Customer c -- Customer table as the main table and assign it an alias 'c'
JOIN OrderOnly o ON c.CustomerId = o.CustomerId -- Joining the OrderOnly table where the CustomerId matches.
JOIN WalkInOrder wo ON o.OrderId = wo.OrderId -- Joining the WalkInOrder table where the OrderId matches.
WHERE c.firstName = 'John' AND c.lastName = 'Doe' -- Filtering the results to only include records for Jhon Doe.
AND wo.WalkInTime BETWEEN '2023-10-20T00:00:00' AND '2023-10-20T23:59:59'; -- Filtering to include only WalkInTime that fall within the specified date and time range.


--Q.4 List the names of the menu items that are ordered in the current year. Note the current year is the current year that is decided by the system.

SELECT DISTINCT mi.Name -- Select distinct Menu Item Name from Name colum in MenuItem 
FROM MenuItem mi -- From the MenuItem table, assigning it an alias of mi.
JOIN QOrderMenuItem qomi ON mi.ItemCode = qomi.ItemCode -- Joining the QOrderMenuItem table where ItemCodes match, assign an alias of qomi.
JOIN OrderOnly oo ON qomi.OrderId = oo.OrderId -- Joining with OrderOnly where OrderIds match, assign an alias of oo.
WHERE YEAR(oo.OrderDateTime) = YEAR(GETDATE()); -- Values where the it matches the current year.


--Q.5 List the name(s) of the ingredient(s) that was/were supplied by the supplier with supplier ID xxx on date yyy.

SELECT i.IngredientName -- Select IngredientName column in Ingredient Table
FROM Ingredient i -- From the Ingredient table, assigning it an alias of i.
JOIN IngredientOrder io ON i.IngredientCode = io.IngredientCode -- Joining with IngredientOrder where IngredientCode match, assign an alias of io.
WHERE io.SupplierId = 'SP001' AND CONVERT(DATE, io.DateSupplied) = '2023-10-21'; -- Filtering to include Specific SupplierId that fall on specified date.

