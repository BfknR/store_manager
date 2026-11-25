---
up: "[[PROJECT - Desenvolupament d'aplicacions mòbils per a iOS i Android amb Flutter]]"
---
# Design Doc: Store Manager

## 1. App overview
**Name:** Store Manager
**Platforms:** iOS and Android (Flutter)
**Client:** El Encuentro, a hobby store focused on card games which has many problems with distributors and they want to keep a stock register on what they order and what they receive.
**Problem it solves:** Distributors sometimes don’t send all the product the store asked for and as they only charge the ones they send, there’s no register of how many they didn’t send.

**Summary:** An inventory application focused on card games with filters by games and collections. It needs to register amount of stock ordered to the distributors (allowing different ones for each product), received product and product left.

This app must be ready to be updated adapting to the needs of the store as it’s a custom app for them.

Even though the app is custom-made it must be open for new potential clients.

## 2. Features to develop

| ID  | Feature        | Description                                                                                                                                       | Priority (Must / Should / Could) | Screens |
| --- | -------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------- | ------- |
| F01 | Inventory      | Register, add, remove and view stock of different products.                                                                                       | Must                             |         |
| F02 | Invoice Reader | Receive a PDF with an invoice, understand which products have been bought to a distributor and suggest an inventory modification to adjust to it. | Could                            |         |
| F03 | Data analysis  | Provide graphs and information on how each product is performing, including tournament tickets.                                                   | Could                            |         |
| F04 | SumUp API      | Read from sumup api which purchases have been made and link the inventory to it.                                                                  | Should                           |         |
| F05 | Calendar       | Show a calendar with product releases and product needed for events.<br>Link to Google Calendar if possible.                                      | Must                             |         |

## 3. Screen list
### Summary

| Code | Name                 | Description                                                                                                                                                                    |
| ---- | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| A01  | CalendarScreen       | Main screen of the application. View and manage events and product releases.                                                                                                   |
| A02  | InventoryScreen      | List of all the different products registered in the inventory.                                                                                                                |
| A03  | ProductDetailsScreen | Data of a specific selected product. Release date, distributor’s price, selling price, sold units, available units, etc.                                                       |
| A04  | ProductEditingScreen | Updates the data of a product, must have all the fields on ProductDetailsScreen but open to modification. When creating a product it will open a blank version of this screen. |
| A05  | StatsScreen          | A dashboard with several graphs showing information on events and products performance customizable.                                                                           |
| A06  | CollectionScreen     | Products of one collection. Opened from a collection card on A02.                                                                                                              |
| A07  | EventEditingScreen   | Create or edit an event (tournament, release or other). Opened from A01.                                                                                                       |

---
### A00 - Main Scaffold
The three main screens (A01, A02, A05) share the BottomNavigationBar. It has 3 options, shows icons only without labels, and has Calendar in the middle as the screen the app opens on. Pressing back on another tab returns to Calendar.

Secondary screens (A03, A04, A06, A07) open with `Navigator.push` over the whole app, so the bottom bar is hidden while they're open. The sketches show the bar on those screens too, but we decided to keep navigation simple.

| Tab       | Screen |
| --------- | ------ |
| Inventory | A02    |
| Calendar  | A01    |
| Stats     | A05    |


### A01 - CalendarScreen
**Purpose:** View and edit events (Tournaments and product releases).
**Sketch:**
![[CalendarScreen.jpg]]
![[DayView.jpg]]
**Actions:**

| Element     | Action                                                                          |
| ----------- | ------------------------------------------------------------------------------- |
| AddButton   | Gives the option to add an event or a product.                                  |
| ViewEvent   | Tapping an event opens a detail pop-up with info on this event.                 |
| CheckDate   | Tapping on a date opens a day view that shows all events happening that day.    |
| BackToMonth | When day view is open, a back button appears that takes you back to month view. |

