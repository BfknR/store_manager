---
up: "[[PROJECT - Desenvolupament d'aplicacions mòbils per a iOS i Android amb Flutter]]"
---
# Design Doc: Store Manager

## 1. App overview
**Name:** Store Manager
**Platforms:** iOS and Android (Flutter)
**Client:** El Encuentro, a hobby store focused on card games which has many problems with distributors and they want to keep a register of what they order and what they receive.
**Problem it solves:** Distributors sometimes don’t send all the product the store asked for and as they only charge the ones they send, there’s no register of how many they didn’t send.

**Summary:** An app for card-game stores to track orders to distributors: what was ordered, what arrived in each delivery and what is still missing, with filters by distributor, date and product. It also has a calendar of events and releases, and sales stats.

**Stock is not tracked in the app.** The store already manages stock in SumUp, so the app keeps a product list (what can be ordered) but no stock counts.

This app must be ready to be updated adapting to the needs of the store as it’s a custom app for them.

Even though the app is custom-made it must be open for new potential clients.

## 2. Features to develop

| ID  | Feature        | Description                                                                                                                                       | Priority (Must / Should / Could) | Screens |
| --- | -------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------- | ------- |
| F01 | Orders         | Register orders to distributors and their deliveries, see what is still pending, and filter orders by distributor, date and product. Products can be created while making an order. | Must                             | A08–A12 |
| F02 | Invoice Reader | Receive a PDF with an invoice, understand which products have been bought to a distributor and suggest the order or delivery that matches it. | Could                            |         |
| F03 | Data analysis  | Provide graphs and information on how each product is performing, including tournament tickets.                                                   | Could                            | A05     |
| F04 | SumUp API      | Read from the SumUp API which sales have been made, for the stats. Stock stays in SumUp.                                                          | Should                           | A05     |
| F05 | Calendar       | Show a calendar with product releases and the products needed for tournaments.<br>Link to Google Calendar if possible.                            | Must                             | A01, A07 |
| F06 | Products       | A product list (what the store orders), divided by category and collection. No stock.                                                             | Must                             | A02–A04, A06 |

## 3. Screen list
### Summary

| Code | Name                 | Description                                                                                                                                                                    |
| ---- | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| A01  | CalendarScreen       | Main screen of the application. View and manage events and product releases.                                                                                                   |
| A02  | InventoryScreen      | List of all the products the store orders. Opened from the A08 header.                                                                                                         |
| A03  | ProductDetailsScreen | Data of a specific selected product. Release date, distributor’s price, selling price, sold units, units needed for tournaments, units on order, etc.                         |
| A04  | ProductEditingScreen | Updates the data of a product, must have all the fields on ProductDetailsScreen but open to modification. When creating a product it will open a blank version of this screen. |
| A05  | StatsScreen          | A dashboard with several graphs showing information on events and products performance customizable.                                                                           |
| A06  | CollectionScreen     | Products of one collection. Opened from a collection card on A02.                                                                                                              |
| A07  | EventEditingScreen   | Create or edit an event (tournament, release or other). Opened from A01.                                                                                                       |
| A08  | OrdersScreen         | Main tab. Every order to a distributor with its status, with a filter by distributor, date and product.                                                                        |
| A09  | OrderDetailsScreen   | One order: ordered, received and pending units per product, and its deliveries.                                                                                                |
| A10  | OrderEditingScreen   | Create or edit an order. Products can be found by name or EAN, or created on the spot.                                                                                   |
| A11  | DeliveryEditingScreen| Record what arrived from an order, or edit a delivery.                                                                                                                         |
| A12  | DistributorsScreen   | The distributors the store orders from, with a form dialog to add or edit one. Opened from A08.                                                                               |
| A13  | SplashScreen         | First screen: starts Firebase and opens the app or the sign-in screen.                                                                                                        |
| A14  | SignInScreen         | Sign in. For now only "Continue as guest".                                                                                                                                    |

