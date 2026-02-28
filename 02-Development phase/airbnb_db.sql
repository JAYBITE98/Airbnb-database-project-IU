-- ============================================
-- Airbnb Database – Complete Schema and Data
-- Final version – all tables, all inserts
-- Course: DLBDSPBDM01
-- Student: Folorunso Julius Falana
-- Matriculation: 92133907
-- ============================================

SET FOREIGN_KEY_CHECKS = 0;

-- Drop tables in reverse order of dependencies
DROP TABLE IF EXISTS Notification;
DROP TABLE IF EXISTS Dispute;
DROP TABLE IF EXISTS Message;
DROP TABLE IF EXISTS Review;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS PaymentMethod;
DROP TABLE IF EXISTS Booking;
DROP TABLE IF EXISTS BookingStatus;
DROP TABLE IF EXISTS PricingRule;
DROP TABLE IF EXISTS Availability;
DROP TABLE IF EXISTS Photo;
DROP TABLE IF EXISTS PropertyAmenity;
DROP TABLE IF EXISTS Amenity;
DROP TABLE IF EXISTS Property;
DROP TABLE IF EXISTS CancellationPolicy;
DROP TABLE IF EXISTS PropertyType;
DROP TABLE IF EXISTS Location;
DROP TABLE IF EXISTS VerificationDocument;
DROP TABLE IF EXISTS User;
DROP TABLE IF EXISTS Role;

-- ============================================
-- Table: Role
-- ============================================
CREATE TABLE Role (
    RoleID INT AUTO_INCREMENT PRIMARY KEY,
    RoleName VARCHAR(50) NOT NULL UNIQUE,
    Description VARCHAR(255),
    Permissions JSON
);

-- ============================================
-- Table: User
-- ============================================
CREATE TABLE User (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    RoleID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    ProfilePic VARCHAR(255),
    JoinDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    VerifiedStatus BOOLEAN DEFAULT FALSE,
    LastLogin DATETIME,
    FOREIGN KEY (RoleID) REFERENCES Role(RoleID)
);

-- ============================================
-- Table: VerificationDocument
-- ============================================
CREATE TABLE VerificationDocument (
    DocumentID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT NOT NULL,
    DocumentType VARCHAR(50) NOT NULL,
    DocumentNumber VARCHAR(100),
    DocumentURL VARCHAR(255) NOT NULL,
    Status VARCHAR(20) DEFAULT 'Pending',
    SubmittedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    VerifiedDate DATETIME,
    VerifiedBy INT,
    ExpiryDate DATE,
    RejectionReason VARCHAR(255),
    FOREIGN KEY (UserID) REFERENCES User(UserID),
    FOREIGN KEY (VerifiedBy) REFERENCES User(UserID)
);

-- ============================================
-- Table: Location
-- ============================================
CREATE TABLE Location (
    LocationID INT AUTO_INCREMENT PRIMARY KEY,
    Address VARCHAR(255),
    City VARCHAR(100) NOT NULL,
    State VARCHAR(100),
    Country VARCHAR(100) NOT NULL,
    PostalCode VARCHAR(20),
    Latitude DECIMAL(10,8),
    Longitude DECIMAL(11,8)
);

-- ============================================
-- Table: PropertyType
-- ============================================
CREATE TABLE PropertyType (
    TypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT,
    Category VARCHAR(50)
);

-- ============================================
-- Table: CancellationPolicy
-- ============================================
CREATE TABLE CancellationPolicy (
    PolicyID INT AUTO_INCREMENT PRIMARY KEY,
    PolicyName VARCHAR(100) NOT NULL,
    Description TEXT,
    CancellationDeadline INT,
    RefundPercentage DECIMAL(5,2)
);

-- ============================================
-- Table: Property
-- ============================================
CREATE TABLE Property (
    PropertyID INT AUTO_INCREMENT PRIMARY KEY,
    HostID INT NOT NULL,
    TypeID INT NOT NULL,
    LocationID INT NOT NULL,
    PolicyID INT NOT NULL,
    Title VARCHAR(200) NOT NULL,
    Description TEXT,
    Bedrooms INT NOT NULL CHECK (Bedrooms >= 0),
    Bathrooms DECIMAL(3,1) NOT NULL CHECK (Bathrooms >= 0),
    MaxGuests INT NOT NULL CHECK (MaxGuests >= 0),
    SquareFeet INT,
    BasePrice DECIMAL(10,2) NOT NULL CHECK (BasePrice >= 0),
    CleaningFee DECIMAL(10,2) DEFAULT 0,
    SecurityDeposit DECIMAL(10,2) DEFAULT 0,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (HostID) REFERENCES User(UserID),
    FOREIGN KEY (TypeID) REFERENCES PropertyType(TypeID),
    FOREIGN KEY (LocationID) REFERENCES Location(LocationID),
    FOREIGN KEY (PolicyID) REFERENCES CancellationPolicy(PolicyID)
);

-- ============================================
-- Table: Amenity
-- ============================================
CREATE TABLE Amenity (
    AmenityID INT AUTO_INCREMENT PRIMARY KEY,
    AmenityName VARCHAR(100) NOT NULL UNIQUE,
    Category VARCHAR(50),
    Icon VARCHAR(50)
);

-- ============================================
-- Table: PropertyAmenity (junction)
-- ============================================
CREATE TABLE PropertyAmenity (
    PropertyID INT NOT NULL,
    AmenityID INT NOT NULL,
    PRIMARY KEY (PropertyID, AmenityID),
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID),
    FOREIGN KEY (AmenityID) REFERENCES Amenity(AmenityID)
);

-- ============================================
-- Table: Photo
-- ============================================
CREATE TABLE Photo (
    PhotoID INT AUTO_INCREMENT PRIMARY KEY,
    PropertyID INT NOT NULL,
    PhotoURL VARCHAR(255) NOT NULL,
    Caption VARCHAR(255),
    IsPrimary BOOLEAN DEFAULT FALSE,
    SortOrder INT DEFAULT 0,
    UploadDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
);

-- ============================================
-- Table: Availability
-- ============================================
CREATE TABLE Availability (
    AvailabilityID INT AUTO_INCREMENT PRIMARY KEY,
    PropertyID INT NOT NULL,
    Date DATE NOT NULL,
    IsAvailable BOOLEAN DEFAULT TRUE,
    CustomPrice DECIMAL(10,2),
    MinStay INT DEFAULT 1,
    UNIQUE KEY (PropertyID, Date),
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
);

