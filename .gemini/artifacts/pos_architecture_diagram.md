# POS Screen Layout Architecture

## Desktop Layout (≥ 900px)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          No AppBar on Desktop                           │
└─────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│  ┌──────────────┬──────────────┬──────────────┐                       │
│  │              │              │              │                       │
│  │   PRODUCTS   │     CART     │   PAYMENT    │                       │
│  │   (flex: 2)  │   (flex: 2)  │   (flex: 1)  │                       │
│  │              │              │              │                       │
│  ├──────────────┼──────────────┼──────────────┤                       │
│  │              │              │              │                       │
│  │ ┌──────────┐ │ Order #12345 │ Payment      │                       │
│  │ │Item List │ │              │ Method       │                       │
│  │ └──────────┘ │ Customer:    │ ┌──┬──┐     │                       │
│  │              │ Walk-in      │ │💵│💳│     │                       │
│  │ ┌──────────┐ │              │ └──┴──┘     │                       │
│  │ │🔍 Search │ │ ┌──────────┐ │ ┌──┬──┐     │                       │
│  │ │  + Scan  │ │ │ Product  │ │ │QR│💰│     │                       │
│  │ └──────────┘ │ │  Image   │ │ └──┴──┘     │                       │
│  │              │ │          │ │              │                       │
│  │ Featured     │ │ Name     │ │ Amount       │                       │
│  │ Categories   │ │ $10.00   │ │ $ _____     │                       │
│  │ Digital      │ │ [- 2 +]  │ │              │                       │
│  │              │ └──────────┘ │ Balance      │                       │
│  │ ┌──┬──┐     │              │ $ 0.00       │                       │
│  │ │  │  │     │ ┌──────────┐ │              │                       │
│  │ │P1│P2│     │ │ Product  │ │ Customer     │                       │
│  │ └──┴──┘     │ │  Image   │ │ Info         │                       │
│  │ ┌──┬──┐     │ │          │ │ Deposit: $50 │                       │
│  │ │  │  │     │ │ Name     │ │ Points: 100  │                       │
│  │ │P3│P4│     │ │ $15.00   │ │              │                       │
│  │ └──┴──┘     │ │ [- 1 +]  │ │              │                       │
│  │              │ └──────────┘ │ ┌──────────┐ │                       │
│  │              │              │ │Complete  │ │                       │
│  │              │ ───────────  │ │  Sale    │ │                       │
│  │              │ Subtotal $25 │ └──────────┘ │                       │
│  │              │ Discount  $0 │ ┌────┬─────┐ │                       │
│  │              │ Tax      $2  │ │Hold│Cancel│ │                       │
│  │              │ ───────────  │ └────┴─────┘ │                       │
│  │              │ Total   $27  │              │                       │
│  │              │              │              │                       │
│  └──────────────┴──────────────┴──────────────┘                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
                          No Bottom Bar on Desktop
```

## Mobile Layout (< 600px)

```
┌─────────────────────────────────┐
│ ☰  POS                      ⋮  │  ← AppBar
└─────────────────────────────────┘

┌─────────────────────────────────┐
│ 🔍 Search products...      📷  │  ← Search Bar
└─────────────────────────────────┘

┌─────────────────────────────────┐
│ Featured │ Categories │ Digital │  ← Category Tabs
└─────────────────────────────────┘

