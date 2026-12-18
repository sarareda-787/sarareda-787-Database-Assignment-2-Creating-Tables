create database BidNile;
go 
create schema core

go
create table core.City (
CityId int identity(1,1),
CityName nvarchar(60) not null,
CountryCode char(2) not null,
    constraint PK_City primary key (CityId),
    constraint UQ_City_CityName_CountryCode
        unique (CityName, CountryCode)
)
go

create table core.Member (
MemberID uniqueidentifier default newid(),
NationalID varchar(20) not null,
Email varchar(254) not null,
BirthDate date not null,
FullName nvarchar(100) not null,
IsVerified bit not null default 0,
Mobile varchar(16) not null,
RegisteredAt datetime2(3) not null default sysdatetime(),
CityID int not null,
InvitedByMemberID uniqueidentifier null,
    constraint PK_Member primary key (MemberID),
    constraint UQ_Member_NationalID unique (NationalID),
    constraint UQ_Member_Email unique (Email),
    constraint CK_Member_BirthDate
        check (BirthDate <= dateadd(year, -18, cast(getdate() as date)))
)
go
create table core.Wallet (
WalletID int identity(1,1),
MemberID uniqueidentifier not null,
AmountOnHold decimal(12,2) not null
        constraint DF_Wallet_AmountOnHold default 0,
Balance decimal(12,2) not null
        constraint DF_Wallet_Balance default 0,
Currency char(3) not null
        constraint DF_Wallet_Currency default 'EGP',
LastUpdate datetime2(3) not null
        constraint DF_Wallet_LastUpdate default sysdatetime(),
    constraint PK_Wallet primary key (WalletID),
    constraint UQ_Wallet_MemberID unique (MemberID),
    constraint CK_Wallet_Balance check (Balance >= 0),
    constraint CK_Wallet_AmountOnHold
        check (AmountOnHold >= 0 and AmountOnHold <= Balance)
)
go
create schema operation 

go
create table operation.Warehouse
( 
WarehouseID  int identity ,
Name  nvarchar(80)  unique,
Capacity int not null,
Latitude float not null,
Longitude float not null,
ManagerID uniqueidentifier not null ,
StartedManaging datetime2(3) ,
cityID int not null ,
  
    constraint PK_Warehouse 
	    primary key (WarehouseID) ,
	constraint CK_Warehouse_Capacity
	    check (Capacity > 0) ,
	constraint CK_Warehouse_Latitude 
	    check (Latitude  between -90 and 90),
	constraint CK_Warehouse_Longitude
	    check (Latitude  between -180 and 180)
)

go 
alter table core.Member 
add WarehouseID int  null

go 

create schema catalogue 
go 
create table catalogue.Category
(
CategoryCode varchar(50) not null unique ,
Commission decimal (20,2) not null default 0,
CategoryName nvarchar(50) not null unique ,
ParentCategoryCode   varchar(20) null,

constraint PK_Category
    primary key (CategoryCode),
constraint CK_Category_Commission 
    check (Commission >= 0 and Commission <= 30)
)

go
create table catalogue.Item(
ItemID int identity(1,1) not null,
Title nvarchar(150) not null,
Description nvarchar(max) null,
ConditionScore tinyint not null,
ListedAt datetime2(3) not null,
SellerID uniqueidentifier not null,
InspectorID uniqueidentifier not null,
WarehouseID int null,
CategoryCode int not null,
Specifications nvarchar(max) not null,

constraint PK_Item 
   primary key (ItemID),
constraint CK_Item_ConditionScore
   check (ConditionScore between 1 and 10),
constraint CK_Item_Specifications 
   check (isjson(Specifications) = 1),
constraint CK_Item_Seller_Inspector 
   check (SellerID <> InspectorID)
)
go
create table catalogue.itemphoto(
ItemID int not null,
Position tinyint not null,
IsMain bit not null default 0,
URL varchar(500) not null,

constraint pk_itemphoto 
    primary key (ItemID, Position),
constraint ck_itemphoto_position 
    check (Position between 1 and 20)
)