-- ============================================
-- Table: PricingRule
-- ============================================
CREATE TABLE PricingRule (
    RuleID INT AUTO_INCREMENT PRIMARY KEY,
    PropertyID INT NOT NULL,
    RuleName VARCHAR(100) NOT NULL,
    SeasonStart DATE NOT NULL,
    SeasonEnd DATE NOT NULL,
    NightlyRate DECIMAL(10,2) NOT NULL,
    MinStay INT DEFAULT 1,
    IsActive BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
);

-- ============================================
-- Table: BookingStatus
-- ============================================
CREATE TABLE BookingStatus (
    StatusID INT AUTO_INCREMENT PRIMARY KEY,
    StatusName VARCHAR(50) NOT NULL UNIQUE
);

-- ============================================
-- Table: Booking
-- ============================================
CREATE TABLE Booking (
    BookingID INT AUTO_INCREMENT PRIMARY KEY,
    BookingReference VARCHAR(20) NOT NULL UNIQUE,
    GuestID INT NOT NULL,
    PropertyID INT NOT NULL,
    StatusID INT NOT NULL,
    CheckInDate DATE NOT NULL,
    CheckOutDate DATE NOT NULL,
    Adults INT NOT NULL CHECK (Adults > 0),
    Children INT DEFAULT 0,
    Infants INT DEFAULT 0,
    Pets INT DEFAULT 0,
    NightsCount INT NOT NULL,
    Subtotal DECIMAL(12,2) NOT NULL,
    CleaningFee DECIMAL(10,2) DEFAULT 0,
    ServiceFee DECIMAL(10,2) DEFAULT 0,
    Taxes DECIMAL(10,2) DEFAULT 0,
    TotalPrice DECIMAL(12,2) NOT NULL,
    SpecialRequests TEXT,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ModifiedDate DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CancelledDate DATETIME,
    CancellationReason VARCHAR(255),
    FOREIGN KEY (GuestID) REFERENCES User(UserID),
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID),
    FOREIGN KEY (StatusID) REFERENCES BookingStatus(StatusID)
);

-- ============================================
-- Table: PaymentMethod
-- ============================================
CREATE TABLE PaymentMethod (
    PaymentMethodID INT AUTO_INCREMENT PRIMARY KEY,
    MethodName VARCHAR(50) NOT NULL UNIQUE,
    Description VARCHAR(255)
);

-- ============================================
-- Table: Payment
-- ============================================
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    PaymentMethodID INT,
    TransactionID VARCHAR(100),
    Status VARCHAR(20) DEFAULT 'Completed',
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (PaymentMethodID) REFERENCES PaymentMethod(PaymentMethodID)
);

-- ============================================
-- Table: Review
-- ============================================
CREATE TABLE Review (
    ReviewID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL,
    ReviewerID INT NOT NULL,
    RevieweeID INT NOT NULL,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    CleanlinessRating INT CHECK (CleanlinessRating BETWEEN 1 AND 5),
    CommunicationRating INT CHECK (CommunicationRating BETWEEN 1 AND 5),
    AccuracyRating INT CHECK (AccuracyRating BETWEEN 1 AND 5),
    LocationRating INT CHECK (LocationRating BETWEEN 1 AND 5),
    ValueRating INT CHECK (ValueRating BETWEEN 1 AND 5),
    Comment TEXT,
    Response TEXT,
    ReviewDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ResponseDate DATETIME,
    IsFlagged BOOLEAN DEFAULT FALSE,
    FlagReason VARCHAR(255),
    UNIQUE KEY (BookingID, ReviewerID),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (ReviewerID) REFERENCES User(UserID),
    FOREIGN KEY (RevieweeID) REFERENCES User(UserID)
);

