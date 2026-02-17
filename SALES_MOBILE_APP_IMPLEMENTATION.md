# Sales Mobile App Implementation

## Overview
This document describes the implementation of the "Add Sale" functionality in the Flutter mobile app, which integrates with the enhanced Sales API backend.

## Files Created/Modified

### 1. New File: `lib/screens/sale/add_sale_screen.dart`
**Purpose:** Complete screen for creating sales from the mobile app

**Features:**
- Customer selection dropdown
- Warehouse selection dropdown
- Optional biller selection
- Product search and selection
- Multiple products with quantities
- Per-item discount and tax
- Order-level discount, tax, and shipping cost
- Payment method selection (Cash, Card, QR, Wallet, Gift Card)
- Paid amount input
- Sale status selection (Completed, Pending, Draft/Hold)
- Notes field
- Real-time total calculation
- Form validation
- Error handling with user-friendly messages

### 2. Modified File: `lib/widgets/data_table.dart`
**Changes:**
- Added import for `AddSaleScreen`
- Added "Add Sale" button that appears on sales list screen
- Button appears when `apiUrl` contains 'sale-data'
- Opens modal dialog with AddSaleScreen
- Refreshes sales list after successful creation

## Screen Features

### Add Sale Screen Layout

```
┌─────────────────────────────────────┐
│  Add Sale                      [X]  │
├─────────────────────────────────────┤
│  Customer *          [Dropdown]     │
│  Warehouse *         [Dropdown]     │
│  Biller (Optional)   [Dropdown]     │
├─────────────────────────────────────┤
│  Products            [+ Add Product]│
│                                     │
│  ┌───────────────────────────────┐ │
│  │ Product Name                  │ │
│  │ Code: PROD-001                │ │
│  │ Qty: [1]     Price: [10.00]  │ │
│  │ Discount: [0] Tax: [0]        │ │
│  │ Subtotal: $10.00              │ │
│  └───────────────────────────────┘ │
│                                     │
├─────────────────────────────────────┤
│  Order Discount    [0]              │
│  Order Tax         [0]              │
│  Shipping Cost     [0]              │
├─────────────────────────────────────┤
│  Grand Total: $10.00                │
├─────────────────────────────────────┤
│  Payment Method *  [Dropdown]       │
│  Paid Amount *     [10.00]          │
│  Sale Status *     [Completed]      │
│  Note              [Optional]       │
├─────────────────────────────────────┤
│           [Create Sale]             │
└─────────────────────────────────────┘
```

## API Integration

### Endpoint Used
```
POST /api/sales
```

### Request Payload Structure
```json
{
  "customer_id": 1,
  "warehouse_id": 1,
  "biller_id": 2,
  "items": [
    {
      "product_id": 5,
      "product_code": "PROD-001",
      "qty": 2,
      "price": 10.50,
      "discount": 1.00,
      "tax": 2.00,
      "tax_rate": 10,
      "unit": "pc"
    }
  ],
  "payment_method": "cash",
  "paid_amount": 23.00,
  "total_amount": 23.00,
  "order_discount": 0,
  "order_tax": 2.00,
  "shipping_cost": 0,
  "sale_status": 1,
  "note": "Mobile app sale"
}
```

### Response Handling
```dart
// Success (200/201)
{
  "success": true,
  "message": "Sale created successfully",
  "data": {
    "sale_id": 125,
    "reference_no": "posr-20260217-143022-456",
    "grand_total": 23.00,
    "paid_amount": 23.00,
    "change": 0,
    "payment_status": "Paid"
  }
}

// Error (422)
{
  "success": false,
  "message": "Validation failed",
  "errors": {
    "customer_id": ["The customer id field is required."],
    "items": ["The items field must have at least 1 items."]
  }
}
```

## User Flow

### 1. Accessing Add Sale
1. User navigates to Sales list screen
2. Sees "Add Sale" button at the top right
3. Taps button to open modal

### 2. Creating a Sale
1. **Select Customer** - Required, defaults to first customer (Walk-in)
2. **Select Warehouse** - Required, defaults to first warehouse
3. **Select Biller** - Optional
4. **Add Products:**
   - Tap "Add Product" button
   - Search for product using ProductSearchDelegate
   - Product is added to list
   - Can add multiple products
5. **Configure Each Product:**
   - Adjust quantity
   - Modify price if needed
   - Add item discount
   - Add item tax
   - Remove if not needed
6. **Set Order Details:**
   - Order-level discount
   - Order-level tax
   - Shipping cost
7. **Payment Details:**
   - Select payment method
   - Enter paid amount (auto-filled for completed sales)
   - Select sale status