go
create schema Auctions
go
create table Auctions.auction(
AuctionID int identity(1,1) not null,
ItemID int not null,
StartingPrice decimal(18,2) not null,
ReservePrice decimal(18,2) null,
BidIncrement decimal(18,2) not null default 50.00,
StartAt datetimeoffset not null,
EndAt datetimeoffset not null,
Status varchar(20) not null default 'Draft',

constraint pk_auction 
     primary key (AuctionID),
constraint ck_auction_startingprice 
     check (StartingPrice > 0),
constraint ck_auction_reserveprice 
     check (ReservePrice is null or ReservePrice >= StartingPrice),
constraint ck_auction_bidincrement 
     check (BidIncrement > 0),
constraint ck_auction_dates 
     check (EndAt > StartAt),
constraint ck_auction_status 
     check (Status in ('Draft', 'Live', 'Ended', 'Cancelled'))
)

 go
create table Auctions.bid(
BidID bigint identity(1,1) not null,
AuctionID int not null,
MemberID uniqueidentifier not null,
Amount decimal(18,2) not null,
BidAt datetime2(3) not null,
IPAddress varchar(45) not null,
constraint PK_Bid 
    primary key (BidID),
constraint UQ_Bid_Auction_Amount 
    unique (AuctionID, Amount),
constraint CK_bid_Amount 
    check (Amount > 0)
)
go
create table Auctions.Auctionfollower(
AuctionID int not null,
MemberID uniqueidentifier not null,
FollowedAt datetime2(3) not null,
constraint PK_Auctionfollower 
    primary key (AuctionID, MemberID)
)
go
alter table core.Member 
add constraint FK_Member_City 
foreign key (CityID) references  core.City(CityId) 
on delete no action

go 
alter table core.Member 
add constraint FK_Member_InventedBy
foreign key (InvitedByMemberID) references  core.Member(MemberID) 
on delete no action

go
alter table Core.wallet
add constraint FK_wallet_member
foreign key (MemberId) references Core.member(MemberId)
on delete no action

go
alter table core.Member
add constraint FK_Member_Warehouse
foreign key (WarehouseID) references operation.Warehouse(WarehouseID)
on delete no action
go
alter table operation.Warehouse
add constraint FK_Warehouse_Manager
foreign key (ManagerID) references core.Member(MemberID)
on delete no action

go
alter table Operation.Warehouse
add constraint FK_warehouse_city
foreign key (CityID) references Core.city(CityID)
on delete no action

go
alter table Catalogue.category
add constraint FK_category_parent
foreign key (CategoryCode) references Catalogue.category(CategoryCode)
on delete no action

go
alter table catalogue.Item
alter column CategoryCode varchar(50) not null

go
alter table Catalogue.Item
add constraint FK_item_category
foreign key (CategoryCode) references Catalogue.category(CategoryCode)
on delete no action

go
alter table Catalogue.Item
add constraint FK_item_seller
foreign key (SellerID) references Core.member(MemberId)
on delete no action

go
alter table Catalogue.Item
add constraint FK_item_inspector
foreign key (InspectorID) references Core.member(MemberId)
on delete no action

go
alter table Catalogue.Item
add constraint FK_item_warehouse
foreign key (WarehouseID) references Operation.warehouse(WarehouseID)
on delete no action

go
alter table Catalogue.Itemphoto
add constraint FK_itemphoto_item
foreign key (ItemID) references Catalogue.item(ItemID)
on delete cascade

go
alter table Auctions.auction
add constraint FK_auction_item
foreign key (ItemID) references Catalogue.item(ItemID)
on delete no action

go
alter table Auctions.bid
add constraint FK_bid_auction
foreign key (AuctionID) references Auctions.auction(AuctionID)
on delete no action

go
alter table Auctions.bid
add constraint FK_bid_member
foreign key (MemberID) references Core.member(MemberId)
on delete no action