-- ============================================
-- Table: Message
-- ============================================
CREATE TABLE Message (
    MessageID INT AUTO_INCREMENT PRIMARY KEY,
    SenderID INT NOT NULL,
    ReceiverID INT NOT NULL,
    BookingID INT,
    Subject VARCHAR(200),
    MessageText TEXT NOT NULL,
    SentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ReadStatus BOOLEAN DEFAULT FALSE,
    ReadDate DATETIME,
    IsArchived BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (SenderID) REFERENCES User(UserID),
    FOREIGN KEY (ReceiverID) REFERENCES User(UserID),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

-- ============================================
-- Table: Dispute
-- ============================================
CREATE TABLE Dispute (
    DisputeID INT AUTO_INCREMENT PRIMARY KEY,
    DisputeReference VARCHAR(20) NOT NULL UNIQUE,
    BookingID INT NOT NULL,
    RaisedByID INT NOT NULL,
    RaisedAgainstID INT NOT NULL,
    AssignedToID INT,
    DisputeType VARCHAR(50) NOT NULL,
    Reason TEXT NOT NULL,
    Status VARCHAR(20) DEFAULT 'Open',
    Resolution TEXT,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ResolvedDate DATETIME,
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (RaisedByID) REFERENCES User(UserID),
    FOREIGN KEY (RaisedAgainstID) REFERENCES User(UserID),
    FOREIGN KEY (AssignedToID) REFERENCES User(UserID)
);

-- ============================================
-- Table: Notification
-- ============================================
CREATE TABLE Notification (
    NotificationID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT NOT NULL,
    BookingID INT NULL,
    NotificationType VARCHAR(50) NOT NULL,
    Subject VARCHAR(200),
    Message TEXT NOT NULL,
    IsRead BOOLEAN DEFAULT FALSE,
    CreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (UserID) REFERENCES User(UserID),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

-- ============================================
-- DATA INSERTION (foreign key checks disabled)
-- ============================================

-- Insert roles
INSERT INTO Role (RoleName, Description, Permissions) VALUES
('Guest', 'Can book properties', '{"book":true, "review":true}'),
('Host', 'Can list properties', '{"list":true, "manage":true}'),
('Admin', 'Full system access', '{"all":true}'),
('Support', 'Customer service', '{"support":true}'),
('Super Host', 'Premium host with analytics', '{"analytics":true, "list":true}'),
('Payment Officer', 'Handles payments and refunds', '{"payment":true}'),
('Support Agent', 'Customer service', '{"support":true}'),
('Analytics User', 'View reports only', '{"read":true}'),
('System Auditor', 'Check logs', '{"audit":true}'),
('Moderator', 'Review content', '{"moderate":true}'),
('Marketing', 'Promotional access', '{"marketing":true}'),
('Finance Manager', 'Oversee payments', '{"finance":true}'),
('Legal', 'Compliance officer', '{"legal":true}'),
('Developer', 'API access', '{"dev":true}'),
('Property Manager', 'Manage multiple properties', '{"manage":true}'),
('Cleaner', 'Service staff', '{"clean":true}'),
('Photographer', 'Upload photos', '{"photo":true}'),
('Translator', 'Translate listings', '{"translate":true}'),
('Insurance Agent', 'Handle claims', '{"insurance":true}'),
('Data Analyst', 'Access to analytics and reports', '{"analytics":true, "read":true}'),
('Customer Support Manager', 'Manages support team', '{"support":true, "manage":true}'),
('Quality Assurance', 'Tests platform features', '{"test":true}'),
('Compliance Officer', 'Ensures regulatory compliance', '{"compliance":true}'),
('Community Manager', 'Manages host community', '{"community":true}'),
('Revenue Manager', 'Optimizes pricing', '{"revenue":true}'),
('Listing Specialist', 'Helps hosts create listings', '{"listing":true}');

-- Insert users
INSERT INTO User (RoleID, Name, Email, Phone, VerifiedStatus) VALUES
(1, 'John Doe', 'john.doe@example.com', '+1234567890', TRUE),
(2, 'Jane Smith', 'jane.smith@example.com', '+0987654321', TRUE),
(1, 'Alice Brown', 'alice.brown@example.com', '+1122334455', FALSE),
(3, 'Admin User', 'admin@airbnb.com', '+0000000000', TRUE),
(1, 'Michael Scott', 'michael@dundermifflin.com', '+1111111111', TRUE),
(1, 'Dwight Schrute', 'dwight@schrutefarms.com', '+1222222222', TRUE),
(2, 'Jim Halpert', 'jim@dundermifflin.com', '+1333333333', TRUE),
(2, 'Pam Beesly', 'pam@dundermifflin.com', '+1444444444', TRUE),
(3, 'Robert California', 'robert@dundermifflin.com', '+1555555555', TRUE),
(4, 'Toby Flenderson', 'toby@hr.com', '+1666666666', FALSE),
(5, 'Stanley Hudson', 'stanley@dundermifflin.com', '+1777777777', TRUE),
(6, 'Phyllis Vance', 'phyllis@vance.com', '+1888888888', TRUE),
(7, 'Kevin Malone', 'kevin@dundermifflin.com', '+1999999999', FALSE),
(8, 'Angela Martin', 'angela@accounting.com', '+2100000000', TRUE),
(9, 'Oscar Martinez', 'oscar@accounting.com', '+2111111111', TRUE),
(10, 'Meredith Palmer', 'meredith@dundermifflin.com', '+2121212121', FALSE),
(11, 'Creed Bratton', 'creed@quabity.com', '+2131313131', TRUE),
(12, 'Ryan Howard', 'ryan@wupdh.com', '+2141414141', TRUE),
(13, 'Kelly Kapoor', 'kelly@customer.com', '+2151515151', FALSE),
(14, 'Andy Bernard', 'andy@cornell.com', '+2161616161', TRUE),
(2, 'Host Extra 1', 'host1@airbnb.com', '+2171717171', TRUE),
(2, 'Host Extra 2', 'host2@airbnb.com', '+2181818181', TRUE);

-- Insert verification documents
INSERT INTO VerificationDocument (UserID, DocumentType, DocumentNumber, DocumentURL, Status, VerifiedDate, VerifiedBy) VALUES
(1, 'Passport', 'AB123456', 'http://example.com/docs/john_passport.pdf', 'Approved', NOW(), 4),
(2, 'Driver License', 'D123-4567-89', 'http://example.com/docs/jane_license.pdf', 'Approved', NOW(), 4),
(3, 'ID Card', 'IDC98765', 'http://example.com/docs/alice_id.pdf', 'Pending', NULL, NULL),
(5, 'Passport', 'PP123789', 'http://example.com/docs/michael.pdf', 'Approved', NOW(), 4),
(6, 'Driver License', 'DL456012', 'http://example.com/docs/dwight.pdf', 'Approved', NOW(), 4),
(7, 'ID Card', 'ID789345', 'http://example.com/docs/jim.pdf', 'Approved', NOW(), 4),
(8, 'Passport', 'PP901234', 'http://example.com/docs/pam.pdf', 'Pending', NULL, NULL),
(9, 'Driver License', 'DL567890', 'http://example.com/docs/robert.pdf', 'Approved', NOW(), 4),
(10, 'ID Card', 'ID123456', 'http://example.com/docs/toby.pdf', 'Rejected', NOW(), 4),
(11, 'Passport', 'PP345678', 'http://example.com/docs/stanley.pdf', 'Approved', NOW(), 4),
(12, 'Driver License', 'DL901234', 'http://example.com/docs/phyllis.pdf', 'Approved', NOW(), 4),
(13, 'ID Card', 'ID567890', 'http://example.com/docs/kevin.pdf', 'Pending', NULL, NULL),
(14, 'Passport', 'PP789012', 'http://example.com/docs/angela.pdf', 'Approved', NOW(), 4),
(15, 'Driver License', 'DL345678', 'http://example.com/docs/oscar.pdf', 'Approved', NOW(), 4),
(16, 'ID Card', 'ID901234', 'http://example.com/docs/meredith.pdf', 'Pending', NULL, NULL),
(17, 'Passport', 'PP123890', 'http://example.com/docs/creed.pdf', 'Approved', NOW(), 4),
(18, 'Driver License', 'DL456789', 'http://example.com/docs/ryan.pdf', 'Approved', NOW(), 4),
(19, 'ID Card', 'ID789012', 'http://example.com/docs/kelly.pdf', 'Rejected', NOW(), 4),
(20, 'Passport', 'PP345901', 'http://example.com/docs/andy.pdf', 'Approved', NOW(), 4),
(1, 'Driver License', 'DL112233', 'http://example.com/docs/john_extra.pdf', 'Approved', NOW(), 4);

-- Insert locations (20 rows)
INSERT INTO Location (Address, City, State, Country, PostalCode) VALUES
('123 Main St', 'New York', 'NY', 'USA', '10001'),
('456 Beach Ave', 'Los Angeles', 'CA', 'USA', '90291'),
('789 Mountain Rd', 'Denver', 'CO', 'USA', '80201'),
('10 Downing St', 'London', NULL, 'UK', 'SW1A 2AA'),
('221B Baker St', 'London', NULL, 'UK', 'NW1 6XE'),
('50 Central Park S', 'New York', 'NY', 'USA', '10019'),
('1 Hollywood Blvd', 'Los Angeles', 'CA', 'USA', '90028'),
('1600 Pennsylvania Ave', 'Washington', 'DC', 'USA', '20500'),
('350 Fifth Ave', 'New York', 'NY', 'USA', '10118'),
('24 Sussex Dr', 'Ottawa', 'ON', 'Canada', 'K1M 1M4'),
('1 Harbour Dr', 'Sydney', 'NSW', 'Australia', '2000'),
('221 Rivington St', 'New York', 'NY', 'USA', '10002'),
('1000 Louisiana St', 'Houston', 'TX', 'USA', '77002'),
('1 Microsoft Way', 'Redmond', 'WA', 'USA', '98052'),
('1 Infinite Loop', 'Cupertino', 'CA', 'USA', '95014'),
('3500 Deer Creek Rd', 'Palo Alto', 'CA', 'USA', '94304'),
('2000 Avenue of the Stars', 'Los Angeles', 'CA', 'USA', '90067'),
('233 S Wacker Dr', 'Chicago', 'IL', 'USA', '60606'),
('1 Royal Mile', 'Edinburgh', 'Scotland', 'UK', 'EH1 1AA'),
('Passeig de Gràcia, 43', 'Barcelona', 'Catalonia', 'Spain', '08007');

-- Insert property types
INSERT INTO PropertyType (TypeName, Category) VALUES
('Entire apartment', 'Apartment'),
('Private room', 'Room'),
('Shared room', 'Room'),
('Entire house', 'House'),
('Studio', 'Apartment'),
('Loft', 'Apartment'),
('Castle', 'Unique'),
('Treehouse', 'Unique'),
('Houseboat', 'Unique'),
('Yurt', 'Unique'),
('Tiny house', 'House'),
('Cabin', 'House'),
('Villa', 'House'),
('Cottage', 'House'),
('Bungalow', 'House'),
('Chalet', 'House'),
('Farm stay', 'Farm'),
('Bed and breakfast', 'B&B'),
('Hostel', 'Shared'),
('Resort', 'Hotel');

-- Insert cancellation policies
INSERT INTO CancellationPolicy (PolicyName, Description, CancellationDeadline, RefundPercentage) VALUES
('Flexible', 'Full refund 1 day before check-in', 24, 100),
('Moderate', 'Full refund 5 days before check-in', 120, 100),
('Strict', '50% refund up to 7 days before check-in', 168, 50),
('Super Strict', 'No refund unless cancellation is 30+ days out', 720, 0),
('Super Strict 30', '30 day notice for full refund', 720, 100),
('Super Strict 60', '60 day notice for full refund', 1440, 100),
('Long Term', '28+ days, 30 day notice', 720, 100),
('No Refund', 'Non-refundable', 0, 0),
('Partial Refund 50%', '50% refund up to 7 days', 168, 50),
('Partial Refund 75%', '75% refund up to 3 days', 72, 75),
('Flexible 24h', 'Full refund 24h before', 24, 100),
('Flexible 48h', 'Full refund 48h before', 48, 100),
('Moderate 5d', 'Full refund 5 days', 120, 100),
('Moderate 7d', 'Full refund 7 days', 168, 100),
('Strict 14d', '50% refund up to 14 days', 336, 50),
('Strict 21d', '50% refund up to 21 days', 504, 50),
('Super Strict 45', 'Full refund 45 days', 1080, 100),
('Super Strict 90', 'Full refund 90 days', 2160, 100),
('Gradual', 'Refund decreases over time', 0, 0),
('Custom', 'Custom policy', NULL, NULL);

-- Insert properties
INSERT INTO Property (HostID, TypeID, LocationID, PolicyID, Title, Description, Bedrooms, Bathrooms, MaxGuests, SquareFeet, BasePrice, CleaningFee, SecurityDeposit) VALUES
(2, 1, 1, 1, 'Cozy NYC Apartment', 'A beautiful apartment in the heart of Manhattan', 2, 1.5, 4, 800, 150.00, 25.00, 200.00),
(2, 2, 2, 2, 'Sunny LA Room', 'Private room with ocean view', 1, 1.0, 2, 300, 80.00, 15.00, 100.00),
(2, 4, 3, 3, 'Mountain Retreat', 'Entire house near hiking trails', 3, 2.5, 8, 2000, 250.00, 50.00, 500.00),
(2, 5, 4, 1, 'London Studio', 'Compact studio in central London', 1, 1.0, 2, 400, 120.00, 20.00, 150.00),
(2, 1, 5, 1, 'Baker Street Flat', 'Classic London flat', 2, 1.5, 4, 700, 180.00, 30.00, 200.00),
(2, 1, 6, 1, 'Central Park View', 'Luxury apartment overlooking Central Park', 2, 2.0, 4, 1200, 300.00, 50.00, 500.00),
(2, 2, 7, 2, 'Hollywood Studio', 'Walk to Walk of Fame', 1, 1.0, 2, 400, 120.00, 20.00, 100.00),
(7, 3, 8, 3, 'Capitol Hill Retreat', 'Quiet townhouse near Capitol', 3, 2.5, 6, 1800, 200.00, 40.00, 300.00),
(8, 4, 9, 4, 'Empire State Loft', 'Industrial loft in Midtown', 1, 1.0, 2, 600, 150.00, 25.00, 150.00),
(2, 5, 10, 5, 'Downing Street Residence', 'Historic government area', 3, 2.0, 5, 1500, 350.00, 60.00, 600.00),
(7, 6, 11, 6, 'Ottawa River House', 'Beautiful waterfront', 4, 3.0, 8, 2500, 400.00, 80.00, 800.00),
(8, 7, 12, 7, 'Sydney Harbour View', 'Near Opera House', 2, 1.5, 4, 900, 250.00, 40.00, 300.00),
(2, 8, 13, 8, 'Lower East Side Apt', 'Trendy neighborhood', 1, 1.0, 2, 500, 100.00, 15.00, 100.00),
(2, 9, 14, 9, 'Houston Downtown', 'Modern high-rise', 2, 2.0, 4, 1000, 180.00, 30.00, 200.00),
(7, 10, 15, 10, 'Redmond Tech Haven', 'Close to Microsoft', 3, 2.5, 6, 2000, 220.00, 45.00, 350.00),
(8, 11, 16, 11, 'Cupertino Retreat', 'Silicon Valley comfort', 2, 2.0, 4, 1100, 240.00, 50.00, 400.00),
(2, 12, 17, 12, 'Palo Alto Bungalow', 'Stanford area', 2, 1.0, 3, 800, 190.00, 35.00, 250.00),
(2, 13, 18, 13, 'Century City Condo', 'LA business district', 1, 1.0, 2, 650, 160.00, 25.00, 150.00),
(7, 1, 19, 14, 'Chicago Loop Apartment', 'Heart of the city', 2, 1.5, 4, 950, 170.00, 30.00, 200.00),
(8, 2, 20, 15, 'NYC Cozy Room', 'Private room in Brooklyn', 1, 1.0, 2, 300, 80.00, 10.00, 50.00);

-- Insert amenities
INSERT INTO Amenity (AmenityName, Category) VALUES
('WiFi', 'Essential'),
('Kitchen', 'Essential'),
('TV', 'Entertainment'),
('Air conditioning', 'Climate'),
('Heating', 'Climate'),
('Washer', 'Laundry'),
('Dryer', 'Laundry'),
('Free parking', 'Parking'),
('Pool', 'Recreation'),
('Hot tub', 'Recreation'),
('Gym', 'Recreation'),
('Breakfast', 'Food'),
('Smoke alarm', 'Safety'),
('Carbon monoxide alarm', 'Safety'),
('First aid kit', 'Safety'),
('Fire extinguisher', 'Safety'),
('Hangers', 'Convenience'),
('Iron', 'Convenience'),
('Hair dryer', 'Convenience'),
('Shampoo', 'Bathroom'),
('Coffee maker', 'Kitchen'),
('Dishwasher', 'Kitchen'),
('Microwave', 'Kitchen'),
('Oven', 'Kitchen'),
('Refrigerator', 'Kitchen'),
('Beachfront', 'Location'),
('Waterfront', 'Location'),
('Ski-in/Ski-out', 'Location'),
('Mountain view', 'View'),
('City skyline view', 'View');

-- Insert property-amenity links
INSERT INTO PropertyAmenity (PropertyID, AmenityID) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (2, 1), (2, 5), (2, 8), (3, 1), (3, 9), (3, 10),
(4, 1), (4, 2), (4, 6), (4, 7), (5, 1), (5, 2), (5, 3), (5, 11), (6, 1), (6, 4),
(6, 12), (7, 1), (7, 8), (7, 13), (8, 1), (8, 2), (8, 14), (9, 1), (9, 5), (9, 6),
(10, 1), (10, 2), (10, 3), (10, 4), (11, 1), (11, 9), (11, 10), (12, 1), (12, 8), (12, 11),
(13, 1), (13, 2), (13, 5), (14, 1), (14, 6), (14, 7), (15, 1), (15, 4), (15, 13),
(16, 1), (16, 2), (16, 3), (17, 1), (17, 5), (17, 8), (18, 1), (18, 2), (18, 14),
(19, 1), (19, 4), (19, 6), (20, 1), (20, 2), (20, 3);

-- Insert photos
INSERT INTO Photo (PropertyID, PhotoURL, Caption, IsPrimary, SortOrder) VALUES
(1, 'http://example.com/nyc1.jpg', 'Living room', TRUE, 1),
(1, 'http://example.com/nyc2.jpg', 'Kitchen', FALSE, 2),
(1, 'http://example.com/nyc3.jpg', 'Bedroom', FALSE, 3),
(2, 'http://example.com/la1.jpg', 'Ocean view', TRUE, 1),
(2, 'http://example.com/la2.jpg', 'Bedroom', FALSE, 2),
(3, 'http://example.com/mtn1.jpg', 'Mountain view', TRUE, 1),
(3, 'http://example.com/mtn2.jpg', 'Hot tub', FALSE, 2),
(4, 'http://example.com/london1.jpg', 'Studio', TRUE, 1),
(5, 'http://example.com/baker1.jpg', 'Living room with park view', TRUE, 1),
(5, 'http://example.com/baker2.jpg', 'Master bedroom', FALSE, 2),
(6, 'http://example.com/cpv1.jpg', 'Living room with park view', TRUE, 1),
(6, 'http://example.com/cpv2.jpg', 'Master bedroom', FALSE, 2),
(7, 'http://example.com/hwd1.jpg', 'Studio overview', TRUE, 1),
(7, 'http://example.com/hwd2.jpg', 'Kitchenette', FALSE, 2),
(8, 'http://example.com/cap1.jpg', 'Townhouse exterior', TRUE, 1),
(8, 'http://example.com/cap2.jpg', 'Dining room', FALSE, 2),
(9, 'http://example.com/emp1.jpg', 'Loft space', TRUE, 1),
(9, 'http://example.com/emp2.jpg', 'Bathroom', FALSE, 2),
(10, 'http://example.com/down1.jpg', 'Historic building', TRUE, 1),
(10, 'http://example.com/down2.jpg', 'Living area', FALSE, 2),
(11, 'http://example.com/ottawa1.jpg', 'River view', TRUE, 1),
(11, 'http://example.com/ottawa2.jpg', 'Deck', FALSE, 2),
(12, 'http://example.com/sydney1.jpg', 'Harbour view', TRUE, 1),
(12, 'http://example.com/sydney2.jpg', 'Bedroom', FALSE, 2);

-- Insert availability
INSERT INTO Availability (PropertyID, Date, IsAvailable, CustomPrice, MinStay) VALUES
(1, '2026-06-01', TRUE, NULL, 2),
(1, '2026-06-02', TRUE, NULL, 2),
(1, '2026-06-03', TRUE, NULL, 2),
(1, '2026-06-04', TRUE, NULL, 2),
(1, '2026-06-05', FALSE, NULL, 2),
(1, '2026-06-06', FALSE, NULL, 2),
(1, '2026-06-07', TRUE, 180.00, 3),
(1, '2026-06-08', TRUE, 180.00, 3),
(1, '2026-06-09', TRUE, NULL, 2),
(1, '2026-06-10', TRUE, NULL, 2),
(1, '2026-06-11', TRUE, NULL, 2),
(1, '2026-06-12', TRUE, 200.00, 3),
(1, '2026-06-13', TRUE, 200.00, 3),
(1, '2026-06-14', TRUE, NULL, 2),
(1, '2026-06-15', TRUE, NULL, 2),
(1, '2026-06-16', TRUE, NULL, 2),
(1, '2026-06-17', TRUE, NULL, 2),
(1, '2026-06-18', TRUE, NULL, 2),
(1, '2026-06-19', TRUE, 190.00, 3),
(1, '2026-06-20', TRUE, 190.00, 3),
(1, '2026-06-21', TRUE, NULL, 2),
(1, '2026-06-22', TRUE, NULL, 2),
(1, '2026-06-23', TRUE, NULL, 2),
(1, '2026-06-24', TRUE, NULL, 2),
(1, '2026-06-25', FALSE, NULL, 2),
(1, '2026-06-26', FALSE, NULL, 2),
(1, '2026-06-27', TRUE, 185.00, 2),
(1, '2026-06-28', TRUE, 185.00, 2),
(1, '2026-06-29', TRUE, NULL, 2),
(1, '2026-06-30', TRUE, NULL, 2),
(2, '2026-06-01', TRUE, NULL, 1),
(2, '2026-06-02', TRUE, NULL, 1),
(2, '2026-06-03', TRUE, NULL, 1),
(2, '2026-06-04', FALSE, NULL, 1),
(2, '2026-06-05', FALSE, NULL, 1),
(2, '2026-06-06', TRUE, 95.00, 2),
(2, '2026-06-07', TRUE, 95.00, 2),
(2, '2026-06-08', TRUE, NULL, 1),
(3, '2026-06-01', TRUE, NULL, 3),
(3, '2026-06-02', TRUE, NULL, 3),
(3, '2026-06-03', TRUE, NULL, 3),
(3, '2026-06-04', TRUE, 300.00, 4),
(3, '2026-06-05', TRUE, 300.00, 4),
(3, '2026-06-06', TRUE, 300.00, 4),
(3, '2026-06-07', TRUE, NULL, 3);

-- Insert pricing rules
INSERT INTO PricingRule (PropertyID, RuleName, SeasonStart, SeasonEnd, NightlyRate, MinStay, IsActive) VALUES
(1, 'Summer Peak', '2026-06-01', '2026-08-31', 200.00, 3, TRUE),
(1, 'Winter Special', '2026-12-01', '2026-12-20', 180.00, 2, TRUE),
(1, 'Holiday Premium', '2026-12-21', '2027-01-05', 250.00, 4, TRUE),
(2, 'Summer', '2026-06-01', '2026-09-30', 100.00, 2, TRUE),
(2, 'Off Season', '2026-10-01', '2026-11-30', 70.00, 1, TRUE),
(3, 'Ski Season', '2026-12-01', '2027-03-31', 300.00, 3, TRUE),
(3, 'Summer Hiking', '2026-07-01', '2026-08-31', 280.00, 3, TRUE),
(4, 'High Season', '2026-05-01', '2026-09-30', 150.00, 2, TRUE),
(4, 'Low Season', '2026-10-01', '2027-04-30', 100.00, 1, TRUE),
(5, 'Christmas', '2026-12-20', '2027-01-05', 350.00, 4, TRUE),
(5, 'New Year', '2026-12-30', '2027-01-02', 400.00, 3, TRUE),
(6, 'Summer', '2026-06-01', '2026-08-31', 140.00, 2, TRUE),
(6, 'Oscar Week', '2027-02-20', '2027-02-28', 250.00, 3, TRUE),
(7, 'Cherry Blossom', '2027-03-20', '2027-04-10', 280.00, 2, TRUE),
(7, 'July 4th', '2026-07-01', '2026-07-07', 300.00, 3, TRUE),
(8, 'Thanksgiving', '2026-11-22', '2026-11-28', 200.00, 3, TRUE),
(8, 'Black Friday', '2026-11-26', '2026-11-29', 220.00, 2, TRUE),
(9, 'London Marathon', '2027-04-20', '2027-04-25', 250.00, 3, TRUE),
(9, 'Summer Sale', '2026-07-01', '2026-08-31', 150.00, 2, TRUE),
(10, 'NYE', '2026-12-28', '2027-01-02', 450.00, 4, TRUE);

-- Insert booking statuses
INSERT INTO BookingStatus (StatusName) VALUES
('Pending'),
('Confirmed'),
('Cancelled'),
('Completed'),
('No Show'),
('Refunded'),
('Disputed'),
('Awaiting Payment'),
('Payment Failed'),
('Checked In'),
('Checked Out'),
('Expired'),
('Void'),
('Partially Refunded'),
('Chargeback'),
('In Dispute'),
('Resolved'),
('Pending Host Approval'),
('Pending Guest Confirmation'),
('Modified');

-- Insert bookings
INSERT INTO Booking (BookingReference, GuestID, PropertyID, StatusID, CheckInDate, CheckOutDate, Adults, Children, NightsCount, Subtotal, CleaningFee, ServiceFee, Taxes, TotalPrice) VALUES
('BK-2026-001', 1, 1, 2, '2026-06-15', '2026-06-20', 2, 0, 5, 750.00, 25.00, 75.00, 50.00, 900.00),
('BK-2026-002', 3, 2, 2, '2026-06-10', '2026-06-12', 1, 0, 2, 160.00, 15.00, 16.00, 12.00, 203.00),
('BK-2026-003', 1, 3, 1, '2026-07-01', '2026-07-08', 2, 2, 7, 1750.00, 50.00, 175.00, 120.00, 2095.00),
('BK-2026-004', 3, 4, 3, '2026-05-01', '2026-05-05', 2, 0, 4, 480.00, 20.00, 48.00, 35.00, 583.00),
('BK-2026-005', 1, 1, 4, '2026-04-10', '2026-04-15', 2, 0, 5, 750.00, 25.00, 75.00, 50.00, 900.00),
('BK-2026-006', 1, 5, 2, '2026-07-10', '2026-07-15', 2, 0, 5, 1500.00, 50.00, 150.00, 100.00, 1800.00),
('BK-2026-007', 3, 6, 2, '2026-08-01', '2026-08-05', 2, 1, 4, 560.00, 20.00, 56.00, 40.00, 676.00),
('BK-2026-008', 1, 7, 1, '2026-09-10', '2026-09-17', 2, 0, 7, 1400.00, 40.00, 140.00, 100.00, 1680.00),
('BK-2026-009', 3, 8, 2, '2026-10-01', '2026-10-04', 2, 0, 3, 450.00, 25.00, 45.00, 30.00, 550.00),
('BK-2026-010', 1, 9, 3, '2026-11-15', '2026-11-20', 2, 0, 5, 900.00, 30.00, 90.00, 60.00, 1080.00),
('BK-2026-011', 3, 10, 4, '2026-12-20', '2026-12-27', 2, 2, 7, 1260.00, 30.00, 126.00, 90.00, 1506.00),
('BK-2026-012', 1, 11, 5, '2027-01-10', '2027-01-15', 4, 0, 5, 1100.00, 45.00, 110.00, 80.00, 1335.00),
('BK-2026-013', 3, 12, 2, '2027-02-14', '2027-02-18', 2, 0, 4, 960.00, 50.00, 96.00, 70.00, 1176.00),
('BK-2026-014', 1, 13, 1, '2027-03-01', '2027-03-08', 2, 1, 7, 1330.00, 35.00, 133.00, 95.00, 1593.00),
('BK-2026-015', 3, 14, 2, '2027-04-05', '2027-04-10', 2, 0, 5, 800.00, 25.00, 80.00, 55.00, 960.00),
('BK-2026-016', 1, 15, 3, '2027-05-01', '2027-05-07', 2, 0, 6, 1020.00, 30.00, 102.00, 70.00, 1222.00),
('BK-2026-017', 3, 16, 4, '2027-06-10', '2027-06-15', 2, 0, 5, 900.00, 15.00, 90.00, 60.00, 1065.00),
('BK-2026-018', 1, 17, 2, '2027-07-04', '2027-07-11', 2, 2, 7, 1540.00, 45.00, 154.00, 110.00, 1849.00),
('BK-2026-019', 3, 18, 1, '2027-08-01', '2027-08-08', 2, 0, 7, 1750.00, 50.00, 175.00, 125.00, 2100.00),
('BK-2026-020', 1, 19, 2, '2027-09-15', '2027-09-20', 2, 0, 5, 950.00, 25.00, 95.00, 65.00, 1135.00);

-- Insert payment methods
INSERT INTO PaymentMethod (MethodName, Description) VALUES
('Credit Card', 'Visa, Mastercard, Amex, etc.'),
('PayPal', 'Online payment via PayPal account'),
('Bank Transfer', 'Direct bank transfer'),
('Debit Card', 'Instant debit card payment'),
('Apple Pay', 'Mobile payment via Apple'),
('Google Pay', 'Mobile payment via Google'),
('Gift Card', 'Airbnb gift card'),
('Venmo', 'Mobile payment service'),
('WeChat Pay', 'Chinese mobile payment'),
('AliPay', 'Chinese mobile payment'),
('Amazon Pay', 'Pay via Amazon account'),
('Samsung Pay', 'Mobile payment for Samsung devices'),
('Cryptocurrency', 'Bitcoin, Ethereum, etc.'),
('Bank Transfer (ACH)', 'Direct bank transfer (US)'),
('SEPA Transfer', 'European bank transfer'),
('iDEAL', 'Dutch payment method'),
('Sofort', 'German payment method'),
('Giropay', 'German payment method'),
('EPS', 'Austrian payment method'),
('Multibanco', 'Portuguese payment method'),
('Boleto', 'Brazilian payment method');

-- Insert payments
INSERT INTO Payment (BookingID, Amount, PaymentMethodID, TransactionID, Status) VALUES
(1, 900.00, 1, 'TXN-1001', 'Completed'),
(2, 203.00, 2, 'TXN-1002', 'Completed'),
(3, 2095.00, 1, 'TXN-1003', 'Pending'),
(4, 583.00, 3, 'TXN-1004', 'Refunded'),
(5, 900.00, 4, 'TXN-1005', 'Completed'),
(6, 1800.00, 1, 'TXN-1006', 'Completed'),
(7, 676.00, 2, 'TXN-1007', 'Completed'),
(8, 1680.00, 3, 'TXN-1008', 'Pending'),
(9, 550.00, 4, 'TXN-1009', 'Completed'),
(10, 1080.00, 5, 'TXN-1010', 'Completed'),
(11, 1506.00, 6, 'TXN-1011', 'Refunded'),
(12, 1335.00, 7, 'TXN-1012', 'Completed'),
(13, 1176.00, 1, 'TXN-1013', 'Completed'),
(14, 1593.00, 2, 'TXN-1014', 'Pending'),
(15, 960.00, 3, 'TXN-1015', 'Completed'),
(16, 1222.00, 4, 'TXN-1016', 'Completed'),
(17, 1065.00, 5, 'TXN-1017', 'Completed'),
(18, 1849.00, 6, 'TXN-1018', 'Pending'),
(19, 2100.00, 7, 'TXN-1019', 'Completed'),
(20, 1135.00, 1, 'TXN-1020', 'Completed');

-- Insert reviews
INSERT INTO Review (BookingID, ReviewerID, RevieweeID, Rating, CleanlinessRating, CommunicationRating, AccuracyRating, LocationRating, ValueRating, Comment) VALUES
(1, 1, 2, 5, 5, 5, 5, 5, 5, 'Amazing place! Host was very welcoming.'),
(2, 3, 2, 4, 4, 5, 4, 5, 4, 'Great room, but a bit noisy at night.'),
(3, 1, 2, 5, 5, 5, 5, 4, 5, 'Beautiful mountain retreat!'),
(4, 3, 2, 3, 3, 4, 3, 5, 3, 'Location was great but apartment was smaller than expected.'),
(5, 1, 2, 5, 5, 5, 5, 5, 5, 'Perfect stay, would book again!'),
(6, 1, 2, 5, 5, 5, 5, 5, 5, 'Amazing view!'),
(7, 3, 2, 4, 4, 5, 4, 4, 4, 'Good location but small room.'),
(8, 1, 7, 5, 5, 5, 5, 5, 5, 'Perfect family stay.'),
(9, 3, 8, 4, 4, 4, 4, 5, 4, 'Nice loft, a bit noisy.'),
(10, 1, 2, 5, 5, 5, 5, 5, 5, 'Baker Street was wonderful!'),
(11, 3, 2, 3, 3, 4, 3, 5, 3, 'Expensive for what it was.'),
(12, 1, 7, 5, 5, 5, 5, 5, 5, 'Beautiful river house.'),
(13, 3, 8, 5, 5, 5, 5, 5, 5, 'Great view of the harbour.'),
(14, 1, 2, 4, 4, 5, 4, 4, 4, 'Trendy area, clean apartment.'),
(15, 3, 2, 3, 3, 3, 3, 4, 3, 'Okay for the price.'),
(16, 1, 7, 5, 5, 5, 5, 5, 5, 'Loved the tech amenities.'),
(17, 3, 8, 4, 4, 4, 4, 5, 4, 'Nice bungalow.'),
(18, 1, 2, 5, 5, 5, 5, 5, 5, 'Perfect for our family.'),
(19, 3, 7, 4, 4, 5, 4, 4, 4, 'Good, but check-in was slow.'),
(20, 1, 8, 5, 5, 5, 5, 5, 5, 'Cozy room, great host.');

-- Insert messages
INSERT INTO Message (SenderID, ReceiverID, BookingID, Subject, MessageText, ReadStatus) VALUES
(1, 2, 1, 'Check-in time', 'Hi, what time is check-in?', TRUE),
(2, 1, 1, 'Re: Check-in time', 'Check-in is from 3 PM. See you soon!', TRUE),
(3, 2, 2, 'Parking', 'Is there free parking available?', FALSE),
(2, 3, 2, 'Re: Parking', 'Yes, there is free street parking.', FALSE),
(1, 2, 5, 'Thanks!', 'Just wanted to say thanks for a great stay!', TRUE),
(4, 1, NULL, 'Welcome', 'Welcome to Airbnb! Let us know if you need help.', TRUE),
(5, 2, 6, 'Question about parking', 'Is there parking included?', FALSE),
(2, 5, 6, 'Re: Question about parking', 'Yes, free garage parking.', FALSE),
(7, 3, 8, 'Late check-in', 'Can we check in after 10 PM?', TRUE),
(3, 7, 8, 'Re: Late check-in', 'No problem, we have a lockbox.', TRUE),
(8, 1, 9, 'Early check-out', 'We need to leave early tomorrow.', TRUE),
(1, 8, 9, 'Re: Early check-out', 'Just leave the keys on the table.', TRUE),
(2, 1, 10, 'Thanks', 'Thank you for staying!', FALSE),
(1, 2, 10, 'Review left', 'Left you a 5-star review!', FALSE),
(7, 1, 12, 'WiFi password', 'What is the WiFi?', TRUE),
(1, 7, 12, 'Re: WiFi password', 'It is "riverhouse2026"', TRUE),
(8, 3, 13, 'Lost key', 'I think I lost the key.', TRUE),
(3, 8, 13, 'Re: Lost key', 'We have a spare, call me.', TRUE),
(2, 1, 14, 'Welcome', 'Enjoy your stay!', FALSE),
(1, 2, 14, 'Thanks!', 'The place is great.', FALSE);

-- Insert disputes
INSERT INTO Dispute (DisputeReference, BookingID, RaisedByID, RaisedAgainstID, AssignedToID, DisputeType, Reason, Status) VALUES
('DSP-001', 4, 3, 2, 4, 'Refund', 'Property was not as described', 'Resolved'),
('DSP-002', 7, 3, 2, 4, 'Damages', 'Guest broke a lamp', 'Open'),
('DSP-003', 11, 1, 2, 4, 'Refund', 'Cancelled due to hurricane', 'In Progress'),
('DSP-004', 13, 3, 8, 4, 'Cleanliness', 'Place was dirty', 'Open'),
('DSP-005', 15, 1, 2, 4, 'Amenities', 'No WiFi as advertised', 'Resolved'),
('DSP-006', 16, 3, 7, 4, 'Noise', 'Neighbors were loud', 'Closed'),
('DSP-007', 17, 1, 8, 4, 'Payment', 'Double charged', 'Open'),
('DSP-008', 18, 3, 2, 4, 'Check-in', 'Could not access property', 'Resolved'),
('DSP-009', 19, 1, 7, 4, 'Refund', 'Left early due to emergency', 'In Progress'),
('DSP-010', 20, 3, 8, 4, 'Other', 'Miscommunication about pets', 'Open'),
('DSP-011', 1, 1, 2, 4, 'Damages', 'Guest stained sheets', 'Resolved'),
('DSP-012', 2, 3, 2, 4, 'Review', 'False review left', 'Open'),
('DSP-013', 3, 1, 2, 4, 'Payment', 'Host requested extra cash', 'In Progress'),
('DSP-014', 5, 1, 2, 4, 'Refund', 'Overcharged fees', 'Resolved'),
('DSP-015', 6, 1, 2, 4, 'Cleanliness', 'Hair in bathroom', 'Open'),
('DSP-016', 8, 3, 2, 4, 'Noise', 'Party until 3 AM', 'Resolved'),
('DSP-017', 9, 1, 8, 4, 'Amenities', 'Pool was closed', 'Open'),
('DSP-018', 10, 3, 2, 4, 'Refund', 'Mold in room', 'In Progress'),
('DSP-019', 12, 1, 7, 4, 'Check-in', 'Host was late', 'Resolved'),
('DSP-020', 14, 3, 2, 4, 'Other', 'Lost property', 'Open');

-- Insert notifications
INSERT INTO Notification (UserID, BookingID, NotificationType, Subject, Message, IsRead) VALUES
(1, 1, 'Booking Confirmation', 'Your booking is confirmed', 'Your stay at Cozy NYC Apartment from 2026-06-15 to 2026-06-20 is confirmed.', TRUE),
(1, 5, 'Payment Received', 'Payment received', 'Your payment of $900.00 for booking BK-2026-005 has been received.', TRUE),
(3, 2, 'Booking Confirmation', 'Your booking is confirmed', 'Your stay at Sunny LA Room from 2026-06-10 to 2026-06-12 is confirmed.', TRUE),
(3, 4, 'Cancellation', 'Booking cancelled', 'Your booking BK-2026-004 has been cancelled as requested.', TRUE),
(1, NULL, 'Welcome', 'Welcome to Airbnb!', 'Thank you for joining Airbnb. Start exploring properties now!', FALSE),
(2, NULL, 'New Listing', 'Your listing is live', 'Your property "Cozy NYC Apartment" is now live on the platform.', TRUE),
(4, NULL, 'Admin Alert', 'New user registered', 'A new user John Doe has registered.', TRUE),
(5, NULL, 'Promotion', 'Special offer', 'Book any property this weekend and get 10% off!', FALSE),
(6, NULL, 'Reminder', 'Complete your profile', 'Please complete your profile to start hosting.', FALSE),
(7, 3, 'Booking Inquiry', 'New booking request', 'You have a booking request for Mountain Retreat from 2026-07-01 to 2026-07-08.', FALSE),
(8, 4, 'Booking Confirmation', 'Your booking is confirmed', 'Your stay at London Studio from 2026-05-01 to 2026-05-05 is confirmed.', TRUE),
(9, NULL, 'Payment Pending', 'Payment pending', 'Your payment for booking BK-2026-003 is still pending.', FALSE),
(10, 6, 'Review Reminder', 'Leave a review', 'Please leave a review for your stay at Cozy NYC Apartment.', FALSE),
(11, 7, 'Booking Confirmation', 'Booking confirmed', 'Your booking at Hollywood Studio is confirmed.', TRUE),
(12, 8, 'Payment Received', 'Payment received', 'Your payment of $1680.00 has been received.', TRUE),
(13, 9, 'Check-in Reminder', 'Check-in tomorrow', 'You check in tomorrow at Baker Street Flat.', FALSE),
(14, 10, 'Check-out Reminder', 'Check-out tomorrow', 'You check out tomorrow from Downing Street Residence.', FALSE),
(15, 11, 'Dispute Update', 'Dispute resolved', 'Your dispute DSP-003 has been resolved in your favor.', TRUE),
(16, 12, 'New Message', 'You have a new message', 'You have a new message from host regarding your booking.', FALSE),
(17, 13, 'Booking Cancelled', 'Booking cancelled by guest', 'Guest cancelled booking BK-2026-013.', TRUE),
(18, 14, 'Payout Processed', 'Payout sent', 'Your payout of $960.00 has been processed.', TRUE),
(19, 15, 'Booking Request', 'New booking request', 'You have a new booking request for Capitol Hill Retreat.', FALSE),
(20, 16, 'Booking Confirmed', 'Booking confirmed', 'Your booking at Empire State Loft is confirmed.', TRUE);

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;