---
### A13 - SplashScreen
**Purpose:** Start the app, as in the class project (receptari).
- Navy background with the app icon, "Store Manager", the version and a status line ("Connecting to the backend...").
- Starts Firebase (`Firebase.initializeApp`). If nobody is signed in it opens A14. Otherwise it loads the store's data ("Loading the store's data...": categories, collections, products, distributors, orders, deliveries and events) and opens the app (A00). It replaces itself, so back never returns to it.
- A14 comes back here after signing in, so the loading happens in one place.
- If Firebase can't start or the data can't be loaded, it says so and shows **Retry**.

### A14 - SignInScreen
**Purpose:** Sign in before using the app, since Firestore only accepts signed-in users.
- The app icon, "STORE MANAGER" and a one-line description, with a full-width **Continue as guest** button at the bottom.
- **Guest** uses Firebase anonymous sign-in: no email or password, but Firebase gives a real user id and the user stays signed in between launches.
- A proper login comes later. A guest account can then be *linked* to an email and password and keeps the same user, so nothing is lost and no screen needs to change but this one.
- Errors show a SnackBar with **Retry**; if guest sign-in is disabled in the Firebase console it says so.

### A00 - Main Scaffold
The three main screens (A08, A01, A05) share the BottomNavigationBar. It has 3 options, shows icons only without labels, and has Calendar in the middle as the screen the app opens on. Pressing back on another tab returns to Calendar.

Secondary screens (A02–A04, A06, A07, A09–A12) open with `Navigator.push` over the whole app, so the bottom bar is hidden while they're open. The sketches show the bar on those screens too, but we decided to keep navigation simple.

| Tab      | Screen |
| -------- | ------ |
| Orders   | A08    |
| Calendar | A01    |
| Stats    | A05    |

Orders took the Inventory tab's place, and the product list (A02) moved to a button in the Orders header: the two swapped places.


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
- **Event pop-up:** tapping an event card opens a dialog showing the category, title, type label, weekday and date, time, "Repeats weekly", players, the products needed (e.g. "8 × Play Booster") and notes.
  - Normal events have **Delete**, **Close** and **Edit** (opens A07). Delete asks for confirmation; for a weekly event it removes every week.
  - Release events (generated from a product) have **Close** and **View product** (opens A03) instead, with a note that the date is changed by editing the product.
  - The day view and the month refresh after the pop-up closes.
- **Add button:** the + opens a small menu with **Add event** (A07) and **Add product** (A04). **Temporary:** while there are no stored events it also offers **Load sample events**. A new event starts on today's date, or on the 1st when another month is shown.
- **Event colours:** by type. Tournament uses the primary navy, Release orange, Other teal.
- **Releases:** every product with a release date automatically appears as an all-day Release event on that date. These events aren't stored separately: to change one, edit the product.
- **Weekly events:** an event can be marked "Repeats weekly" and then shows on the same weekday every week from its start date.

### A07 - EventEditingScreen
**Purpose:** Create or edit an event. It's a form like A04:
- Title\*
- Type\* (Tournament / Release / Other)
- Category (optional)
- Date\*, all-day switch, start and end time
- Repeats weekly
- **Tournament** section, only for tournaments: Players, and the products the tournament uses with the units per player
- Notes

It uses the same pinned Save button, discard confirmation and delete menu as A04.

**Details:**
- New events default to 18:00–21:00. Moving the start time keeps the event's length.
- Times use a 24-hour clock. The end time must be after the start time, and the error shows on the End field.
- With "Repeats weekly" on, a line under the switch says which weekday it repeats on ("Every Friday from this date").
- Editing a weekly event from any of its days edits the whole series, starting from its original first date.
- Deleting a weekly event removes every week; the confirmation says so.
- **Products needed:**
  - "Add product" opens a product picker with a search box.
  - Each product row has a units-per-player stepper (at least 1) and shows the units needed per tournament day (players × units).
  - Players are required once a product is added.
  - It only tells the store how many units to keep aside. It doesn't compare them with stock or warn about overselling (see §6 Rules).