go
alter table Auctions.auctionfollower
add constraint FK_auctionfollower_auction
foreign key (AuctionID) references Auctions.auction(AuctionID)
on delete no action

go
alter table Auctions.auctionfollower
add constraint fk_auctionfollower_member
foreign key (MemberID) references Core.member(MemberId)
on delete no action
go
alter table Core.Member 
add Language char(2) not null
constraint DF_Member_Language default 'ar'

go 
alter table Catalogue.Item
add IsFeatured bit not null
constraint DF_Item_Isfeatured default 0

go
exec sp_rename  'Auctions.Bid.IPAddress', 'DeviceIp', 'COLUMN'

go
alter table operation.Warehouse
drop constraint CK_Warehouse_Capacity

go
exec sp_rename 'operation.Warehouse.Capacity', 'MaxItems', 'COLUMN'

go
alter table operation.Warehouse
add constraint CK_Warehouse_MaxItems
check (MaxItems > 0)

go

alter table Core.Member 
alter column FullName nvarchar(150) not null

go
alter table Operation.warehouse
drop constraint ck_warehouse_maxitems

go
alter table Operation.warehouse
alter column MaxItems smallint not null

go
alter table Operation.warehouse
add constraint ck_warehouse_maxitems check (MaxItems > 0)

go
alter table Catalogue.category
drop constraint ck_category_commission

go
alter table Catalogue.category
add constraint ck_category_commission check (Commission between 0 and 25)

go
alter table Auctions.auction
drop constraint ck_auction_status

go
alter table Auctions.auction
add constraint ck_auction_status check (Status in ('Draft', 'PendingReview', 'Live', 'Ended', 'Cancelled'))
go 
exec sp_helpconstraint 'Auctions.auction'

go
alter table Auctions.auction
drop constraint DF__auction__Status__6D0D32F4

go
alter table Auctions.auction
add constraint DF_auction_status default 'PendingReview' for Status

go
alter table Auctions.auction
add BuyNowPrice decimal(18,2) null

go
alter table Auctions.auction with check
add constraint CK_auction_buynowprice 
    check (BuyNowPrice is null or BuyNowPrice > StartingPrice)

--Why did we use WITH CHECK instead of NOCHECK?
--- WITH CHECK: Validates all existing records before adding the constraint and enforces it on future INSERT and UPDATE operations.
--- WITH NOCHECK: Does not validate existing records when adding the constraint, but still enforces it on future INSERT and UPDATE operations.
--We used WITH CHECK to ensure that all existing and future data satisfies the constraint.

--The BuyNowPrice column is nullable because it is optional. However, if a value is provided, it must be greater than StartingPrice.
go
alter table Core.member
add constraint uq_member_mobile unique (Mobile)

go
alter table Core.member
add VerifiedAt datetime2(3) null

go
exec sp_helpconstraint 'Core.member'

go 
alter table Core.member 
drop constraint DF__Member__IsVerifi__46E78A0C

go
alter table Core.member
drop column IsVerified

go 
 Create schema Marketing 

go
alter schema Marketing
transfer Auctions.auctionfollower

go 
select 'City' t, count(*) c from core.City
union all select 'Category', count(*) from catalogue.Category
union all select 'Member', count(*) from core.Member
union all select 'Wallet', count(*) from core.Wallet
union all select 'Warehouse', count(*) from operation.Warehouse
union all select 'Item', count(*) from catalogue.Item
union all select 'ItemPhoto', count(*) from catalogue.ItemPhoto
union all select 'Auction', count(*) from Auctions.Auction
union all select 'Bid', count(*) from Auctions.Bid
union all select 'Follower', count(*) from Marketing.AuctionFollower;

go
update Auctions.Bid set Amount = 450000
where AuctionID = 1 and Amount = 455000;

update top (1) core.Wallet set AmountOnHold = Balance + 1;

update top (1) catalogue.Item set InspectorID = SellerID;