8. **Add Note** - Optional
9. **Submit:**
   - Tap "Create Sale"
   - Loading indicator shown
   - Success/error message displayed
   - Modal closes on success
   - Sales list refreshes

### 3. Sale Status Options
- **Completed (1):** Sale is finalized, inventory deducted, paid amount auto-filled
- **Pending (2):** Sale pending, inventory deducted
- **Draft/Hold (3):** Sale on hold, NO inventory deduction, can be completed later

## Code Structure

### State Management
```dart
class _AddSaleScreenState extends State<AddSaleScreen> {
  // Form key for validation
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  // Loading states
  bool isLoading = false;
  bool isInitializing = true;
  
  // Controllers for text inputs
  final TextEditingController orderDiscountController;
  final TextEditingController orderTaxController;
  final TextEditingController shippingCostController;
  final TextEditingController paidAmountController;
  final TextEditingController noteController;
  
  // Dropdown selections
  String? warehouseId;
  String? customerId;
  String? billerId;
  String paymentMethod = 'cash';
  String saleStatus = '1';
  
  // Data lists
  List<Map<String, dynamic>> warehouses = [];
  List<Map<String, dynamic>> customers = [];
  List<Map<String, dynamic>> billers = [];
  List<Map<String, dynamic>> selectedProducts = [];
  
  // Form errors
  Map<String, List<dynamic>> formErrors = {};
}
```

### Key Methods

#### 1. `_fetchDependencies()`
- Loads warehouses, customers, and billers from API
- Runs parallel requests for better performance
- Sets default values
- Handles errors gracefully

#### 2. `_addProduct(Map<String, dynamic> product)`
- Adds product to selected list
- Increments quantity if already exists
- Initializes with default values
- Updates totals

#### 3. `_updateQty/Price/Discount/Tax()`
- Updates individual product values
- Recalculates product subtotal
- Updates grand total
- Updates paid amount

#### 4. `_updatePaidAmount()`
- Auto-fills paid amount for completed sales
- Matches grand total
- Updates on any total change

#### 5. `_searchAndAddProduct()`
- Opens product search dialog
- Uses existing ProductSearchDelegate
- Adds selected product to list

#### 6. `_submit()`
- Validates form
- Validates required selections
- Prepares API request payload
- Sends POST request to /api/sales
- Handles success/error responses
- Shows appropriate messages
- Closes modal and refreshes on success

### Calculated Properties
```dart
double get _itemsTotal => // Sum of all product subtotals
double get _orderDiscount => // Parsed order discount
double get _orderTax => // Parsed order tax
double get _shippingCost => // Parsed shipping cost
double get _grandTotal => // itemsTotal - orderDiscount + orderTax + shippingCost
```

## Payment Methods

| Display Name | API Value | Description |
|-------------|-----------|-------------|
| Cash | cash | Cash payment |
| Card | card | Credit/debit card |
| QR Payment | qr | QR code payment (Powertranz, etc.) |
| Wallet/Deposit | wallet | Customer deposit account |
| Gift Card | gift_card | Gift card payment |

## Sale Status Values

| Display Name | API Value | Behavior |
|-------------|-----------|----------|
| Completed | 1 | Finalizes sale, deducts inventory, requires full/partial payment |
| Pending | 2 | Marks as pending, deducts inventory |
| Draft/Hold | 3 | Holds transaction, NO inventory deduction, can complete later |

## Validation Rules

### Required Fields
- Customer selection
- Warehouse selection
- At least one product
- Payment method
- Paid amount
- Total amount

### Field Validation
- Quantities must be > 0
- Prices must be >= 0
- Discounts must be >= 0
- Taxes must be >= 0
- Paid amount must be >= 0

## Error Handling

### Network Errors
```dart
try {
  // API call
} catch (e) {
  showSnackBar("Error: $e", context, type: "error");
}
```

### Validation Errors (422)
```dart
if (error['errors'] != null) {
  setState(() {
    formErrors = Map<String, List<dynamic>>.from(error['errors']);
  });
}
```

### User-Friendly Messages
- "Please select a warehouse"
- "Please select a customer"
- "Please add at least one product"
- "Sale created successfully\nRef: posr-20260217-143022-456"

## UI/UX Features

### 1. Auto-Calculations
- Product subtotal updates on any field change
- Grand total recalculates automatically
- Paid amount auto-fills for completed sales

### 2. Visual Feedback
- Loading spinner during initialization
- "Creating Sale..." button text during submission
- Disabled button during submission
- Success/error snackbars
- Empty state for no products

### 3. Product Management
- Easy to add multiple products
- Inline editing of quantities/prices/discounts/taxes
- Quick remove with delete icon
- Shows product code and name

