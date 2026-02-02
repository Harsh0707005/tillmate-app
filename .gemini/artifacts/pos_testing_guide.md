# POS UI Testing Guide

## 🧪 Testing Checklist

### Desktop Layout Testing (≥ 900px)

#### Visual Checks
- [ ] Three columns are visible side by side
- [ ] Left column (Products) has proper width
- [ ] Middle column (Cart) has proper width
- [ ] Right column (Payment) has proper width
- [ ] Columns have proper spacing between them
- [ ] No AppBar is shown
- [ ] No bottom bar is shown
- [ ] Background color matches web (#F3F4F6)
- [ ] Card borders and shadows match web design

#### Product Column
- [ ] "Item List" header is visible
- [ ] Search bar with scan button works
- [ ] Category tabs (Featured/Categories/Digital) display correctly
- [ ] Clicking tabs switches content
- [ ] Products display in 2-column grid
- [ ] Product cards match web design
- [ ] Breadcrumb shows when category selected
- [ ] Clicking breadcrumb "All Products" clears category

#### Cart Column
- [ ] Order number displays correctly
- [ ] Customer selector shows "Walk-in Customer" by default
- [ ] Empty cart shows empty state message
- [ ] Adding product shows in cart
- [ ] Product image displays in cart item
- [ ] Product name and price display correctly
- [ ] Quantity controls (+/-) work
- [ ] Removing item works (trash icon)
- [ ] "Clear" button clears entire cart
- [ ] Cart summary shows:
  - [ ] Subtotal
  - [ ] Discount
  - [ ] Tax
  - [ ] Grand Total (in blue)

#### Payment Column
- [ ] "Payment" header is visible
- [ ] Payment method buttons display (Cash/Card/QR/Wallet)
- [ ] Clicking payment method selects it (blue border)
- [ ] Amount input field works
- [ ] Balance calculates automatically
- [ ] Balance shows as "Change" when positive
- [ ] Balance shows as "Balance Due" when negative
- [ ] Customer info displays when customer selected
- [ ] "Complete Sale" button is enabled when cart has items
- [ ] "Complete Sale" button is disabled when cart is empty
- [ ] "Hold" button works
- [ ] "Cancel" button clears cart

#### Functionality
- [ ] Clicking product adds to cart
- [ ] Cart updates immediately
- [ ] Totals calculate correctly
- [ ] Multiple products can be added
- [ ] Same product increases quantity
- [ ] Search works and adds products
- [ ] Digital items tab shows gift cards/topups

### Mobile Layout Testing (< 600px)

#### Visual Checks
- [ ] AppBar is visible with "POS" title
- [ ] Menu icon in AppBar works
- [ ] Search bar is full width
- [ ] Category tabs display correctly
- [ ] Products display in 2-column grid
- [ ] Bottom bar is visible
- [ ] Bottom bar shows cart count
- [ ] Bottom bar shows total amount

#### Functionality
- [ ] Search opens search delegate
- [ ] Tapping product adds to cart
- [ ] Cart icon shows item count badge
- [ ] Tapping cart opens cart bottom sheet
- [ ] Cart bottom sheet shows all items
- [ ] Checkout button opens checkout bottom sheet
- [ ] Hold button shows confirmation
- [ ] Cancel button clears cart

### Responsive Behavior Testing

#### Resize Tests
- [ ] Start at mobile width (< 600px)
- [ ] Resize to desktop width (≥ 900px)
- [ ] Layout switches from mobile to desktop
- [ ] Cart data persists across layout change
- [ ] Selected category persists
- [ ] Active tab persists

#### Breakpoint Tests
- [ ] At 599px: Mobile layout
- [ ] At 600px: Mobile layout (could be tablet in future)
- [ ] At 899px: Mobile layout (could be tablet in future)
- [ ] At 900px: Desktop layout
- [ ] At 1200px: Desktop layout
- [ ] At 1920px: Desktop layout

### Data Flow Testing

#### Adding Products
1. [ ] Click product in Featured tab
2. [ ] Verify appears in cart (desktop) or bottom bar count increases (mobile)
3. [ ] Verify totals update
4. [ ] Click same product again
5. [ ] Verify quantity increases (not duplicate entry)

#### Removing Products
1. [ ] Add multiple products
2. [ ] Click remove (trash) icon on one item
3. [ ] Verify item removed
4. [ ] Verify totals recalculate
5. [ ] Remove all items
6. [ ] Verify empty state shows

#### Quantity Changes
1. [ ] Add product (quantity = 1)
2. [ ] Click + button
3. [ ] Verify quantity increases to 2
4. [ ] Verify price doubles in summary
5. [ ] Click - button
6. [ ] Verify quantity decreases to 1
7. [ ] Click - button again
8. [ ] Verify item is removed

#### Category Navigation
1. [ ] Click "Categories" tab
2. [ ] Verify category grid shows
3. [ ] Click a category
4. [ ] Verify breadcrumb appears
5. [ ] Verify products filter to category
6. [ ] Click "All Products" in breadcrumb
7. [ ] Verify returns to all products

#### Digital Items
1. [ ] Click "Digital" tab
2. [ ] Verify sub-tabs show (Gift Cards / Mobile Topups)
3. [ ] Click "Gift Cards"
4. [ ] Verify gift cards display
5. [ ] Click "Mobile Topups"
6. [ ] Verify topup products display

### Payment Flow Testing (Desktop)

1. [ ] Add products to cart
2. [ ] Select payment method (e.g., Cash)
3. [ ] Enter amount tendered
4. [ ] Verify balance calculates
5. [ ] Click "Complete Sale"
6. [ ] Verify success message
7. [ ] Verify cart clears
8. [ ] Verify new order number generated

### Edge Cases

#### Empty States
- [ ] Empty cart shows message
- [ ] Empty products shows message
- [ ] Empty digital items shows message

#### Large Numbers
- [ ] Add 99 quantity of item
- [ ] Verify displays correctly
- [ ] Verify totals calculate correctly

#### Long Names
- [ ] Product with very long name
- [ ] Verify text truncates with ellipsis
- [ ] Verify doesn't break layout

#### Network Errors
- [ ] Disconnect network
- [ ] Try to load products
- [ ] Verify error handling
- [ ] Reconnect network
- [ ] Verify can retry

### Performance Testing

- [ ] Scroll through 100+ products smoothly
- [ ] Add 20+ items to cart without lag
- [ ] Switch tabs quickly (no jank)
- [ ] Resize window smoothly
- [ ] Search responds quickly

### Accessibility Testing

- [ ] All buttons have proper tap targets (≥ 44x44)
- [ ] Text is readable (sufficient contrast)
- [ ] Icons have semantic meaning
- [ ] Can navigate with keyboard (desktop)
- [ ] Screen reader announces changes

## 🐛 Common Issues to Check

### Layout Issues
- [ ] Columns don't overlap
- [ ] No horizontal scrolling on desktop
- [ ] Cards don't overflow containers
- [ ] Images load and display correctly
- [ ] Borders align properly

### State Issues
- [ ] Cart persists when switching tabs
- [ ] Totals always match cart contents
- [ ] Selected customer persists
- [ ] Order number is unique

### Styling Issues
- [ ] Colors match design system
- [ ] Fonts are consistent
- [ ] Spacing is uniform
- [ ] Shadows render correctly
- [ ] Dark mode works (if applicable)

## 📱 Test Devices/Sizes

### Desktop
- [ ] 1920x1080 (Full HD)
- [ ] 1366x768 (Laptop)
- [ ] 2560x1440 (2K)
- [ ] 3840x2160 (4K)

### Tablet
- [ ] iPad (1024x768)
- [ ] iPad Pro (1366x1024)

### Mobile
- [ ] iPhone SE (375x667)
- [ ] iPhone 12/13 (390x844)
- [ ] iPhone 14 Pro Max (430x932)
- [ ] Android Small (360x640)
- [ ] Android Medium (411x731)

## 🔍 Debug Tips

### Check Layout Mode
Add this to see current layout mode:
```dart
debugPrint('Layout Mode: ${POSLayoutConfig.getLayoutMode(context)}');
```

### Check Screen Width
Add this to see current width:
```dart
debugPrint('Screen Width: ${MediaQuery.of(context).size.width}');
```

### Check Cart State
Add this to see cart contents:
```dart
debugPrint('Cart: $_cart');
debugPrint('Total: $_grandTotal');
```

### Hot Reload
- Press `r` in terminal for hot reload
- Press `R` in terminal for hot restart
- Press `q` to quit

## ✅ Sign-Off Checklist

Before marking as complete:
- [ ] All desktop layout tests pass
- [ ] All mobile layout tests pass
- [ ] All responsive behavior tests pass
- [ ] All data flow tests pass
- [ ] All edge cases handled
- [ ] Performance is acceptable
- [ ] No console errors
- [ ] Code is clean and commented
- [ ] Documentation is updated

## 📊 Test Results Template

```
Date: ___________
Tester: ___________
Device: ___________
Screen Size: ___________

Desktop Layout: ☐ Pass ☐ Fail
Mobile Layout: ☐ Pass ☐ Fail
Responsive: ☐ Pass ☐ Fail
Data Flow: ☐ Pass ☐ Fail
Edge Cases: ☐ Pass ☐ Fail
Performance: ☐ Pass ☐ Fail

Issues Found:
1. ___________
2. ___________
3. ___________

Notes:
___________
___________
```
