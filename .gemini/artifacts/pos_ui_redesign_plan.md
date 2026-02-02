# POS Screen UI Redesign Plan

## Objective
Redesign the Flutter app POS screen to match the web application's 3-column layout structure.

## Current State Analysis

### Web POS Layout (/pos path)
The web POS uses a **3-column horizontal layout**:

#### Column 1 - Left (400px fixed, order-first)
- **Header**: "Item List" with "Manage" link
- **Search Bar**: With scan button
- **Tabs**: Featured / Categories / Digital Items
  - Featured: Shows featured products
  - Categories: Shows category grid, then products when selected
  - Digital Items: Sub-tabs for Gift Cards / Mobile Topups
- **Product Grid**: 2-column grid with:
  - Product image (158px height)
  - Category label (blue text)
  - Product name (2-line clamp)
  - Product ID/code
  - Modern card design with borders and shadows

#### Column 2 - Middle (Flexible width, order-2)
- **Cart Header**: Order number, customer selector
- **Cart Items List**: Scrollable list showing:
  - Product image thumbnail
  - Product name and details
  - Quantity controls (+/-)
  - Price
  - Remove button
- **Cart Summary**: 
  - Subtotal
  - Discount
  - Tax
  - Grand Total (prominent)

#### Column 3 - Right (320px fixed, order-3)
- **Payment Section**:
  - Payment method buttons (Cash, Card, etc.)
  - Amount input
  - Balance/Change display
- **Customer Section**:
  - Customer selector
  - Customer balance/points
- **Action Buttons**:
  - Submit/Complete Sale
  - Hold Transaction
  - Cancel

### Current App POS Layout
- **AppBar**: Title + Menu button
- **Search Bar**: Full width with barcode icon
- **Category Tabs**: Horizontal tabs (Featured/Categories/Digital)
- **Product Grid**: Full-width responsive grid
- **Bottom Bar**: Fixed bottom bar with:
  - Cart icon + count
  - Total amount
  - Hold/Cancel/Checkout buttons

## Proposed Changes

### Option 1: Tablet/Desktop 3-Column Layout (Recommended)
Create a responsive layout that:
- **Mobile (< 600px)**: Keep current vertical layout
- **Tablet/Desktop (≥ 600px)**: Switch to 3-column horizontal layout

#### Implementation Structure:
```
Row (when width ≥ 600px)
├── Column 1 (flex: 2) - Products
│   ├── Search Bar
│   ├── Category Tabs
│   └── Product Grid
├── Column 2 (flex: 2) - Cart
│   ├── Order Header
│   ├── Cart Items List
│   └── Cart Summary
└── Column 3 (flex: 1) - Payment
    ├── Payment Methods
    ├── Customer Info
    └── Action Buttons
```

### Option 2: Always Use 3-Column Layout
Force 3-column layout on all screen sizes (may be cramped on phones).

## Detailed Implementation Plan

### Phase 1: Create Layout Utility
1. Create `POSLayoutMode` enum (mobile, tablet, desktop)
2. Add responsive breakpoint detection
3. Create layout configuration class

### Phase 2: Refactor POS Screen Structure
1. **Extract Widgets**:
   - `POSProductColumn` - Left column (products)
   - `POSCartColumn` - Middle column (cart)
   - `POSPaymentColumn` - Right column (payment/customer)

2. **Create Responsive Builder**:
   ```dart
   Widget build(BuildContext context) {
     return LayoutBuilder(
       builder: (context, constraints) {
         if (constraints.maxWidth >= 900) {
           return _buildDesktopLayout();
         } else if (constraints.maxWidth >= 600) {
           return _buildTabletLayout();
         } else {
           return _buildMobileLayout();
         }
       },
     );
   }
   ```

3. **Desktop/Tablet Layout** (3-column):
   ```dart
   Widget _buildDesktopLayout() {
     return Row(
       children: [
         Expanded(
           flex: 2,
           child: POSProductColumn(...),
         ),
         Expanded(
           flex: 2,
           child: POSCartColumn(...),
         ),
         Expanded(
           flex: 1,
           child: POSPaymentColumn(...),
         ),
       ],
     );
   }
   ```