---

### A02 - InventoryScreen
**Purpose:** View and edit the products the store orders, divided by category and collections. There is no stock: this is the product list used by orders and tournaments. It is no longer a tab: it opens from the A08 header.

**Sketch:
![[InventoryScreen.jpg]]
**Actions:**

| Element      | Action                                                                                                                         |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------ |
| AddButton    | Opens ProductEditingScreen(A04) blank.                                                                                         |
| ShowAll      | A toggle that changes between viewing all products or viewing them grouped by collection. Default: grouped by collection.     |
| Scroll Chips | A horizontal list of chips with all the categories on the inventory. Pressing them changes the active category we are viewing. The first chip is "All". |
| Back         | A back button in the header returns to A08.                                                                                    |
| Cards        | 2-column grid of cards. A product card opens ProductDetailsScreen(A03). A collection card opens CollectionScreen(A06). |

**Layout notes:**
- Same header style as before: the number of products (for the selected category) in small text above "INVENTORY", with the show-all toggle on the right, plus the back button since it's now a pushed screen.
- Pull down to reload the products from Firestore.
- **Temporary:** with no products in Firestore yet, it says "No products yet" and offers **Load sample data**, which copies the sample categories, collections and products into Firestore (with their sample ids, so the sample orders and events still find them). It will be removed once the store has entered its own products.
- Cards show the picture, the name, and a short line underneath: the selling price for products, the number of products for collections.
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
**Purpose:** View product details such as sold units, units on order and the amount that must be kept for tournaments.

**Sketch:**
![[ProductDetailScreen.jpg]]

**Actions:**

| Element    | Action                                                   |
| ---------- | -------------------------------------------------------- |
| EditButton | Opens ProductEditingScreen(A04) of the selected product. |
| Back       | Takes you back to A02 (or A06 if opened from a collection). |

