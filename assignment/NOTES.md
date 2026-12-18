# BidNile Assignment – Notes

> These notes document the design decisions confirmed while working on the assignment. The SQL execution details and data-entry order below describe the required approach; update them if the final implementation differs.

## 1. Database Schemas

The initial design is divided into four logical schemas:

| Schema | Tables | Reason |
|---|---|---|
| `Core` | `City`, `Member`, `Wallet` | Stores member accounts, their city, and their personal wallet. |
| `Operations` | `Warehouse`, `Employee` | Stores warehouse information and the employees working in each warehouse. |
| `Catalogue` | `Category`, `Item`, `ItemPhoto` | Stores the categories of products, listed items, and their photos. |
| `Auctions` | `Auction`, `Bid`, `AuctionFollower` | Stores auctions, bids, and the members following auctions. |

**Important:** Task 3.12 later requires creating a fifth schema named `Marketing` and transferring the followed-auctions table (`AuctionFollower`) into it. Therefore, the design starts with exactly four schemas in Task 2, then has `Marketing` added as a later business change.

There is no `Country` table in this design. `CountryCode` is stored as `CHAR(2)` in `City`; it is not a foreign key.

Confirmed mapping decisions:
- `City` has a composite `UNIQUE` constraint on (`Name`, `CountryCode`) so the same city name can exist in different countries, but not twice in the same country.
- `Member` includes `RegisteredAt` and does not include a separate `Phone` column in the agreed mapping.
- `Wallet` has a `MemberId` foreign key with a `UNIQUE` constraint, ensuring one wallet per member and no shared wallet.
- `City` does not have a `Currency` column.

## 2. Relationships

- **One-to-One (1:1):** `Member` and `Wallet`. `Wallet.MemberId` references `Member` and is `UNIQUE`, so each member can have at most one wallet and each wallet belongs to one member.
- **One-to-Many (1:N):** `City` to `Member`. One city can have many members, while each member belongs to one city. Another example is `Warehouse` to `Employee`: one warehouse can have many employees, while each employee works in one warehouse.
- **Many-to-Many (M:N):** `Member` and `Auction` through the bidding relationship, represented by `Bid`. A member can bid on many auctions and an auction can receive bids from many members. `AuctionFollower` also represents the many-to-many relationship between members and auctions for following.
- **Recursive:** `Category` has a parent category that is also a row in `Category`. This is represented by a self-referencing foreign key; top-level categories have no parent.
- **Circular:** `Employee` works in a `Warehouse`, while each `Warehouse` has a manager who is an `Employee`. These references form a circular dependency between the two tables.
- **Weak Entity:** `ItemPhoto` depends on `Item` for its identity. Its key is composite: (`ItemId`, `PhotoPosition`). The photo is identified by its item and its position, and it is deleted when its item is deleted.

## 3. Data Types

- **`UNIQUEIDENTIFIER` for Members:** The business case says the mobile app can generate a globally unique member ID before the request reaches the server. A GUID supports this and does not depend on sequential server-generated numbering.
- **`BIGINT` for Bids:** The business expects hundreds of millions of bids each year, and the bid counter may exceed 2.1 billion. `BIGINT` has a larger range than `INT`.
- **`FLOAT` for GPS:** Latitude and longitude are approximate measurements and can contain many decimal places. `FLOAT` is suitable for approximate numeric measurements.
- **`DECIMAL` for Money:** Wallet balances, bid amounts, and prices require exact values. `DECIMAL` avoids the rounding behavior associated with approximate floating-point types.
- **`DATETIMEOFFSET` for Auctions:** Auction start and end times must preserve their time-zone offsets because members use different offsets in Cairo, Riyadh, and Dubai.

## 4. Circular Relationship

The circular relationship is between `Employee` and `Warehouse`:
- An employee works in a warehouse.
- A warehouse is managed by an employee.

Creating both foreign keys directly in the initial `CREATE TABLE` definitions creates a dependency problem because each table references the other before the other table exists. The tables can be created first, then the foreign keys can be added afterward using `ALTER TABLE ... ADD CONSTRAINT`. This also follows the assignment requirement to add foreign keys in Task 3.1.

## 5. Data Insertion Order

The assignment requires entering data through the SSMS **Edit Top 200 Rows** option or the **Import and Export Wizard**. Do not write manual `INSERT` statements.

The insertion order must follow the foreign-key dependencies: insert parent/referenced rows before child/referencing rows. A suitable order for this design is:

1. `Core.City`
2. `Core.Member`
3. `Operations.Warehouse` and `Catalogue.Category` (after their required parent rows exist)
4. `Operations.Employee` (after warehouses and members exist, according to the final employee mapping)
5. `Core.Wallet`
6. `Catalogue.Item`
7. `Catalogue.ItemPhoto`
8. `Auctions.Auction`
9. `Auctions.Bid`
10. `Marketing.AuctionFollower` (or `Auctions.AuctionFollower` if the transfer has not yet been performed)

The exact order may need adjustment to match the final foreign keys, especially the circular manager/warehouse relationship. If the circular foreign keys are enforced, create the rows in an order that allows the required references to be supplied, or temporarily use nullable relationship columns where the design permits, then update the references through the SSMS grid. Record the actual order used during data entry here before submission.

## 6. Errors and Fixes in Tasks 3.6 and 3.11

### Task 3.6 – Changing `MaxItems` to a smaller type

The business rule requires `MaxItems` to remain greater than zero, while the maximum allowed value is 30,000. `SMALLINT` can hold values up to 32,767, so it is the smallest suitable SQL Server integer type for this positive range.

If SQL Server refuses to alter the column because the `CHECK` constraint depends on it, the fix is to:
1. Drop the named `CHECK` constraint on `MaxItems`.
2. Alter `MaxItems` to `SMALLINT`.
3. Re-create the named `CHECK` constraint enforcing `MaxItems > 0`.

The constraint must still exist after the type change.

### Task 3.11 – Replacing the old verification flag

The task asks to add an optional `VerifiedAt` column and then drop the old Yes/No verification column. If SQL Server refuses to drop the old column because a default constraint is attached to it, the fix is to:
1. Find and drop the default constraint attached to the old verification column.
2. Drop the old verification column.
3. Keep `VerifiedAt` as the optional date/time value recording when verification happened.

**Before submission:** replace the descriptions above with the exact error messages and actual constraint names encountered in your own SSMS run, if they differ.

## 7. Product Except Self – Hand Trace

Input:

`nums = [1, 2, 3, 4]`

The prefix value at each index is the product of all elements before that index. The suffix value is the product of all elements after that index.

| Index | Number | Prefix product | Suffix product | Output |
|---:|---:|---:|---:|---:|
| 0 | 1 | 1 | 24 | 24 |
| 1 | 2 | 1 | 12 | 12 |
| 2 | 3 | 2 | 4 | 8 |
| 3 | 4 | 6 | 1 | 6 |

Therefore:

- Prefix array: `[1, 1, 2, 6]`
- Suffix array: `[24, 12, 4, 1]`
- Result: `[24, 12, 8, 6]`

The first solution stores prefix and suffix products in separate arrays. The optimized solution stores prefix products in the output array and uses one running `suffix` variable while traversing from right to left. Both solutions take `O(n)` time. The first uses `O(n)` extra space for the additional arrays; the optimized solution uses `O(1)` extra space, excluding the output array.