**Design (agreed):**
- **Package:** the month grid uses [`table_calendar`](https://pub.dev/packages/table_calendar). We draw the header, event bars, day view, pop-up and add menu ourselves.
- **Month view:**
  - No app bar. The header shows the year in small text above the month name, as in the sketch, with ‹ › arrows; swiping left or right also changes month.
  - The week starts on Monday, and today is highlighted.
  - Each day cell shows up to 2 small coloured event bars with a shortened title, plus "+N" when there are more.
- **Day view:** tapping a day opens a bottom sheet covering about 85 % of the screen. It shows the weekday, the date, and one card per event (title, time, type). Swiping it down or tapping outside returns to the month.
- **Event pop-up:** tapping an event card opens a dialog showing the game, title, type label, weekday and date, time, "Repeats weekly" and notes.
  - Normal events have **Delete**, **Close** and **Edit** (opens A07). Delete asks for confirmation; for a weekly event it removes every week.
  - Release events (generated from a product) have **Close** and **View product** (opens A03) instead, with a note that the date is changed by editing the product.
  - The day view and the month refresh after the pop-up closes.
- **Add button:** the + opens a small menu with **Add event** (A07) and **Add product** (A04). A new event starts on today's date, or on the 1st when another month is shown.
- **Event colours:** by type. Tournament uses the primary purple, Release orange, Other grey.
- **Releases:** every product with a release date automatically appears as an all-day Release event on that date. These events aren't stored separately: to change one, edit the product.
- **Weekly events:** an event can be marked "Repeats weekly" and then shows on the same weekday every week from its start date.

### A07 - EventEditingScreen
**Purpose:** Create or edit an event. It's a form like A04:
- Title\*
- Type\* (Tournament / Release / Other)
- Game (optional)
- Date\*, all-day switch, start and end time
- Repeats weekly
- Notes

It uses the same pinned Save button, discard confirmation and delete menu as A04.

**Details:**
- New events default to 18:00–21:00. Moving the start time keeps the event's length.
- Times use a 24-hour clock. The end time must be after the start time, and the error shows on the End field.
- With "Repeats weekly" on, a line under the switch says which weekday it repeats on ("Every Friday from this date").
- Editing a weekly event from any of its days edits the whole series, starting from its original first date.
- Deleting a weekly event removes every week; the confirmation says so.

---

### A02 - InventoryScreen
**Purpose:** View and edit products, divided by category and collections.

**Sketch:
![[InventoryScreen.jpg]]
**Actions:**

| Element      | Action                                                                                                                         |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------ |
| AddButton    | Gives the option to add an event or a product.                                                                                 |
| ShowAll      | A toggle that changes between viewing all products or viewing them grouped by collection. Default: grouped by collection.     |
| Scroll Chips | A horizontal list of chips with all the categories on the inventory. Pressing them changes the active category we are viewing. The first chip is "All games". |
| Cards        | 2-column grid of cards. A product card opens ProductDetailsScreen(A03). A collection card opens CollectionScreen(A06). |

**Layout notes:**
- No app bar, like A01 and A05. The header shows the number of products (for the selected game) in small text above "INVENTORY", with the show-all toggle on the right.
- Cards show the picture, the name, and a short line underneath: stock for products (red when it's 0), the number of products for collections.
- Until real images exist, cards show a placeholder icon chosen by product type.
- In grouped mode, products without a collection (e.g. accessories) show as normal product cards after the collection cards.

### A06 - CollectionScreen
**Purpose:** Show the products of a single collection, in the same 2-column grid as A02.

| Element | Action                                        |
| ------- | --------------------------------------------- |
| Cards   | Pressing a product opens ProductDetailsScreen(A03). |
| Back    | Takes you back to A02.                        |

---

### A03 - ProductDetailsScreen
**Purpose:** View product details such as sold units, stock left and amount that must be kept for tournaments.

**Sketch:**
![[ProductDetailScreen.jpg]]

**Actions:**

| Element    | Action                                                   |
| ---------- | -------------------------------------------------------- |
| EditButton | Opens ProductEditingScreen(A04) of the selected product. |
| Back       | Takes you back to A02 (or A06 if opened from a collection). |

**Layout notes:**
- A full-width image at the top (300 px tall), with a placeholder until real images exist. There is no app bar: a round back button floats over the top-left corner of the image.
- The game name is shown in small coloured text above the full product name.
- The fields are shown in three groups:
  - Stock (red when it's 0) and Sales.
  - Selling price and Distributor price.
  - Release date, Collection and Type.
- Units reserved for tournaments will be added when the tournament reserve is implemented (services phase).
- The edit button is a round floating button with a pencil, at the bottom right.

---

### A04 - ProductEditingScreen
**Purpose:** Create a new product or edit an existing one.

**Sketch:** (superseded by the design below)
![[ProductEditingScreen.jpg]]

**Layout:** a regular form screen that opens over the whole app.
- **App bar** with a ✕ close button and the title "Edit product" or "New product". When editing, a ⋮ menu has **Delete product**.
- **Image box** (160 px) with the product-type placeholder. Adding an image is disabled until Firebase Storage exists.
- **Product:**
  - Game\* (dropdown).
  - Collection (dropdown with only that game's collections, plus "None"). It resets when the game changes.
  - Type\* (dropdown).
  - Name\*.
- **Stock:** Stock and Sales use a − / number / + stepper, and you can also type the number. When editing, a "was X" line appears under a changed value.
- **Prices:**
  - Selling price\* and Distributor price, in €. Both comma and dot work as the decimal separator.
  - A live **Margin** line below them: selling − distributor, in € and %.
- **Dates:** Release date opens a date picker and can be cleared.
- **Save** is a full-width button pinned to the bottom, above the keyboard. It's disabled until something has changed.

**Actions:**

| Element      | Action                                                                                   |
| ------------ | ---------------------------------------------------------------------------------------- |
| SaveButton   | Checks the required fields (\*) and non-negative numbers, saves, and closes the screen. A03 and A02 show the change straight away. |
| Close / Back | With unsaved changes, asks "Discard changes?" first.                                     |
| Delete       | Asks for confirmation, deletes the product, and returns to A02.                          |

**Opening it:**
- The A03 edit button opens it with the product filled in.
- The A02 **+** opens it blank, with the game already set if a game chip is selected.

Until Firebase is connected, saves and deletes stay in memory and are lost when the app restarts.

---

### A05 - StatsScreen
**Purpose:** A dashboard with several graphs showing information on events and products performance customizable. It will start with some default charts to avoid overscoping.

**Sketch:**
![[StatsScreen.jpg]]

**Design (agreed):**
- **Header:** no app bar, like A01. The period's name sits in small text above "STATS", for example "November 2026".
- **Period selector:** **Week / Month / Year**, defaulting to Month. It always shows the current period (this week from Monday, this month, this year).
- **Fixed charts for now.** The dashboard isn't customizable yet, so the sketch's + button is left out. From top to bottom:
  1. **Two cards side by side:**
     - **Sales:** units sold, revenue, and profit underneath.
     - **Best day:** the date with the most revenue in the period, with its revenue. It says "Today" when that's today.
  2. **Revenue chart:** a line of revenue for this period (per day for Week and Month, per month for Year). A grey dashed line shows the previous period on the same axis to compare. The current line stops at today.
  3. **Top products:** the 5 products with the most units sold in the period, as horizontal bars.
  4. **Revenue by game:** a pie chart with a legend.
- **Calculations:**
  - Revenue = units × selling price.
  - Profit = units × (selling price − distributor price).
  - Both use the prices at the time of the sale.
- **Package:** [`fl_chart`](https://pub.dev/packages/fl_chart) draws the charts.

**Sample data:** until SumUp is connected (Phase 6), sales come from a generated list in `sample_data.dart`.
- It covers every day from Jan 1, 2025 to today, with more sales on Fridays and weekends.
- A product is only sold from its release date.
- The sample sales don't match each product's `soldUnits`. Both will come from the same source once sales are real.

---

## 4. Backend endpoints

I will mainly use a Firebase database for most the data saved on the app.
This will evolve into Firebase Auth once new clients join it.
I also have plans to connect it to the SumUp API which is the one used by the store to manage sales.


## 5. Technical decisions
Based on the class project (receipts_app).

| Topic       | Choice                                                                                       |
| ----------- | -------------------------------------------------------------------------------------------- |
| Navigation  | `Navigator` (push/pop) for detail screens. Bottom bar handled by `HomeScreen` with `IndexedStack` |
| State       | `setState`                                                                                   |
| Code layout | `lib/screens`, `lib/widgets`, `lib/models`, `lib/data` (sample data), `lib/repositories`, `lib/styles/app_styles.dart` |
| Styles      | Shared colours, text styles and separators in `AppStyles`                                    |
| Packages    | `table_calendar` for the A01 month grid, `fl_chart` for the A05 charts                      |

## 6. Data model
The first version only has what the screens need. Orders, deliveries, distributors and the tournament reserve will be added when the services are implemented.

- **Category** means a game, and **collection** means a set or expansion within that game.
- Data will be stored per store (`stores/{storeId}/...`) once Firebase is connected.

| Model        | Fields                                                                                                                         |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------ |
| `Game`       | id, name                                                                                                                       |
| `Collection` | id, gameId, name, releaseDate?                                                                                                 |
| `Product`    | id, name, gameId, collectionId?, type, imageUrl?, releaseDate?, distributorPrice, sellingPrice, stock, soldUnits               |
| `StoreEvent` | id, title, type, gameId?, start, end?, allDay, repeatsWeekly, notes?, productId? (set on automatic release events) |
| `Sale`       | id, productId, date, units, unitPrice, unitCost (prices at the time of the sale)                                               |

Until Firebase is connected, the screens read sample data from `lib/data/sample_data.dart`.