┌─────────────────────────────────┐
│                                 │
│  ┌──────┬──────┐               │
│  │      │      │               │
│  │  P1  │  P2  │               │  ← Product Grid
│  │      │      │               │     (Full Width)
│  └──────┴──────┘               │
│  ┌──────┬──────┐               │
│  │      │      │               │
│  │  P3  │  P4  │               │
│  │      │      │               │
│  └──────┴──────┘               │
│                                 │
│                                 │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│ 🛒 3 items        Total: $27.00 │  ← Bottom Bar
│ [❌] [⏸] [💰 Checkout]         │
└─────────────────────────────────┘
```

## Component Hierarchy

```
POSScreen
├── LayoutBuilder
│   ├── Desktop (≥ 900px)
│   │   └── POSDesktopLayout
│   │       ├── POSProductColumn (flex: 2)
│   │       │   ├── Header ("Item List")
│   │       │   ├── Search Bar + Scan
│   │       │   ├── CategoryTabs
│   │       │   ├── Breadcrumb (conditional)
│   │       │   └── ProductGrid / DigitalItemsGrid
│   │       │
│   │       ├── POSCartColumn (flex: 2)
│   │       │   ├── Header (Order # + Customer)
│   │       │   ├── Cart Items List
│   │       │   │   ├── CartItem 1
│   │       │   │   ├── CartItem 2
│   │       │   │   └── CartItem N
│   │       │   └── Cart Summary
│   │       │       ├── Subtotal
│   │       │       ├── Discount
│   │       │       ├── Tax
│   │       │       └── Grand Total
│   │       │
│   │       └── POSPaymentColumn (flex: 1)
│   │           ├── Header ("Payment")
│   │           ├── Payment Methods
│   │           │   ├── Cash
│   │           │   ├── Card
│   │           │   ├── QR Code
│   │           │   └── Wallet
│   │           ├── Amount Input
│   │           ├── Balance Display
│   │           ├── Customer Info
│   │           └── Action Buttons
│   │               ├── Complete Sale
│   │               ├── Hold
│   │               └── Cancel
│   │
│   └── Mobile (< 600px)
│       └── POSMobileLayout
│           ├── Search Bar
│           ├── CategoryTabs
│           └── ProductGrid / DigitalItemsGrid
│
├── AppBar (mobile only)
└── POSBottomBar (mobile only)
```

## Responsive Breakpoints

```
0px                600px              900px              ∞
 │                  │                  │                 │
 │    MOBILE        │     TABLET       │    DESKTOP      │
 │                  │                  │                 │
 │  Vertical        │   2-Column       │   3-Column      │
 │  Layout          │   (Future)       │   Layout        │
 │  + Bottom Bar    │                  │   No Bottom Bar │
 │  + AppBar        │                  │   No AppBar     │
 │                  │                  │                 │
```

## State Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     POSScreen State                         │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ • _products: List<Map>                                │  │
│  │ • _categories: List<Map>                              │  │
│  │ • _cart: List<Map>                                    │  │
│  │ • _subtotal, _discount, _tax, _grandTotal: double    │  │
│  │ • _selectedCustomer: Map?                             │  │
│  │ • _orderNumber: String                                │  │
│  └───────────────────────────────────────────────────────┘  │
│                           │                                 │
│                           ▼                                 │
│  ┌───────────────────────────────────────────────────────┐  │
│  │              Shared Across Layouts                    │  │
│  └───────────────────────────────────────────────────────┘  │
│         │                    │                    │          │
│         ▼                    ▼                    ▼          │
│  ┌──────────┐        ┌──────────┐        ┌──────────┐      │
│  │ Product  │        │   Cart   │        │ Payment  │      │
│  │  Column  │        │  Column  │        │  Column  │      │
│  └──────────┘        └──────────┘        └──────────┘      │
│                                                             │
│  Callbacks:                                                 │
│  • onProductTap → _addToCart()                             │
│  • onUpdateQuantity → _updateCartItemQuantity()            │
│  • onRemoveItem → _removeFromCart()                        │
│  • onCheckout → _completeDesktopSale()                     │
│  • onClearCart → _clearCart()                              │
└─────────────────────────────────────────────────────────────┘
```

## Design System Colors

```
Primary Colors:
┌────────────────────────────────────────┐
│ Primary Blue:  #2D71F8  ████████████  │
│ Success Green: #10B981  ████████████  │
│ Warning Orange:#F59E0B  ████████████  │
│ Error Red:     #EF4444  ████████████  │
└────────────────────────────────────────┘

Greyscale:
┌────────────────────────────────────────┐
│ 900 (Text):    #030712  ████████████  │
│ 800 (BG Dark): #1F2937  ████████████  │
│ 700:           #374151  ████████████  │
│ 600:           #4B5563  ████████████  │
│ 400 (Text 2):  #6A7282  ████████████  │
│ 200 (Border):  #E5E7EB  ████████████  │
│ 100:           #F3F4F6  ████████████  │
│ 50 (BG Light): #F9FAFB  ████████████  │
│ 0 (White):     #FFFFFF  ████████████  │
└────────────────────────────────────────┘
```

## File Dependencies

```
pos_screen.dart
├── imports pos_layout_config.dart
├── imports pos_desktop_layout.dart
├── imports pos_mobile_layout.dart
└── uses existing widgets:
    ├── cart_bottom_sheet.dart
    ├── checkout_bottom_sheet.dart
    ├── pos_bottom_bar.dart
    ├── product_grid.dart
    └── category_tabs.dart

pos_desktop_layout.dart
├── imports pos_product_column.dart
├── imports pos_cart_column.dart
└── imports pos_payment_column.dart

pos_mobile_layout.dart
├── imports category_tabs.dart
├── imports product_grid.dart
└── imports product_search_delegate.dart

pos_product_column.dart
├── imports category_tabs.dart
├── imports product_grid.dart
└── imports product_search_delegate.dart

pos_cart_column.dart
└── (no special dependencies)

pos_payment_column.dart
└── (no special dependencies)
```