**Layout notes:**
- A full-width image at the top (300 px tall), with a placeholder until real images exist. There is no app bar: a round back button floats over the top-left corner of the image.
- The category name is shown in small coloured text above the full product name.
- The fields are shown in three groups:
  - **Needed for tournaments until** the end of the reserve window (see §6 Rules), **On order** (pending units across every order) and **Sales** (counted from the sales).
  - Selling price and Distributor price.
  - Release date, Collection, Type and EAN.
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
  - Category\* (dropdown).
  - Collection (dropdown with only that category's collections, plus "None"). It resets when the category changes.
  - Type\* (dropdown).
  - Name\*.
  - EAN (optional), typed or pasted. Numbers only.
- **Prices:**
  - Selling price\* and Distributor price, in €. Both comma and dot work as the decimal separator.
  - A live **Margin** line below them: selling − distributor, in € and %.
- **Dates:** Release date opens a date picker and can be cleared.
- **Save** is a full-width button pinned to the bottom, above the keyboard. It's disabled until something has changed.

**Actions:**

| Element      | Action                                                                                   |
| ------------ | ---------------------------------------------------------------------------------------- |
| SaveButton   | Checks the required fields (\*), non-negative prices and a valid EAN that no other product has, saves, and closes the screen. A03 and A02 show the change straight away. |
| Close / Back | With unsaved changes, asks "Discard changes?" first.                                     |
| Delete       | Asks for confirmation, deletes the product, and returns to A02.                          |

**Opening it:**
- The A03 edit button opens it with the product filled in.
- The A02 **+** opens it blank, with the category already set if a category chip is selected.
- The A01 add menu (**Add product**) also opens it blank.
- Products can also be created from the order form (A10) with a shorter form, see A10.

Saves and deletes go to Firestore. Save shows a spinner while waiting, and if it fails a SnackBar offers **Retry** and the form stays open. A03 follows the product live (Firestore snapshots), like the detail screen in the class project.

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
  4. **Revenue by category:** a pie chart with a legend.
- **Calculations:**
  - Revenue = units × selling price.
  - Profit = units × (selling price − distributor price).
  - Both use the prices at the time of the sale.
- **Package:** [`fl_chart`](https://pub.dev/packages/fl_chart) draws the charts.

**Sample data:** until SumUp is connected (Phase 6), sales come from a generated list in `sample_data.dart`.
- It covers every day from Jan 1, 2025 to today, with more sales on Fridays and weekends.
- A product is only sold from its release date.
- A03 counts sold units from these sales.

---

### A08 - OrdersScreen
**Purpose:** Keep track of what was ordered to each distributor and what is still missing. This is the store's main priority, so it is the first tab.

| Element       | Action                                                                                  |
| ------------- | --------------------------------------------------------------------------------------- |
| Order cards   | Newest first. Each shows the order title (or the distributor when it has none), the distributor, order and expected dates, a status label (Pending grey, Partial orange, Complete green), a progress bar and "X of Y units received · Z pending". Tapping one opens A09. |
| Filter        | Narrows the list, see below.                                                            |
| Products      | A button in the header opens the product list (A02). It took the place of the Orders button that A02 used to have. |
| Distributors  | A truck button in the header opens A12.                                                |
| Account       | A person button in the header shows who is signed in and has **Sign out** (back to A14). A guest is warned that a signed-out guest account can't be recovered. |
| AddButton     | Opens A10 blank. With no distributors yet, a message offers to add one first.          |

**Layout notes:**
- No app bar, like A01 and A05. The header shows the number of orders shown (after the filter) in small text above "ORDERS", with the Products, Distributors and Account buttons on the right.

**Filter:** below the header, all orders are shown by default.
- **Search box** ("Search products, titles or notes"): keeps orders whose title, notes or product names contain every typed word, ignoring case and accents, or that have a product whose EAN starts with the typed digits (from the third digit). "delta reign" shows every order with a Delta Reign product.
- **Chips** in a row that scrolls sideways. Each opens a bottom sheet; an active chip turns navy, shows what's chosen and has a ✕ to clear it.
  - **Distributor:** one or several distributors (ticks). None ticked means all.
  - **Date** (order date): All time, This month, Last 3 months, This year, or a custom range.
  - **Status:** one or several of Pending, Partial and Complete. None ticked means all.
  - **Hide complete:** an on/off chip, for a quick look at what's still open.
- **Clear** at the end of the row removes every filter and the search.
- With a filter on, the header says "2 of 4 orders".
- No results: "No orders match these filters" with a **Clear filters** button.
- No orders at all: "No orders yet". **Temporary:** with an empty database it also offers **Load sample orders**.
- Pull down to reload the orders from Firestore.
- Filters stay while the app is open (also when switching tabs) and reset when it restarts.

### A09 - OrderDetailsScreen
**Purpose:** The register of one order.
- Title (when set), distributor, status, order date, expected date, total cost and notes.
- **Products:** one card per product with its cost each and **Ordered / Received / Pending**. Pending is red while units are missing.
- **Deliveries:** date, units and notes of each delivery, oldest first. Tapping one opens it in A11.
- The edit button (app bar) opens A10. **Record delivery** (floating button) opens A11 blank; it's hidden once the order is complete.

### A10 - OrderEditingScreen
**Purpose:** Create or edit an order. Same pattern as A04 (pinned Save, discard confirmation, delete menu).
- **Title** (optional), e.g. "First order of Pokémon Delta Reign", so orders are easier to recognise. Without one, the order shows its distributor and date.
- Distributor\* (preselected when there's only one), Order date\* (today by default), Expected date (can be cleared).
- **Products:** "Add product" opens the product picker. Each product has its cost each (starts at the product's distributor price, comma or dot) and an ordered-units stepper (at least 1). The order total is shown below.
- At least one product is required.
- A product that already has received units can't be removed.
- An order with deliveries can't be deleted: its deliveries are deleted first, so the register of what arrived isn't lost by accident.

**Adding products quickly:** the order form must not make you leave it to create a product first.
- The picker has one search box that matches the name, the category or the **EAN**. Distributors' catalogues, order sheets and invoices list each product's EAN, so it can be typed or pasted before the product has arrived.
- **Suggestions while typing:** a list under the search box updates with every character, so the user can stop typing as soon as the product shows up.
  - From the first character for names and categories, and from the third digit for EANs (fewer digits match too much).
  - Digits match from the start of the EAN, also counting the leading 0 of a 12-digit code; text matches anywhere in the name or category, ignoring case and accents ("pokemon" finds "Pokémon").
  - Several words can match separately, each in the name or the category: "pokemon booster" finds "Stellar Tides - Booster" in Pokémon.
  - Order: exact EAN, then EANs that start with what was typed, then names that start with it, then names that contain it, then categories that contain it, then products where every word matches. Up to 8 suggestions. With an empty search, every product is listed by name.
  - Each suggestion shows the name, the category and the EAN, with the typed part in bold, and the last cost it was ordered at.
  - Products already in the order are marked "In order" and can't be added twice.
  - Tapping a suggestion adds it to the order. A full, valid EAN that matches exactly is added straight away, without tapping.
  - **Create product** is always the last row, so it's available even when there are suggestions that aren't the right one.
- If nothing matches, **Create product** opens a short form inside the picker: Category\*, Type\*, Name\*, Selling price\* and Cost\* (this order's cost, also saved as the distributor price), with the EAN or the name already filled in from the search. Saving creates the product and adds it to the order.
- Collection, release date and image can be added later in A04.
- There is no camera scanning: the EAN is always typed or pasted.
- Looking up an unknown EAN on the internet is left out for now: the free databases have poor coverage of card-game products (a One Piece TCG code tested on 2026-11-29 wasn't found in any of them), and the good ones are paid.

### A11 - DeliveryEditingScreen
**Purpose:** Record what arrived from an order.
- Date\* (today by default) and notes (e.g. what was missing from the invoice).
- One stepper per product of the order. A new delivery starts with every pending unit, since full deliveries are the usual case; lower the ones that didn't arrive. Each row says how many will still be pending.
- Save shows the total units and needs at least one.
- **Saving** records what arrived and sets each received product's distributor price to this order's cost. It doesn't change any stock: stock is managed in SumUp.
- **Deleting** a delivery puts its units back as pending on the order.

### A12 - DistributorsScreen
**Purpose:** Manage the distributors.
- A list sorted by name, with email and phone, and the number of orders.
- Tapping one, or the +, opens a dialog with Name\*, Email, Phone and Notes.
- **Delete** is only offered for a distributor with no orders.

---

## 4. Backend endpoints

I will mainly use a Firebase database for most the data saved on the app.
**Auth:** Firebase Auth. For now only anonymous (guest) sign-in, which must be enabled in the console (Authentication → Sign-in method → Anonymous). It will grow into email accounts, each linked to its store, once new clients join.
I also have plans to connect it to the SumUp API which is the one used by the store to manage sales and stock. The app only reads sales from it, for the stats.


## 5. Technical decisions
Based on the class project (receipts_app).

| Topic       | Choice                                                                                       |
| ----------- | -------------------------------------------------------------------------------------------- |
| Navigation  | `Navigator` (push/pop) for detail screens. Bottom bar handled by `HomeScreen` with `IndexedStack` |
| State       | `setState`                                                                                   |
| Code layout | `lib/screens`, `lib/widgets`, `lib/models`, `lib/data` (`catalog.dart`, sample data), `lib/utils` (formatting, order and tournament calculations), `lib/repositories`, `lib/styles/app_styles.dart` |
| Tests       | `test/stock_calculations_test.dart` covers order status and the units needed for tournaments; `test/ean_test.dart` covers EAN checking, normalising and prefix search. The calculations take the lists as parameters, so they work the same with Firebase. |
| Styles      | Shared colours, text styles, separators and the app theme in `AppStyles` (see Colours below) |
| Packages    | `table_calendar` for the A01 month grid, `fl_chart` for the A05 charts, `firebase_core`, `firebase_auth`, `cloud_firestore` |
| App ID      | `dev.ajproductions.storemanager` on iOS and Android (replaces the course's `cat.cifovirtual.*`) |
| Firebase    | Project `store-manager-ajproductions`, Firestore in a Europe location, started in production mode. Rules are in `firestore.rules` (deployed with `firebase deploy --only firestore:rules`): for now any signed-in user can read and write `stores/…`; per-store rules come later. Set up with `flutterfire configure`, which generated `lib/firebase_options.dart` and the iOS/Android config files. The splash screen (A13) initialises Firebase. Free Spark plan until Cloud Functions are needed. |

### Colours
Taken from the store's website ([elencuentro.infrecuentes.es](https://elencuentro.infrecuentes.es)).

| Colour       | Hex       | Used for                                                                 |
| ------------ | --------- | ------------------------------------------------------------------------ |
| Navy         | `#1C406D` | App bars, bottom bar, big screen titles, selected chips and periods, image placeholders, Tournament events |
| Red          | `#CA0013` | + buttons and the selected tab in the bottom bar                         |
| Cream        | `#F4E9C9` | Page background                                                          |
| Light cream  | `#FFF9E9` | Cards, sheets and dialogs                                                |
| Orange       | `#EA8724` | Release events, charts                                                   |
| Teal         | `#3F707C` | Other events, charts                                                     |
| Light blue / Yellow | `#62C4F8` / `#C99A00` | Charts                                              |

Status colours keep their meaning: red for errors and missing units, green for profit and complete orders, orange for partial orders.

## 6. Data model
- **Category** groups products: each game is a category, and so is **Accessories** (sleeves, playmats…). A **collection** is a set or expansion within a category.
- Data is stored per store, under `stores/{storeId}/`, once Firebase is connected.

### Models

| Model        | Fields                                                                                                                         |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------ |
| `ProductCategory` | id, name. Called `ProductCategory` in code because Flutter already has a `Category` class.                            |
| `Collection` | id, categoryId, name, releaseDate?                                                                                             |
| `Product`    | id, name, categoryId, collectionId?, type, ean?, imageUrl?, releaseDate?, distributorPrice, sellingPrice. No stock.        |
| `StoreEvent` | id, title, type, categoryId?, start, end?, allDay, repeatsWeekly, notes?, productId? (set on automatic release events), players?, reserve (list of `ReserveLine`) |
| `ReserveLine` (inside StoreEvent) | productId, unitsPerPlayer                                                                         |
| `Sale`       | id, productId, date, units, unitPrice, unitCost (prices at the time of the sale), sumupId? (set when read from SumUp)          |
| `Distributor`| id, name, email?, phone?, notes?                                                                                               |
| `Order`      | id, title?, distributorId, orderDate, expectedDate?, notes?, lines (list of `OrderLine`)                                               |
| `OrderLine` (inside Order) | productId, orderedUnits, unitCost (what this distributor charges)                                                |
| `Delivery`   | id, orderId, date, notes?, lines (list of `DeliveryLine`). An order can have several deliveries.                              |
| `DeliveryLine` (inside Delivery) | productId, receivedUnits                                                                                   |

Firestore collections under `stores/{storeId}/`: `categories`, `collections`, `products`, `events`, `sales`, `distributors`, `orders`, `deliveries`. Lines are stored inside their order, delivery or event, not as separate collections.

### Rules
- **Stock is not tracked.** The store manages it in SumUp. Deliveries and sales don't change anything on the product.
- **EAN** is optional and unique: two products can't share one. It's how the A10 search finds a product by code.
  - It's the number printed under the barcode. 8, 12 (UPC-A, used by US products) or 13 digits are accepted, and the last digit must be a valid check digit, which catches typos.
  - Spaces and dashes are removed when saving, and a 12-digit code is stored with a leading 0 as 13 digits, so both forms of the same code match.
- **Sold units** are no longer stored: they are the sum of the product's sales.
- **Distributor price** on the product is the latest cost. The real cost of each order is on its order line, so the same product can come from different distributors at different prices. A product has no default distributor. When a delivery is saved, the received products take that order's cost as their distributor price.
- **Orders:**
  - **Received** = sum of the delivery lines for that product in that order.
  - **Pending** = ordered − received, never below 0 (if they send extra). This is the register of what the distributor didn't send.
  - **Status** is calculated, not stored: *Pending* (nothing received), *Partial* (some received) or *Complete* (everything received).
  - There is no "close order" action for now.
  - **Title** is optional. Without one, the order is named by its distributor and date.
- **Units needed for tournaments:**
  - A tournament sets its expected players and, for each product it uses, the units per player. For example, FNM with 8 players and 1 booster each needs 8 boosters.
  - **Needed** units of a product = players × units per player, for every tournament that uses it, from today until the next collection of the product's category is released (that day not included). Each week of a weekly tournament counts once.
  - If that category has no upcoming collection date, it covers the next 4 weeks.
  - It's only a number of packs to keep aside. It isn't compared with stock, and there's no warning for overselling.

### Repositories
Following the class project (receptari): one abstract class per kind of data and a Firebase version of it, in `lib/repositories`. Each reads and writes `stores/{storeId}/…`; `storeId` is fixed to `el-encuentro` until stores have real accounts.

| Repository | Firebase version | Data |
| ---------- | ---------------- | ---- |
| `CatalogRepository` | `FirebaseCatalogRepository` | categories, collections |
| `ProductRepository` | `FirebaseProductRepository` | products (with `watchProduct` for A03) |
| `DistributorRepository` | `FirebaseDistributorRepository` | distributors |
| `OrderRepository` | `FirebaseOrderRepository` | orders and deliveries (lines stored inside each document) |
| `EventRepository` | `FirebaseEventRepository` | events (a weekly event is one document; release events aren't stored) |

Documents use the item's id as their id and its `toJson()` as their data.

**Catalog** (`lib/data/catalog.dart`) keeps an in-memory copy of the categories, collections and products, loaded through the repositories by the splash screen and updated on every save or delete. Widgets that look a product up while they build (order cards, pickers, the calendar) read this copy instead of waiting for Firestore.

**Purchases** (`lib/data/purchases.dart`) does the same for distributors, orders and deliveries, and **Events** (`lib/data/events.dart`) for the calendar's events (with `eventsForDay`, which adds the weekly repeats and the release events built from products). Every save or delete waits for Firestore first and only then updates the copy, so a failed write never shows data that isn't stored. Saving a delivery also saves the new distributor price of its products.

Forms that write (A04, A07, A10, A11, the A12 dialog and the picker's Create product) show a spinner on their button while waiting. If the write fails, the form stays open with **Retry** (a SnackBar, or an error line in the A12 dialog).

**Still sample data** (`lib/data/sample_data.dart`, generated when the app starts): sales, until SumUp is connected.

**Temporary sample-data buttons** (`lib/data/sample_data_loader.dart`): with an empty database, A02 offers **Load sample data** (catalog), A08 **Load sample orders** (distributors, orders and deliveries) and the A01 add menu **Load sample events**. They keep the sample ids so everything still links up, and will be removed once the store has entered its own data.