4. **Mobile Layout** (current design):
   - Keep existing vertical layout
   - Keep bottom sheet for cart/checkout

### Phase 3: Implement Column Widgets

#### POSProductColumn Widget
- Search bar with scan button
- Category tabs (Featured/Categories/Digital)
- Breadcrumb navigation (when category selected)
- Product grid (2-column on tablet, 3+ on desktop)
- Load more functionality

#### POSCartColumn Widget
- Order number display
- Customer selector dropdown
- Scrollable cart items list
- Quantity controls per item
- Remove item button
- Cart summary (subtotal, discount, tax, total)

#### POSPaymentColumn Widget
- Payment method buttons grid
- Amount input field
- Balance/Change display
- Customer info card
- Action buttons:
  - Complete Sale (primary)
  - Hold Transaction
  - Cancel Order

### Phase 4: State Management Updates
1. Move cart state to be accessible by both cart column and payment column
2. Add payment method selection state
3. Add customer selection state
4. Add amount tendered state

### Phase 5: Styling & Polish
1. Match web design system:
   - Colors: Use Geist font family styling
   - Borders: 1px solid #E5E7EB
   - Border radius: 12px for cards
   - Shadows: 0px 1px 1.5px rgba(44, 54, 53, 0.03)
2. Add hover effects for desktop
3. Add smooth transitions between layouts
4. Ensure proper spacing and padding

## File Structure

```
lib/screens/pos/
├── pos_screen.dart (main orchestrator)
├── layouts/
│   ├── pos_mobile_layout.dart
│   ├── pos_tablet_layout.dart
│   └── pos_desktop_layout.dart
├── widgets/
│   ├── columns/
│   │   ├── pos_product_column.dart
│   │   ├── pos_cart_column.dart
│   │   └── pos_payment_column.dart
│   ├── pos_menu_drawer.dart (existing)
│   ├── pos_bottom_bar.dart (existing, mobile only)
│   ├── product_grid.dart (refactored)
│   ├── cart_item_card.dart (new)
│   ├── payment_method_button.dart (new)
│   └── customer_selector.dart (new)
└── utils/
    └── pos_layout_config.dart (new)
```

## Migration Strategy

### Step 1: Non-Breaking Changes
- Create new column widgets
- Create responsive layout utilities
- Keep existing mobile layout working

### Step 2: Add Responsive Layouts
- Implement tablet layout (2-column: products + cart/payment combined)
- Implement desktop layout (3-column)
- Use LayoutBuilder to switch between layouts

### Step 3: Testing
- Test on various screen sizes
- Test state synchronization between columns
- Test cart operations
- Test payment flow

### Step 4: Refinement
- Match web styling exactly
- Add animations/transitions
- Optimize performance
- Handle edge cases

## Design System Alignment

### Colors (from web)
- Background: #F3F4F6
- Card background: #FFFFFF
- Border: #E5E7EB
- Primary blue: #2D71F8
- Text primary: #030712
- Text secondary: #6A7282

### Typography (from web)
- Font family: 'Geist', 'Inter', sans-serif
- Product name: 16px, weight 500
- Category label: 12px, weight 500, color #2D71F8
- Product ID: 12px, weight 500, color #6A7282

### Spacing
- Card padding: 8px 16px
- Grid gap: 12px
- Border radius: 12px (cards), 8px (inputs)

## Success Criteria
- ✅ 3-column layout on tablet/desktop (≥ 600px width)
- ✅ Products column shows Featured/Categories/Digital tabs
- ✅ Cart column shows inline cart with items
- ✅ Payment column shows payment methods and customer info
- ✅ Mobile layout remains functional (< 600px)
- ✅ Smooth responsive transitions
- ✅ Matches web design system styling
- ✅ All existing functionality preserved