### 4. Responsive Layout
- Scrollable form
- Adapts to screen size
- Modal dialog on mobile
- Clean, modern design

## Dependencies

### Required Packages
```yaml
dependencies:
  flutter
  http: ^1.0.0
  shared_preferences: ^2.0.0
  font_awesome_flutter: ^10.0.0
```

### Custom Widgets Used
- `AppInput` - Text input field
- `AppSelect` - Dropdown select field
- `AppButton` - Primary button
- `ProductSearchDelegate` - Product search dialog

### Utils Used
- `get_theme_color.dart` - Theme color helper
- `is_dark.dart` - Dark mode detection
- `show_success_snack_bar.dart` - Snackbar helper
- `AppKeys` - Shared preference keys
- `AppColors` - Color constants
- `AppSpacing` - Spacing constants

## Testing Checklist

### Functional Testing
- [ ] Open Add Sale screen from sales list
- [ ] Load warehouses, customers, billers
- [ ] Search and add product
- [ ] Add multiple products
- [ ] Update product quantity
- [ ] Update product price
- [ ] Add item discount
- [ ] Add item tax
- [ ] Remove product
- [ ] Add order discount
- [ ] Add order tax
- [ ] Add shipping cost
- [ ] Select payment method
- [ ] Change sale status
- [ ] Create completed sale
- [ ] Create draft sale
- [ ] Create pending sale
- [ ] Verify sale appears in list
- [ ] Check inventory deducted (completed)
- [ ] Check inventory NOT deducted (draft)

### Error Testing
- [ ] Submit without customer
- [ ] Submit without warehouse
- [ ] Submit without products
- [ ] Test network error handling
- [ ] Test validation error display
- [ ] Test insufficient quantity
- [ ] Test invalid inputs

### UI/UX Testing
- [ ] Verify auto-calculation works
- [ ] Test modal opens/closes properly
- [ ] Verify loading states
- [ ] Check success message
- [ ] Check error messages
- [ ] Test on different screen sizes
- [ ] Verify list refreshes after creation

## Integration with Sales List

The "Add Sale" button is integrated into the DataTableScreen widget:

```dart
// In data_table.dart
if (widget.apiUrl.toLowerCase().contains('sale-data'))
  Align(
    alignment: Alignment.centerRight,
    child: GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => Dialog(
            child: AddSaleScreen()
          ),
        ).then((result) {
          if (result == true) {
            fetchData(repeat: true); // Refresh sales list
          }
        });
      },
      child: Container(
        // Styled button
        child: Text("Add Sale"),
      ),
    ),
  ),
```

## Future Enhancements

### Potential Improvements
1. **Product Variants Support**
   - Add variant selection UI
   - Show variant details in product list

2. **Product Batches Support**
   - Add batch selection UI
   - Show batch expiry dates

3. **IMEI Number Entry**
   - Add IMEI input for tracked products
   - Scan barcode for IMEI

4. **Coupon Support**
   - Add coupon selection
   - Show coupon discount

5. **Draft Sales Management**
   - Load existing draft sales
   - Edit draft sales
   - Complete draft sales

6. **Receipt Preview**
   - Show receipt before finalizing
   - Print/share receipt

7. **Customer Quick Add**
   - Add customer without leaving screen
   - Inline customer creation

8. **Product Quick View**
   - Show available quantity
   - Show product image
   - Show product variants

9. **Payment Split**
   - Multiple payment methods
   - Partial payments

10. **Offline Support**
    - Queue sales when offline
    - Sync when online

## Notes

- The screen follows the same pattern as other add screens in the app (AddExpenseScreen, AddTransferScreen)
- Uses existing custom widgets for consistency
- Integrates seamlessly with the enhanced backend API
- Supports all backend features documented in API_DOCUMENTATION_SALES.md
- Mobile-optimized UI with touch-friendly controls
- Follows Flutter best practices for state management
- Properly disposes controllers to prevent memory leaks

## Support

For backend API details, see:
- `/tillmatepos/API_DOCUMENTATION_SALES.md`
- `/tillmatepos/SALES_API_QUICK_REFERENCE.md`
- `/tillmatepos/SALES_API_IMPLEMENTATION_SUMMARY.md`

For issues or questions:
1. Check logs in debug console
2. Verify API endpoint is accessible
3. Check authentication token is valid
4. Verify backend API is working (test with Postman)
5. Check network connectivity

## Version

**Mobile App Version:** 1.0
**Date:** February 17, 2026
**Flutter Version:** Compatible with existing project
**Minimum Dart SDK:** 2.17.0
